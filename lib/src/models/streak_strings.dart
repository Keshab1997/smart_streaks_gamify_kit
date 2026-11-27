/// Built-in English & বাংলা UI strings and digit formatter for
/// `smart_streaks_gamify_kit`.
class StreakStrings {
  const StreakStrings({
    required this.banglaDigits,
    required this.dayStreakSuffix,
    required this.bestPrefix,
    required this.levelPrefix,
    required this.xpSuffix,
    required this.freezeLabel,
    required this.weekdayShortLabels,
  });

  const StreakStrings.en()
    : banglaDigits = false,
      dayStreakSuffix = ' day streak',
      bestPrefix = 'Best: ',
      levelPrefix = 'Level ',
      xpSuffix = ' XP',
      freezeLabel = 'Freeze',
      weekdayShortLabels = const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  const StreakStrings.bn()
    : banglaDigits = true,
      dayStreakSuffix = ' দিনের স্ট্রিক',
      bestPrefix = 'সেরা: ',
      levelPrefix = 'লেভেল ',
      xpSuffix = ' XP',
      freezeLabel = 'ফ্রিজ',
      weekdayShortLabels = const <String>[
        'সো',
        'ম',
        'বু',
        'বৃ',
        'শু',
        'শ',
        'র',
      ];

  final bool banglaDigits;
  final String dayStreakSuffix;
  final String bestPrefix;
  final String levelPrefix;
  final String xpSuffix;
  final String freezeLabel;
  final List<String> weekdayShortLabels;

  String formatInt(int value) {
    final s = value.toString();
    if (!banglaDigits) return s;
    const digits = <String>['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    final buf = StringBuffer();
    for (final cu in s.codeUnits) {
      if (cu >= 48 && cu <= 57) {
        buf.write(digits[cu - 48]);
      } else {
        buf.writeCharCode(cu);
      }
    }
    return buf.toString();
  }
}
