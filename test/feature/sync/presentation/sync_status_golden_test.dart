import 'package:flutter/material.dart';
import 'package:quizzerg/feature/sync/domain/bloc/sync_bloc.dart';
import 'package:quizzerg/feature/sync/domain/entity/sync_progress.dart';
import 'package:quizzerg/feature/sync/presentation/sync_reauth_banner.dart';
import 'package:quizzerg/feature/sync/presentation/sync_status_card.dart';
import 'package:quizzerg/feature/sync/presentation/sync_status_dialog.dart';
import 'package:quizzerg/feature/sync/presentation/widget/sync_status_badge.dart';
import 'package:quizzerg/network/error/api_exception.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_themes.dart';

/// «Сейчас» и момент синхронизации фиксированы: иначе подписи
/// («2 минуты назад», «сегодня в 13:22») меняли бы golden на границе минуты.
final _now = DateTime.utc(2026, 9, 2, 13, 30);
final _lastSyncedAt = _now.subtract(const Duration(minutes: 2));

SyncState _state(SyncStatus status) => SyncState(status: status);

/// Прокрутка — чтобы карточка мерилась по содержимому, а не по экрану:
/// внутри неё `Align`, который в ограниченной высоте растягивается.
Widget _card(SyncStatus status) => SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: SyncStatusCardView(
    state: _state(status),
    onSignInTap: () {},
    onSyncTap: () {},
    onCardTap: () {},
    now: _now,
  ),
);

/// Диалог показывает абсолютное время в таймзоне устройства, поэтому
/// в golden'ах даты нет: подпись «сегодня в 13:22» зависела бы от TZ машины.
/// Форматирование покрыто юнит-тестом `sync_time_format_test.dart`.
Widget _dialog(SyncStatus status) => Center(
  child: SyncStatusDialogView(
    state: _state(status),
    onSignInTap: () {},
    onSyncTap: () {},
    onCloseTap: () {},
    now: _now,
  ),
);

const _syncing = SyncStatus.syncing(
  progress: SyncProgress(value: 0.4, done: 48, total: 120),
);

/// Все состояния, которые видит вошедший пользователь.
final _allStatuses = <SyncStatus>[
  SyncStatus.synced(lastSyncedAt: _lastSyncedAt),
  _syncing,
  SyncStatus.notSynced(pending: 4, lastSyncedAt: _lastSyncedAt),
  SyncStatus.offline(pending: 2, lastSyncedAt: _lastSyncedAt),
  SyncStatus.expired(lastSyncedAt: _lastSyncedAt),
  SyncStatus.failed(
    error: const UnknownApiException(),
    pending: 1,
    lastSyncedAt: _lastSyncedAt,
  ),
];

/// Лоадер и спиннер крутятся бесконечно, а `zolotoTest` ждёт
/// `pumpAndSettle`: тикеры выключены, анимации — в reduced-motion.
Widget _frozen(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: TickerMode(enabled: false, child: child),
  ),
);

Widget _allCards() => _frozen(
  SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final status in _allStatuses) ...[
            if (status != _allStatuses.first) const Height(12),
            SyncStatusCardView(
              state: _state(status),
              onSignInTap: () {},
              onSyncTap: () {},
              onCardTap: () {},
              now: _now,
            ),
          ],
        ],
      ),
    ),
  ),
);

/// Индикаторы шапки во всех состояниях — на фоне экрана, как в шапке групп.
Widget _badges() => _frozen(
  Builder(
    builder: (context) => Container(
      color: Theme.of(context).colorScheme.surface,
      alignment: Alignment.topCenter,
      child: _badgesRow(),
    ),
  ),
);

Widget _badgesRow() => Padding(
  padding: const EdgeInsets.all(16),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final status in _allStatuses) ...[
        if (status != _allStatuses.first) const Width(8),
        SyncStatusBadgeView(state: _state(status), onTap: () {}, now: _now),
      ],
    ],
  ),
);

