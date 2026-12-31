import 'package:flutter/material.dart';
import 'package:quizzerg/feature/auth/domain/entity/auth_user_entity.dart';
import 'package:quizzerg/feature/profile/presentation/widget/profile_account_card.dart';
import 'package:quizzerg/feature/profile/presentation/widget/profile_sign_in_card.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:zoloto/zoloto.dart';

import '../../../util/golden_themes.dart';

const _user = AuthUserEntity(
  id: 'user-1',
  email: 'artem.kuznetsov@gmail.com',
  plan: 'free',
  displayName: 'Артём Кузнецов',
);

const _userWithoutName = AuthUserEntity(
  id: 'user-2',
  email: 'artem.kuznetsov@gmail.com',
  plan: 'free',
);

/// `Align` — чтобы карточка мерилась по содержимому, а не по экрану.
Widget _wrap(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );

/// Обе карточки аккаунта в одной палитре: гость и вошедший.
Widget _bothCards(ThemeData theme) => goldenThemed(
      theme,
      _wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileSignInCard(onTap: () {}),
            const Height(12),
            const ProfileAccountCard(user: _user),
          ],
        ),
      ),
    );

void main() {
  Zoloto.zolotoTest(
    'profile_account_card',
    widgetBuilder: (context, tester, testCase) =>
        _wrap(const ProfileAccountCard(user: _user)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // Имени нет — берём часть почты до @, инициалы остаются фолбэком аватара.
  Zoloto.zolotoTest(
    'profile_account_card_no_name',
    widgetBuilder: (context, tester, testCase) =>
        _wrap(const ProfileAccountCard(user: _userWithoutName)),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_sign_in_card',
    widgetBuilder: (context, tester, testCase) =>
        _wrap(ProfileSignInCard(onTap: () {})),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_account_cards_light',
    widgetBuilder: (context, tester, testCase) =>
        _bothCards(GoldenThemes.light),
    testHeight: const TestHeight$BasedOnContent(),
  );

  // В светлом монохроме заглушка аватара сливалась с карточкой.
  Zoloto.zolotoTest(
    'profile_account_cards_light_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        _bothCards(GoldenThemes.lightMonochrome),
    testHeight: const TestHeight$BasedOnContent(),
  );

  Zoloto.zolotoTest(
    'profile_account_cards_monochrome',
    widgetBuilder: (context, tester, testCase) =>
        _bothCards(GoldenThemes.darkMonochrome),
    testHeight: const TestHeight$BasedOnContent(),
  );
}
