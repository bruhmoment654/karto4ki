import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quizzerg/core/feature/core/failure.dart';
import 'package:quizzerg/feature/auth/domain/bloc/auth_bloc.dart';
import 'package:quizzerg/feature/auth/domain/entity/auth_user_entity.dart';
import 'package:quizzerg/feature/profile/domain/bloc/profile_bloc.dart';
import 'package:quizzerg/feature/profile/domain/entity/profile_summary_entity.dart';
import 'package:quizzerg/feature/profile/presentation/profile_screen.dart';
import 'package:quizzerg/feature/profile/presentation/profile_view.dart';
import 'package:quizzerg/feature/sync/domain/bloc/sync_bloc.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';
import 'package:quizzerg/uikit/theme/palette/monochrome_palette.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/fake_state_streamable.dart';
import '../../../util/golden_locales.dart';

// --- Mocks ---

class _MockViewModel implements IProfileViewModel {
  _MockViewModel({
    required ProfileState profileState,
    required AuthState authState,
    SyncStatus syncStatus = const SyncStatus.disabled(),
  }) : profileState = FakeStateStreamable(profileState),
       authState = FakeStateStreamable(authState),
       syncState = FakeStateStreamable(SyncState(status: syncStatus));

  @override
  final StateStreamable<ProfileState> profileState;

  @override
  final StateStreamable<AuthState> authState;

  @override
  final StateStreamable<SyncState> syncState;

  @override
  void onSyncTap() {}

  @override
  void onSyncStatusTap() {}

  @override
  void onSignInTap() {}

  @override
  Future<void> onSignOutTap() async {}

  @override
  void onStatsTap() {}

  @override
  void onSettingsTap() {}

  @override
  void onRetryTap() {}
}

class _TestFailure extends Failure {
  const _TestFailure({super.message});
}

// --- Test Data ---

const _user = AuthUserEntity(
  id: 'user-1',
  email: 'artem.kuznetsov@gmail.com',
  plan: 'free',
  displayName: 'Артём Кузнецов',
);

const _summary = ProfileSummaryEntity(
  answersTotal: 278,
  correctTotal: 247,
  accuracyPercent: 89,
  totalCards: 200,
  masteredCount: 142,
  masteredPercent: 71,
  flawlessCount: 120,
  flawlessPercent: 60,
  weakCardsCount: 14,
  currentStreak: 12,
  bestStreak: 21,
  activeDaysCount: 34,
  avgAnswersPerDay: 8.2,
  weekActivity: [true, true, false, true, true, false, false],
  todayWeekdayIndex: 4,
  groupsCount: 3,
  testsCount: 19,
);

const _emptySummary = ProfileSummaryEntity(
  answersTotal: 0,
  correctTotal: 0,
  accuracyPercent: 0,
  totalCards: 0,
  masteredCount: 0,
  masteredPercent: 0,
  flawlessCount: 0,
  flawlessPercent: 0,
  weakCardsCount: 0,
  currentStreak: 0,
  bestStreak: 0,
  activeDaysCount: 0,
  avgAnswersPerDay: 0,
  weekActivity: [false, false, false, false, false, false, false],
  todayWeekdayIndex: 2,
  groupsCount: 0,
  testsCount: 0,
);

// --- Golden Tests ---

/// Плашки профиля вращаются бесконечно, а `zolotoTest` снимает кадр через
/// `pumpAndSettle` — он бы завис. В reduced-motion вращения нет, а числа и
/// кольцо сразу на финальных значениях: кадр тот же, что после анимаций.
Widget _reducedMotion(BuildContext context, {required Widget child}) =>
    MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child,
    );

Widget _profile(ProfileSummaryEntity summary) => ProfileView(
      viewModel: _MockViewModel(
        profileState: ProfileState.loaded(summary: summary),
        authState: const AuthState.unauthorized(),
      ),
    );

void main() {
  // Высота больше экрана: плитки метрик внизу должны быть видны целиком.
  const tall = TestHeight$Fixed(1200);

  // 1. Сводка с данными
  Zoloto.zolotoTest(
    'profile_with_data',
    testHeight: tall,
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: _profile(_summary),
    ),
  );

  Zoloto.zolotoTest(
    'profile_with_data_light',
    testHeight: tall,
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: Theme(data: AppTheme.light(), child: _profile(_summary)),
    ),
  );

  Zoloto.zolotoTest(
    'profile_with_data_monochrome_light',
    testHeight: tall,
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: Theme(
        data: AppTheme.light(palette: const MonochromePalette()),
        child: _profile(_summary),
      ),
    ),
  );

  // 1а. Английский и французский: подписи плиток и дни недели подобраны
  // по ширине.
  for (final locale in goldenLocales) {
    Zoloto.zolotoTest(
      'profile_with_data_l10n_${locale.languageCode}',
      testHeight: tall,
      widgetBuilder: (context, tester, testCase) => goldenLocalized(
        locale,
        Builder(
          builder: (context) =>
              _reducedMotion(context, child: _profile(_summary)),
        ),
      ),
    );
  }

  // 2. Пустое состояние (нет статистики) — нули
  Zoloto.zolotoTest(
    'profile_empty',
    testHeight: tall,
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: _profile(_emptySummary),
    ),
  );

  // 3. Авторизован, всё синхронизировано. Время последней синхронизации не
  // задано, чтобы подпись не зависела от «сейчас».
  Zoloto.zolotoTest(
    'profile_signed_in_synced',
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: ProfileView(
        viewModel: _MockViewModel(
          profileState: const ProfileState.loaded(summary: _summary),
          authState: const AuthState.authorized(user: _user),
          syncStatus: const SyncStatus.synced(),
        ),
      ),
    ),
  );

  // 4. Сессия истекла: карточка «Сессия истекла» с кнопкой «Войти».
  Zoloto.zolotoTest(
    'profile_signed_in_expired',
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: ProfileView(
        viewModel: _MockViewModel(
          profileState: const ProfileState.loaded(summary: _summary),
          authState: const AuthState.expired(user: _user),
          syncStatus: const SyncStatus.expired(),
        ),
      ),
    ),
  );

  // 5. Ошибка загрузки
  Zoloto.zolotoTest(
    'profile_error',
    widgetBuilder: (context, tester, testCase) => _reducedMotion(
      context,
      child: ProfileView(
        viewModel: _MockViewModel(
          profileState: const ProfileState.error(
            failure: _TestFailure(message: 'boom'),
          ),
          authState: const AuthState.unauthorized(),
        ),
      ),
    ),
  );
}