Widget _banner() => Align(
  alignment: Alignment.topCenter,
  child: Padding(
    padding: const EdgeInsets.only(top: 16),
    child: SyncReauthBanner(
      syncState: FakeStateStreamable(_state(const SyncStatus.expired())),
      onSignInTap: () {},
    ),
  ),
);

void main() {
  // Карточка профиля по одному состоянию. Syncing — в общих снимках
  // `sync_cards_*` ниже: там тикеры выключены.
  Zoloto.zolotoTest(
    'sync_card_synced',
    widgetBuilder: (context, tester, testCase) =>
        _card(SyncStatus.synced(lastSyncedAt: _lastSyncedAt)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_card_not_synced',
    widgetBuilder: (context, tester, testCase) =>
        _card(SyncStatus.notSynced(pending: 4, lastSyncedAt: _lastSyncedAt)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_card_offline',
    widgetBuilder: (context, tester, testCase) =>
        _card(SyncStatus.offline(pending: 2, lastSyncedAt: _lastSyncedAt)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_card_expired',
    widgetBuilder: (context, tester, testCase) =>
        _card(SyncStatus.expired(lastSyncedAt: _lastSyncedAt)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_card_failed',
    widgetBuilder: (context, tester, testCase) => _card(
      SyncStatus.failed(
        error: const UnknownApiException(),
        pending: 1,
        lastSyncedAt: _lastSyncedAt,
      ),
    ),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Диалог по тапу на индикатор.
  Zoloto.zolotoTest(
    'sync_dialog_synced',
    widgetBuilder: (context, tester, testCase) =>
        _dialog(const SyncStatus.synced()),
  );

  Zoloto.zolotoTest(
    'sync_dialog_not_synced',
    widgetBuilder: (context, tester, testCase) =>
        _dialog(const SyncStatus.notSynced(pending: 4)),
  );

  Zoloto.zolotoTest(
    'sync_dialog_offline',
    widgetBuilder: (context, tester, testCase) =>
        _dialog(const SyncStatus.offline(pending: 2)),
  );

  Zoloto.zolotoTest(
    'sync_dialog_expired',
    widgetBuilder: (context, tester, testCase) =>
        _dialog(const SyncStatus.expired()),
  );

  Zoloto.zolotoTest(
    'sync_dialog_failed',
    widgetBuilder: (context, tester, testCase) => _dialog(
      const SyncStatus.failed(error: UnknownApiException(), pending: 1),
    ),
  );

  Zoloto.zolotoTest(
    'sync_dialog_syncing',
    widgetBuilder: (context, tester, testCase) => _frozen(_dialog(_syncing)),
  );

  Zoloto.zolotoTest(
    'sync_dialog_offline_light',
    widgetBuilder: (context, tester, testCase) => goldenThemed(
      GoldenThemes.light,
      _dialog(const SyncStatus.offline(pending: 2)),
    ),
  );

  Zoloto.zolotoTest(
    'sync_dialog_syncing_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.darkMonochrome, _frozen(_dialog(_syncing))),
  );

  // Все состояния карточки разом, включая syncing.
  Zoloto.zolotoTest(
    'sync_cards',
    widgetBuilder: (context, tester, testCase) => _allCards(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_cards_light',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.light, _allCards()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_cards_light_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.lightMonochrome, _allCards()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Индикатор в шапке.
  Zoloto.zolotoTest(
    'sync_badges',
    widgetBuilder: (context, tester, testCase) => _badges(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_badges_light',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.light, _badges()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_badges_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.darkMonochrome, _badges()),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Баннер «нужно войти заново» под шапкой.
  Zoloto.zolotoTest(
    'sync_reauth_banner',
    widgetBuilder: (context, tester, testCase) => _banner(),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'sync_reauth_banner_light',
    widgetBuilder: (context, tester, testCase) =>
        goldenThemed(GoldenThemes.light, _banner()),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
