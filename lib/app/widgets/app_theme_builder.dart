import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rtu_mirea_app/app/theme/lesson_type_palette.dart';
import 'package:rtu_mirea_app/app/utils/system_ui_configurator.dart';
import 'package:rtu_mirea_app/app/widgets/app_router.dart';
import 'package:rtu_mirea_app/profile/cubit/ui_preferences_cubit.dart';

class AppThemeBuilder extends StatelessWidget {
  const AppThemeBuilder({
    required this.brightness,
    required this.lightTheme,
    required this.darkTheme,
    required this.router,
    super.key,
  });

  final Brightness brightness;
  final ThemeData lightTheme;
  final ThemeData darkTheme;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    configureSystemUI(brightness == .light ? lightTheme : darkTheme);
    _updateThemeIfNeeded(context);

    final themeMode = brightness == .light ? ThemeMode.light : ThemeMode.dark;
    final lessonTypeColors = context
        .select<UiPreferencesCubit, Map<String, int>>(
          (cubit) => cubit.state.lessonTypeColors,
        );

    return LessonTypePalette(
      colors: lessonTypeColors,
      child: AppRouter(
        router: router,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeMode,
      ),
    );
  }

  void _updateThemeIfNeeded(BuildContext context) {
    final manager = AdaptiveTheme.of(context);
    if (manager.lightTheme.colors != lightTheme.colors ||
        manager.darkTheme.colors != darkTheme.colors ||
        manager.lightTheme.extension<AppGlassTheme>()?.enabled !=
            lightTheme.extension<AppGlassTheme>()?.enabled ||
        manager.darkTheme.extension<AppGlassTheme>()?.enabled !=
            darkTheme.extension<AppGlassTheme>()?.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || !identical(context.widget, this)) return;
        manager.setTheme(light: lightTheme, dark: darkTheme);
      });
    }
  }
}
