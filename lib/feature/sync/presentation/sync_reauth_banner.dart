import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/sync/domain/bloc/sync_bloc.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/motion/app_animated_size.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Постоянный баннер «нужно войти заново» под шапкой.
///
/// Не снек: не перекрывает контент и не исчезает сам, пока пользователь
/// не перелогинится. Кнопка «Позже» скрывает баннер до перезапуска —
/// состояние всё равно остаётся видно в индикаторе шапки.
class SyncReauthBanner extends StatefulWidget {
  final StateStreamable<SyncState> syncState;
  final VoidCallback onSignInTap;

  const SyncReauthBanner({
    required this.syncState,
    required this.onSignInTap,
    super.key,
  });

  @override
  State<SyncReauthBanner> createState() => _SyncReauthBannerState();
}

class _SyncReauthBannerState extends State<SyncReauthBanner> {
  final ValueNotifier<bool> _isDismissed = ValueNotifier(false);

  @override
  void dispose() {
    _isDismissed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isDismissed,
      builder: (context, isDismissed, child) {
        return StateStreamableBuilder<SyncState>(
          bloc: widget.syncState,
          // Баннер раскрывается и сворачивается, список под ним доезжает,
          // а не прыгает.
          builder: (context, state) => AppAnimatedSize(
            child: AppAnimatedSwitcher(
              alignment: Alignment.topCenter,
              child: !isDismissed && state.status.isExpired
                  ? _Banner(
                      key: const ValueKey('sync_reauth_banner'),
                      onSignInTap: widget.onSignInTap,
                      onLaterTap: () => _isDismissed.value = true,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  final VoidCallback onSignInTap;
  final VoidCallback onLaterTap;

  const _Banner({
    required this.onSignInTap,
    required this.onLaterTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppDimens.radius20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_person_rounded,
              size: 22,
              color: colorScheme.onErrorContainer,
            ),
            const Width(14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.syncReauthTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  const Height(3),
                  Text(
                    l10n.syncReauthBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  const Height(12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppTextButton(
                        onPressed: onLaterTap,
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.onErrorContainer,
                        ),
                        child: Text(l10n.syncReauthLater),
                      ),
                      const Width(8),
                      AppFilledButton(
                        onPressed: onSignInTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.onErrorContainer,
                          foregroundColor: colorScheme.errorContainer,
                        ),
                        child: Text(l10n.syncReauthSignIn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
