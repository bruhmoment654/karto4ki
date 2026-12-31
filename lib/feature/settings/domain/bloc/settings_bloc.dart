import 'dart:ui' show Color;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quizzerg/core/bloc/event_transformers.dart';
import 'package:quizzerg/core/bloc/side_effect_value.dart';
import 'package:quizzerg/feature/question_stats/domain/service/i_stats_export_service.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';
import 'package:quizzerg/uikit/theme/system_color/i_system_color_source.dart';

part 'settings_bloc.freezed.dart';
part 'settings_event.dart';
part 'settings_state.dart';

/// Пауза перед записью оттенка: слайдер тянут непрерывно, писать на каждый
/// кадр в хранилище незачем.
const _hueSaveDebounce = Duration(milliseconds: 500);

/// BLoC настроек приложения.
///
/// Живёт в app-скоупе: настройки читает и экран настроек, и тема приложения,
/// и экран прохождения теста.
final class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final ISettingsStorage _settingsStorage;
  final IStatsExportService _statsExportService;
  final ISystemColorSource _systemColorSource;

  SettingsBloc({
    required ISettingsStorage settingsStorage,
    required IStatsExportService statsExportService,
    required ISystemColorSource systemColorSource,
  })  : _settingsStorage = settingsStorage,
        _statsExportService = statsExportService,
        _systemColorSource = systemColorSource,
        super(SettingsState(settings: settingsStorage.get())) {
    on<_SettingsEvent$Started>(_onStarted);
    on<_SettingsEvent$ThemeModeChanged>(_onThemeModeChanged);
    on<_SettingsEvent$ColorStyleChanged>(_onColorStyleChanged);
    on<_SettingsEvent$LanguageChanged>(_onLanguageChanged);
    on<_SettingsEvent$AnimationDurationChanged>(_onAnimationDurationChanged);
    on<_SettingsEvent$CardFontSizeChanged>(_onCardFontSizeChanged);
    on<_SettingsEvent$AccentColorHueChanged>(_onAccentColorHueChanged);
    on<_SettingsEvent$AccentColorHueCommitted>(
      _onAccentColorHueCommitted,
      transformer: debounce(_hueSaveDebounce),
    );
    on<_SettingsEvent$SystemColorsToggled>(_onSystemColorsToggled);
    on<_SettingsEvent$SystemAccentRefreshRequested>(
      _onSystemAccentRefreshRequested,
    );
    on<_SettingsEvent$StatsExportRequested>(_onStatsExportRequested);
  }

  Future<void> _onStarted(
    _SettingsEvent$Started event,
    Emitter<SettingsState> emit,
  ) async {
    // Акцент системы нужен теме с первого кадра настроек, версия — нет.
    emit(state.copyWith(systemAccent: await _loadSystemAccent()));
    final info = await PackageInfo.fromPlatform();
    emit(state.copyWith(
      settings: _settingsStorage.get(),
      appVersion: '${info.version} (${info.buildNumber})',
    ));
  }

  /// Оттенок пользователя не трогаем: он возвращается при выключении.
  void _onSystemColorsToggled(
    _SettingsEvent$SystemColorsToggled event,
    Emitter<SettingsState> emit,
  ) {
    _save(
      emit,
      (current) => current.copyWith(useSystemColors: event.isEnabled),
    );
  }

  Future<void> _onSystemAccentRefreshRequested(
    _SettingsEvent$SystemAccentRefreshRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final accent = await _loadSystemAccent();
    if (accent != state.systemAccent) {
      emit(state.copyWith(systemAccent: accent));
    }
  }

  /// Сбой чтения — не повод ронять настройки: остаёмся на акценте
  /// пользователя, а ошибка уходит наблюдателю блоков.
  Future<Color?> _loadSystemAccent() async {
    try {
      return await _systemColorSource.loadAccent();
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);

      return null;
    }
  }

  void _onThemeModeChanged(
    _SettingsEvent$ThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) {
    _save(emit, (current) => current.copyWith(themeMode: event.mode));
  }

  void _onColorStyleChanged(
    _SettingsEvent$ColorStyleChanged event,
    Emitter<SettingsState> emit,
  ) {
    _save(emit, (current) => current.copyWith(colorStyle: event.style));
  }

  void _onLanguageChanged(
    _SettingsEvent$LanguageChanged event,
    Emitter<SettingsState> emit,
  ) {
    _save(emit, (current) => current.copyWith(language: event.language));
  }

  void _onAnimationDurationChanged(
    _SettingsEvent$AnimationDurationChanged event,
    Emitter<SettingsState> emit,
  ) {
    _save(
      emit,
      (current) => current.copyWith(animationDurationMs: event.value.round()),
    );
  }

  void _onCardFontSizeChanged(
    _SettingsEvent$CardFontSizeChanged event,
    Emitter<SettingsState> emit,
  ) {
    _save(emit, (current) => current.copyWith(cardFontSize: event.value));
  }

  /// Превью цвета обновляем сразу, а запись откладываем.
  void _onAccentColorHueChanged(
    _SettingsEvent$AccentColorHueChanged event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(pendingHue: event.value));
    add(SettingsEvent.accentColorHueCommitted(value: event.value));
  }

  void _onAccentColorHueCommitted(
    _SettingsEvent$AccentColorHueCommitted event,
    Emitter<SettingsState> emit,
  ) {
    final updated = _settingsStorage.get().copyWith(accentColorHue: event.value);
    _settingsStorage.save(updated);
    emit(state.copyWith(settings: updated, pendingHue: null));
  }

  Future<void> _onStatsExportRequested(
    _SettingsEvent$StatsExportRequested event,
    Emitter<SettingsState> emit,
  ) async {
    if (state.isExporting) return;

    emit(state.copyWith(isExporting: true));
    final result = await _statsExportService.export(
      dialogTitle: event.dialogTitle,
    );
    emit(state.copyWith(
      isExporting: false,
      exportResult: SideEffectValue(result),
    ));
  }

  void _save(
    Emitter<SettingsState> emit,
    SettingsDto Function(SettingsDto current) update,
  ) {
    final updated = update(_settingsStorage.get());
    _settingsStorage.save(updated);
    emit(state.copyWith(settings: updated));
  }
}
