/// Outcome returned by [StreakController.recordActivity].
class StreakUpdateResult {
  const StreakUpdateResult({
    required this.previousStreak,
    required this.newStreak,
    required this.alreadyCompletedToday,
    required this.freezeUsed,
    required this.xpAdded,
    required this.leveledUp,
    this.milestoneReached,
  });

  final int previousStreak;
  final int newStreak;
  final bool alreadyCompletedToday;
  final bool freezeUsed;
  final int xpAdded;
  final bool leveledUp;
  final int? milestoneReached;
}

/// One slot in the 7-day rolling streak strip.
class StreakDayStatus {
  const StreakDayStatus({
    required this.dateKey,
    required this.weekdayIndex,
    required this.completed,
    required this.isToday,
  });

  final String dateKey;
  final int weekdayIndex; // 1 = Mon .. 7 = Sun
  final bool completed;
  final bool isToday;
}
