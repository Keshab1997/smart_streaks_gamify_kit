import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/streak_models.dart';

/// Persistent daily streak, freeze shield, and XP leveling engine.
class StreakController extends ChangeNotifier {
  StreakController({
    required SharedPreferences prefs,
    this.xpPerLevel = 100,
    this.maxFreezes = 3,
    this.milestones = const <int>[3, 7, 14, 30, 50, 100, 365],
    DateTime Function()? clock,
  }) : _prefs = prefs,
       _clock = clock ?? DateTime.now;

  static const String _currentKey = 'smart_streak_current_v1';
  static const String _bestKey = 'smart_streak_best_v1';
  static const String _xpKey = 'smart_streak_xp_v1';
  static const String _freezesKey = 'smart_streak_freezes_v1';
  static const String _lastDateKey = 'smart_streak_last_day_v1';
  static const String _historyKey = 'smart_streak_days_v1';

  final SharedPreferences _prefs;
  final int xpPerLevel;
  final int maxFreezes;
  final List<int> milestones;
  final DateTime Function() _clock;

  static Future<StreakController> init({
    int xpPerLevel = 100,
    int maxFreezes = 3,
    int initialFreezes = 1,
    SharedPreferences? prefs,
  }) async {
    final resolved = prefs ?? await SharedPreferences.getInstance();
    if (!resolved.containsKey(_freezesKey)) {
      await resolved.setInt(_freezesKey, initialFreezes.clamp(0, maxFreezes));
    }
    return StreakController(
      prefs: resolved,
      xpPerLevel: xpPerLevel,
      maxFreezes: maxFreezes,
    );
  }

  int get currentStreak => _prefs.getInt(_currentKey) ?? 0;
  int get longestStreak => _prefs.getInt(_bestKey) ?? 0;
  int get totalXp => _prefs.getInt(_xpKey) ?? 0;
  int get availableFreezes => _prefs.getInt(_freezesKey) ?? 0;

  int get level => (totalXp ~/ xpPerLevel) + 1;
  int get xpIntoCurrentLevel => totalXp % xpPerLevel;
  double get levelProgress =>
      xpPerLevel <= 0 ? 0.0 : (xpIntoCurrentLevel / xpPerLevel).clamp(0.0, 1.0);

  bool isCompletedOn(DateTime date) {
    final key = _dayKey(date);
    final history = _prefs.getStringList(_historyKey) ?? const <String>[];
    return history.contains(key);
  }

  bool get isCompletedToday => isCompletedOn(_clock());

  /// Records today's practice/quiz/entry activity, awarding [xp] and updating
  /// streaks (consuming 1 freeze shield automatically if exactly 1 day was missed).
  Future<StreakUpdateResult> recordActivity({
    int xp = 10,
    DateTime? now,
  }) async {
    final today = _dateOnly(now ?? _clock());
    final todayKey = _dayKey(today);
    final prevStreak = currentStreak;
    final prevLevel = level;
    final lastKey = _prefs.getString(_lastDateKey);

    var nextStreak = prevStreak;
    var freezeUsed = false;
    var alreadyToday = false;

    if (lastKey == todayKey) {
      alreadyToday = true;
    } else if (lastKey == null) {
      nextStreak = 1;
    } else {
      final lastDate = _parseDayKey(lastKey);
      final gapDays = lastDate == null
          ? 999
          : today.difference(lastDate).inDays;
      if (gapDays == 1) {
        nextStreak = prevStreak + 1;
      } else if (gapDays == 2 && availableFreezes > 0 && prevStreak > 0) {
        freezeUsed = true;
        await _prefs.setInt(_freezesKey, availableFreezes - 1);
        nextStreak = prevStreak + 1;
      } else if (gapDays <= 0) {
        alreadyToday = true;
      } else {
        nextStreak = 1;
      }
    }

    final safeXp = xp < 0 ? 0 : xp;
    final nextXp = totalXp + safeXp;
    final nextBest = nextStreak > longestStreak ? nextStreak : longestStreak;

    final history = List<String>.from(
      _prefs.getStringList(_historyKey) ?? const <String>[],
    );
    if (!history.contains(todayKey)) {
      history.add(todayKey);
      if (history.length > 60) {
        history.removeRange(0, history.length - 60);
      }
      await _prefs.setStringList(_historyKey, history);
    }

    if (!alreadyToday) {
      await _prefs.setString(_lastDateKey, todayKey);
      await _prefs.setInt(_currentKey, nextStreak);
      await _prefs.setInt(_bestKey, nextBest);
    }
    await _prefs.setInt(_xpKey, nextXp);

    final milestone = (!alreadyToday && milestones.contains(nextStreak))
        ? nextStreak
        : null;
    notifyListeners();

    return StreakUpdateResult(
      previousStreak: prevStreak,
      newStreak: nextStreak,
      alreadyCompletedToday: alreadyToday,
      freezeUsed: freezeUsed,
      xpAdded: safeXp,
      leveledUp: level > prevLevel,
      milestoneReached: milestone,
    );
  }

  /// Grants up to [maxFreezes] streak freeze shields.
  Future<void> grantFreezeShield({int count = 1}) async {
    final next = (availableFreezes + count).clamp(0, maxFreezes);
    await _prefs.setInt(_freezesKey, next);
    notifyListeners();
  }

  /// Returns the rolling last-7-days completion list ending at [now].
  List<StreakDayStatus> last7DaysStatus({DateTime? now}) {
    final anchor = _dateOnly(now ?? _clock());
    final history = Set<String>.from(
      _prefs.getStringList(_historyKey) ?? const <String>[],
    );
    return List<StreakDayStatus>.generate(7, (int idx) {
      final d = anchor.subtract(Duration(days: 6 - idx));
      final key = _dayKey(d);
      return StreakDayStatus(
        dateKey: key,
        weekdayIndex: d.weekday,
        completed: history.contains(key),
        isToday: idx == 6,
      );
    });
  }

  static DateTime _dateOnly(DateTime dt) =>
      DateTime.utc(dt.year, dt.month, dt.day);

  static String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? _parseDayKey(String raw) {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }
}
