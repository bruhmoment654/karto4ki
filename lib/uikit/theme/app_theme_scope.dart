import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/amoled_palette.dart';
import 'package:quizzerg/uikit/theme/palette/app_palette.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:quizzerg/uikit/theme/palette/seed_palette.dart';

/// Раздаёт тему приложения вниз по дереву.
///
/// Источник — [SettingsBloc]: у настроек один владелец, и тема пересобирается
/// тем же состоянием, что и экран настроек.
///
/// Это app-скоуп, а не View или компонент дизайн-системы, поэтому здесь
/// [BlocBuilder] по глобальному блоку — единственное место в `uikit`,
/// где это допустимо (см. `.cursor/rules/presentation-layer.mdc`).
class AppThemeScope extends StatefulWidget {
  final Widget child;

  const AppThemeScope({
    required this.child,
    super.key,
  });

  static AppThemeScopeData of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_AppThemeScopeInherited>();
    assert(inherited != null, 'AppThemeScope is not found in context');
    return inherited!.data;
  }

  /// Палитра для стиля из настроек.
  static AppPalette paletteOf(AppColorStyle style) => switch (style) {
        AppColorStyle.colorful => const SeedPalette(),
        AppColorStyle.monochrome => const MonochromePalette(),
        AppColorStyle.amoled => const AmoledPalette(),
      };

  /// Seed палитры: акцент темы устройства, если «Цвета системы» включены и
  /// устройство их отдаёт, иначе оттенок из настроек.
  ///
  /// Дальше оба идут одним конвейером ([AppPalette]): от системного seed
  /// палитра строится так же, как от того же цвета, выбранного слайдером.
  static Color seedOf(SettingsState state) {
    final systemAccent = state.systemAccent;
    if (state.settings.useSystemColors && systemAccent != null) {
      return systemAccent;
    }

    return AppTheme.seedColorFromHue(state.accentColorHue);
  }

  @override
  State<AppThemeScope> createState() => _AppThemeScopeState();
}

class _AppThemeScopeState extends State<AppThemeScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Обои и тему устройства меняют вне приложения: при возврате из фона
  /// акцент системы перечитывается.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    context.read<SettingsBloc>().add(
          const SettingsEvent.systemAccentRefreshRequested(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (previous, current) =>
          AppThemeScope.seedOf(previous) != AppThemeScope.seedOf(current) ||
          previous.settings.themeMode != current.settings.themeMode ||
          previous.settings.colorStyle != current.settings.colorStyle,
      builder: (context, state) => _AppThemeScopeInherited(
        data: AppThemeScopeData(
          seedColor: AppThemeScope.seedOf(state),
          themeMode: _themeMode(state.settings.themeMode),
          palette: AppThemeScope.paletteOf(state.settings.colorStyle),
        ),
        child: widget.child,
      ),
    );
  }

  ThemeMode _themeMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };
}

class AppThemeScopeData {
  final Color seedColor;
  final ThemeMode themeMode;
  final AppPalette palette;

  const AppThemeScopeData({
    this.seedColor = AppTheme.defaultSeedColor,
    this.themeMode = ThemeMode.system,
    this.palette = const SeedPalette(),
  });

  bool get isDark => themeMode == ThemeMode.dark;

  ThemeData get lightTheme =>
      AppTheme.light(seedColor: seedColor, palette: palette);

  ThemeData get darkTheme =>
      AppTheme.dark(seedColor: seedColor, palette: palette);
}

class _AppThemeScopeInherited extends InheritedWidget {
  final AppThemeScopeData data;

  const _AppThemeScopeInherited({
    required this.data,
    required super.child,
  });

  @override
  bool updateShouldNotify(_AppThemeScopeInherited oldWidget) =>
      data.seedColor != oldWidget.data.seedColor ||
      data.themeMode != oldWidget.data.themeMode ||
      data.palette != oldWidget.data.palette;
}
