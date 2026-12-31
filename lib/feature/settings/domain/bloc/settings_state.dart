part of 'settings_bloc.dart';

/// Состояние настроек приложения.
@freezed
sealed class SettingsState with _$SettingsState {
  const SettingsState._();

  const factory SettingsState({
    /// Сохранённые настройки.
    required SettingsDto settings,

    /// Версия приложения — пусто, пока не прочитан `PackageInfo`.
    @Default('') String appVersion,

    /// Оттенок, который тянут прямо сейчас: показывается до записи.
    double? pendingHue,

    /// Акцент темы устройства. `null` — системных цветов нет (iOS,
    /// Android младше 12) или они ещё не прочитаны.
    Color? systemAccent,

    /// Идёт выгрузка статистики.
    @Default(false) bool isExporting,

    /// Одноразовый результат выгрузки — показывается снеком.
    SideEffectValue<StatsExportResult>? exportResult,
  }) = _SettingsState;

  /// Оттенок для превью: незаписанный имеет приоритет над сохранённым.
  double get accentColorHue => pendingHue ?? settings.accentColorHue;

  /// Устройство отдаёт системные цвета — настройку есть смысл показывать.
  bool get hasSystemColors => systemAccent != null;

  /// Акцент сейчас берётся из темы устройства, а не из настройки.
  bool get usesSystemColors => settings.useSystemColors && hasSystemColors;
}
