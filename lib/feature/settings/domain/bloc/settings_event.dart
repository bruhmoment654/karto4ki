part of 'settings_bloc.dart';

/// События настроек приложения.
@freezed
sealed class SettingsEvent with _$SettingsEvent {
  /// Инициализация: подтянуть версию приложения.
  const factory SettingsEvent.started() = _SettingsEvent$Started;

  /// Сменить режим темы.
  const factory SettingsEvent.themeModeChanged({
    required AppThemeMode mode,
  }) = _SettingsEvent$ThemeModeChanged;

  /// Сменить стиль палитры.
  const factory SettingsEvent.colorStyleChanged({
    required AppColorStyle style,
  }) = _SettingsEvent$ColorStyleChanged;

  /// Сменить язык интерфейса.
  const factory SettingsEvent.languageChanged({
    required AppLanguage language,
  }) = _SettingsEvent$LanguageChanged;

  /// Изменить длительность анимаций.
  const factory SettingsEvent.animationDurationChanged({
    required double value,
  }) = _SettingsEvent$AnimationDurationChanged;

  /// Изменить размер шрифта на карточке.
  const factory SettingsEvent.cardFontSizeChanged({
    required double value,
  }) = _SettingsEvent$CardFontSizeChanged;

  /// Пользователь тянет слайдер оттенка — обновляем превью.
  const factory SettingsEvent.accentColorHueChanged({
    required double value,
  }) = _SettingsEvent$AccentColorHueChanged;

  /// Отложенная запись выбранного оттенка.
  const factory SettingsEvent.accentColorHueCommitted({
    required double value,
  }) = _SettingsEvent$AccentColorHueCommitted;

  /// Включить или выключить цвета системы (Material You).
  const factory SettingsEvent.systemColorsToggled({
    required bool isEnabled,
  }) = _SettingsEvent$SystemColorsToggled;

  /// Перечитать акцент системы: старт и возврат приложения из фона —
  /// обои могли смениться.
  const factory SettingsEvent.systemAccentRefreshRequested() =
      _SettingsEvent$SystemAccentRefreshRequested;

  /// Выгрузить статистику в CSV. [dialogTitle] — заголовок системного окна
  /// выбора папки: сервис не знает языка интерфейса.
  const factory SettingsEvent.statsExportRequested({
    required String dialogTitle,
  }) = _SettingsEvent$StatsExportRequested;
}
