import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_streaks_gamify_kit/smart_streaks_gamify_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
    'StreakController tracks streaks, milestones, XP, and freeze shields',
    () async {
      var now = DateTime.utc(2026, 11, 20);
      final prefs = await SharedPreferences.getInstance();
      final controller = StreakController(
        prefs: prefs,
        xpPerLevel: 50,
        clock: () => now,
      );
      await controller.grantFreezeShield(count: 1);

      final r1 = await controller.recordActivity(xp: 30, now: now);
      expect(r1.newStreak, 1);
      expect(r1.freezeUsed, isFalse);

      now = DateTime.utc(2026, 11, 21);
      final r2 = await controller.recordActivity(xp: 30, now: now);
      expect(r2.newStreak, 2);
      expect(r2.leveledUp, isTrue);
      expect(controller.level, 2);

      // Skip Nov 22 -> Nov 23 consumes freeze shield and hits milestone 3!
      now = DateTime.utc(2026, 11, 23);
      final r3 = await controller.recordActivity(xp: 10, now: now);
      expect(r3.freezeUsed, isTrue);
      expect(r3.newStreak, 3);
      expect(r3.milestoneReached, 3);
      expect(controller.availableFreezes, 0);
    },
  );

  testWidgets('StreakBannerCard & StreakCompactChip render বাংলা digits', (
    WidgetTester tester,
  ) async {
    final controller = await StreakController.init();
    await controller.recordActivity(xp: 25);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              StreakCompactChip(
                controller: controller,
                strings: const StreakStrings.bn(),
              ),
            ],
          ),
          body: StreakBannerCard(
            controller: controller,
            strings: const StreakStrings.bn(),
          ),
        ),
      ),
    );

    expect(find.text('১ দিনের স্ট্রিক'), findsOneWidget);
    expect(find.text('১'), findsOneWidget);
  });
}
