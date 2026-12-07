import 'package:app_ui/app_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

const Map<String, int> kDefaultLessonTypeColors = {
  'lecture': 0xFF0E8A63,
  'practice': 0xFF2F7AFF,
  'laboratoryWork': 0xFF8B5CF6,
  'individualWork': 0xFF8B5CF6,
  'physicalEducation': 0xFF0E8A63,
  'consultation': 0xFF2F7AFF,
  'exam': 0xFFE5484D,
  'credit': 0xFFC77700,
  'courseWork': 0xFF8B5CF6,
  'courseProject': 0xFF8B5CF6,
  'unknown': 0xFF6B7280,
};

const Map<String, int> _kLegacyDefaultLessonTypeColors = {
  'lecture': 0xFF087F5B,
  'physicalEducation': 0xFF087F5B,
  'credit': 0xFFDB8B00,
  'unknown': 0xFF74747D,
};

class LessonTypePalette extends InheritedWidget {
  const LessonTypePalette({
    required this.colors,
    required super.child,
    super.key,
  });

  final Map<String, int> colors;

  static Map<String, int> _overridesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LessonTypePalette>()?.colors ??
      const {};

  static Map<String, int> of(BuildContext context) =>
      resolve(context.colors, _overridesOf(context));

  static Color colorOf(BuildContext context, String lessonType) =>
      _colorFor(context.colors, _overridesOf(context), lessonType);

  static Color _colorFor(
    AppColors palette,
    Map<String, int> overrides,
    String type,
  ) {
    final value = overrides[type];
    if (value != null &&
        value != kDefaultLessonTypeColors[type] &&
        value != _kLegacyDefaultLessonTypeColors[type]) {
      return Color(value);
    }
    return switch (type) {
      'lecture' || 'physicalEducation' => palette.lecture,
      'practice' || 'consultation' => palette.practice,
      'laboratoryWork' ||
      'individualWork' ||
      'courseWork' ||
      'courseProject' => palette.lab,
      'exam' => palette.exam,
      'credit' => palette.warn,
      _ => palette.muted,
    };
  }

  static Map<String, int> resolve(
    AppColors palette,
    Map<String, int> overrides,
  ) => {
    for (final type in kDefaultLessonTypeColors.keys)
      type: _colorFor(palette, overrides, type).toARGB32(),
    for (final entry in overrides.entries)
      if (!kDefaultLessonTypeColors.containsKey(entry.key))
        entry.key: entry.value,
  };

  @override
  bool updateShouldNotify(LessonTypePalette oldWidget) =>
      !mapEquals(colors, oldWidget.colors);
}
