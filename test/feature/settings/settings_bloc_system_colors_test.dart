import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:quizzerg/feature/question_stats/domain/service/i_stats_export_service.dart';
import 'package:quizzerg/feature/settings/domain/bloc/settings_bloc.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/persistence/settings/i_settings_storage.dart';
import 'package:quizzerg/uikit/theme/system_color/i_system_color_source.dart';

const _green = Color(0xFF2E7D32);
const _blue = Color(0xFF1565C0);

class _FakeStorage implements ISettingsStorage {
  final ValueNotifier<SettingsDto> _notifier;

  _FakeStorage(SettingsDto initial) : _notifier = ValueNotifier(initial);

  @override
  SettingsDto get() => _notifier.value;

  @override
  ValueListenable<SettingsDto> get listenable => _notifier;

  @override
  void save(SettingsDto dto) => _notifier.value = dto;
}

class _FakeExport implements IStatsExportService {
  @override
  Future<StatsExportResult> export({required String dialogTitle}) async =>
      const StatsExportEmpty();
}

class _FakeSystemColors implements ISystemColorSource {
  Color? accent;
  bool isFailing = false;

  _FakeSystemColors(this.accent);

  @override
  Future<Color?> loadAccent() async {
    if (isFailing) throw StateError('нет канала');

    return accent;
  }
}

void main() {
  late _FakeStorage storage;
  late _FakeSystemColors system;
  late SettingsBloc bloc;

  SettingsBloc build({Color? accent, SettingsDto dto = const SettingsDto()}) {
    storage = _FakeStorage(dto);
    system = _FakeSystemColors(accent);

    return bloc = SettingsBloc(
      settingsStorage: storage,
      statsExportService: _FakeExport(),
      systemColorSource: system,
    );
  }

  /// Ждёт, пока блок обработает уже добавленные события.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'karto4ki',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  tearDown(() => bloc.close());

  test('на старте читается акцент системы', () async {
    build(accent: _green).add(const SettingsEvent.started());
    await settle();

    expect(bloc.state.systemAccent, _green);
    expect(bloc.state.hasSystemColors, isTrue);
  });

  test('без системных цветов настройка недоступна и не действует', () async {
    build(
      dto: const SettingsDto(useSystemColors: true),
    ).add(const SettingsEvent.started());
    await settle();

    expect(bloc.state.hasSystemColors, isFalse);
    expect(bloc.state.usesSystemColors, isFalse);
  });

  test('включение и выключение не трогают оттенок пользователя', () async {
    build(
      accent: _green,
      dto: const SettingsDto(accentColorHue: 120),
    ).add(const SettingsEvent.started());
    await settle();

    bloc.add(const SettingsEvent.systemColorsToggled(isEnabled: true));
    await settle();
    expect(bloc.state.usesSystemColors, isTrue);
    expect(storage.get().useSystemColors, isTrue);
    expect(storage.get().accentColorHue, 120);

    bloc.add(const SettingsEvent.systemColorsToggled(isEnabled: false));
    await settle();
    expect(bloc.state.usesSystemColors, isFalse);
    expect(storage.get().useSystemColors, isFalse);
    expect(bloc.state.accentColorHue, 120);
  });

  test('после смены обоев акцент перечитывается', () async {
    build(accent: _green).add(const SettingsEvent.started());
    await settle();

    system.accent = _blue;
    bloc.add(const SettingsEvent.systemAccentRefreshRequested());
    await settle();

    expect(bloc.state.systemAccent, _blue);
  });

  test('сбой чтения системного цвета оставляет акцент пользователя', () async {
    build(accent: _green, dto: const SettingsDto(useSystemColors: true));
    system.isFailing = true;
    final errors = <Object>[];
    bloc.stream.listen((_) {}, onError: errors.add);

    bloc.add(const SettingsEvent.systemAccentRefreshRequested());
    await settle();

    expect(bloc.state.usesSystemColors, isFalse);
    expect(bloc.isClosed, isFalse);
  });

  test('настройки без нового поля читаются с выключенными цветами системы', () {
    final dto = SettingsDto.fromJson(const {'accentColorHue': 120.0});

    expect(dto.useSystemColors, isFalse);
    expect(dto.accentColorHue, 120);
  });
}
