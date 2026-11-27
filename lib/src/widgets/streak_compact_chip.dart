import 'package:flutter/material.dart';

import '../models/streak_strings.dart';
import '../streak_controller.dart';

/// Compact AppBar pill badge displaying the current streak count (`🔥 7` / `🔥 ৭`).
class StreakCompactChip extends StatelessWidget {
  const StreakCompactChip({
    super.key,
    required this.controller,
    this.strings = const StreakStrings.en(),
    this.onTap,
  });

  final StreakController controller;
  final StreakStrings strings;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return ActionChip(
          onPressed: onTap,
          avatar: Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: colors.primary,
          ),
          label: Text(
            strings.formatInt(controller.currentStreak),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          visualDensity: VisualDensity.compact,
        );
      },
    );
  }
}
