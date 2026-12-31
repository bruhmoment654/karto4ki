import 'package:flutter/material.dart';

import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/auth/domain/bloc/auth_bloc.dart';
import 'package:quizzerg/feature/auth/presentation/auth_screen.dart';
import 'package:quizzerg/feature/auth/presentation/widget/auth_lattice_background.dart';
import 'package:quizzerg/feature/auth/presentation/widget/auth_provider_button.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/motion/fade_in.dart';
import 'package:quizzerg/uikit/scaffold/app_scaffold.dart';
import 'package:quizzerg/uikit/spacing/height.dart';

class AuthView extends StatelessWidget {
  final IAuthViewModel viewModel;

  const AuthView({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: false,
      body: Stack(
        children: [
          const Positioned.fill(child: AuthLatticeBackground()),
          SafeArea(
            child: Column(
              children: [
                _BackRow(onBackTap: viewModel.onBackTap),
                Expanded(
                  child: StateStreamableBuilder<AuthState>(
                    bloc: viewModel.authState,
                    builder: (context, state) => _Content(
                      viewModel: viewModel,
                      state: state,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  final VoidCallback onBackTap;

  const _BackRow({required this.onBackTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: SizedBox(
        height: 56,
        child: Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBackTap,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final IAuthViewModel viewModel;
  final AuthState state;

  /// Шаг каскада появления — из `ANIMATIONS.md`.
  static const _appearStep = Duration(milliseconds: 60);

  const _Content({required this.viewModel, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isAuthorizing = state.isAuthorizing;

    // Прокрутка от низа: на низком экране и крупном шрифте колонка не
    // переполняется, а обычный экран выглядит как раньше — контент прижат
    // к низу.
    return SingleChildScrollView(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeIn(
            child: Text(
              l10n.authTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Height(10),
          FadeIn(
            delay: _appearStep,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                l10n.authSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const Height(30),
          FadeIn(
            delay: _appearStep * 2,
            child: AuthProviderButton(
              provider: AuthProvider.google,
              isLoading: isAuthorizing,
              onPressed: isAuthorizing ? null : viewModel.onSignInTap,
            ),
          ),
          const Height(18),
          FadeIn(
            delay: _appearStep * 3,
            child: Karto4kiButton(
              label: l10n.authContinueAsGuest,
              variant: Karto4kiButtonVariant.ghost,
              isExpanded: true,
              onPressed: isAuthorizing ? null : viewModel.onBackTap,
            ),
          ),
          const Height(14),
          FadeIn(
            delay: _appearStep * 4,
            child: Align(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  l10n.authLegalNote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
