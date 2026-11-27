import 'package:flutter/material.dart';

import '../models/streak_strings.dart';
import '../streak_controller.dart';

/// Material 3 streak summary card with fire badge, freeze shields, XP progress,
/// and 7-day activity strip.
class StreakBannerCard extends StatelessWidget {
  const StreakBannerCard({
    super.key,
    required this.controller,
    this.strings = const StreakStrings.en(),
  });

  final StreakController controller;
  final StreakStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final days = controller.last7DaysStatus();
        return Card(
          elevation: 0,
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${strings.formatInt(controller.currentStreak)}${strings.dayStreakSuffix}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${strings.bestPrefix}${strings.formatInt(controller.longestStreak)} • '
                            '${strings.levelPrefix}${strings.formatInt(controller.level)} '
                            '(${strings.formatInt(controller.totalXp)}${strings.xpSuffix})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      avatar: const Icon(Icons.ac_unit_rounded, size: 16),
                      label: Text(
                        '${strings.freezeLabel}: ${strings.formatInt(controller.availableFreezes)}',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: controller.levelProgress,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: days.map((day) {
                    final label =
                        strings.weekdayShortLabels[(day.weekdayIndex - 1) % 7];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: day.isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: day.completed
                                ? colors.primary
                                : colors.surfaceContainerHighest,
                            border: day.isToday
                                ? Border.all(color: colors.primary, width: 1.8)
                                : null,
                          ),
                          child: day.completed
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: colors.onPrimary,
                                )
                              : null,
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
