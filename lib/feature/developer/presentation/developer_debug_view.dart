import 'package:flutter/material.dart';
import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/developer/domain/bloc/debug_bloc.dart';
import 'package:quizzerg/feature/developer/presentation/developer_debug_screen.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiment.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/appbar/karto4ki_app_bar.dart';
import 'package:quizzerg/uikit/buttons/app_button_group.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/fields/karto4ki_text_field.dart';
import 'package:quizzerg/uikit/scaffold/app_scaffold.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// UI дебаг-экрана. Строки не локализуются — экран только для разработки.
class DeveloperDebugView extends StatelessWidget {
  final IDeveloperDebugViewModel viewModel;

  const DeveloperDebugView({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: DefaultAppBar.withBack(
        title: const Text('Дебаг'),
        onBackPressed: viewModel.onBackPressed,
      ),
      body: StateStreamableBuilder<DebugState>(
        bloc: viewModel.debugState,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            _EnvironmentCard(baseUrl: state.baseUrl),
            const Height(16),
            _ExperimentsCard(
              selectedVariants: state.experimentVariants,
              onVariantSelected: viewModel.onExperimentVariantSelected,
            ),
            const Height(16),
            _ProxyCard(viewModel: viewModel, savedProxyUrl: state.proxyUrl),
            const Height(16),
            _UikitCatalogCard(onOpenPressed: viewModel.onUikitCatalogPressed),
          ],
        ),
      ),
    );
  }
}

/// Текущее окружение — чтобы не гадать, куда именно уходят запросы.
class _EnvironmentCard extends StatelessWidget {
  final String baseUrl;

  const _EnvironmentCard({required this.baseUrl});

  @override
  Widget build(BuildContext context) {
    return _DebugCard(
      icon: Icons.dns_outlined,
      title: 'Окружение',
      children: [
        SelectableText(baseUrl, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

/// Эксперименты интерфейса из реестра [Experiments]: у каждого название,
/// пояснение и выбор варианта. Выбор действует сразу, без перезапуска.
class _ExperimentsCard extends StatelessWidget {
  final Map<String, ExperimentVariant> selectedVariants;
  final void Function(Experiment<ExperimentVariant>, ExperimentVariant)
      onVariantSelected;

  const _ExperimentsCard({
    required this.selectedVariants,
    required this.onVariantSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _DebugCard(
      icon: Icons.science_rounded,
      title: 'Эксперименты',
      fadeInDelay: const Duration(milliseconds: 40),
      children: [
        for (final (index, experiment) in Experiments.all.indexed) ...[
          if (index > 0) const Height(20),
          Text(experiment.title, style: theme.textTheme.labelLarge),
          const Height(4),
          Text(
            experiment.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Height(12),
          AppButtonGroup(
            key: ValueKey(experiment.key),
            items: [
              for (final variant in experiment.variants)
                AppButtonGroupItem(label: variant.label),
            ],
            selectedIndex: experiment.variants.indexOf(
              selectedVariants[experiment.key] ?? experiment.defaultVariant,
            ),
            onSelectedChanged: (variantIndex) => onVariantSelected(
              experiment,
              experiment.variants[variantIndex],
            ),
          ),
        ],
      ],
    );
  }
}

class _ProxyCard extends StatelessWidget {
  final IDeveloperDebugViewModel viewModel;
  final String? savedProxyUrl;

  const _ProxyCard({required this.viewModel, required this.savedProxyUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _DebugCard(
      icon: Icons.swap_horiz,
      title: 'Прокси',
      fadeInDelay: const Duration(milliseconds: 80),
      children: [
        Text(
          'Адрес снифера в формате host:port. Уже открытые соединения берутся '
          'из пула — после смены прокси надёжнее перезапустить приложение.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Height(16),
        Karto4kiTextField(
          controller: viewModel.proxyController,
          labelText: 'Прокси',
          hintText: '192.168.0.2:8888',
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          onEditingComplete: viewModel.onApplyProxyPressed,
        ),
        const Height(16),
        Karto4kiButton(
          label: 'Подключить',
          icon: Icons.check,
          isExpanded: true,
          onPressed: viewModel.onApplyProxyPressed,
        ),
        const Height(8),
        Karto4kiButton(
          label: 'Выключить',
          icon: Icons.close,
          isExpanded: true,
          variant: Karto4kiButtonVariant.ghost,
          onPressed: viewModel.onClearProxyPressed,
        ),
        const Height(12),
        Text(
          savedProxyUrl == null
              ? 'Сейчас: прокси выключен'
              : 'Сейчас: $savedProxyUrl',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _UikitCatalogCard extends StatelessWidget {
  final VoidCallback onOpenPressed;

  const _UikitCatalogCard({required this.onOpenPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _DebugCard(
      icon: Icons.widgets_outlined,
      title: 'UIKit',
      fadeInDelay: const Duration(milliseconds: 160),
      children: [
        Text(
          'Все компоненты lib/uikit и Material 3 Expressive на одном экране.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Height(16),
        Karto4kiButton(
          label: 'Открыть каталог',
          icon: Icons.arrow_forward,
          isExpanded: true,
          variant: Karto4kiButtonVariant.secondary,
          onPressed: onOpenPressed,
        ),
      ],
    );
  }
}

/// Карточка-блок дебаг-экрана: иконка, заголовок и содержимое.
class _DebugCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;
  final Duration fadeInDelay;

  const _DebugCard({
    required this.icon,
    required this.title,
    required this.children,
    this.fadeInDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ContentCard(
      fadeIn: true,
      fadeInDelay: fadeInDelay,
      borderRadius: BorderRadius.circular(AppDimens.radius28),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const Width(12),
              Text(title, style: theme.textTheme.titleMedium),
            ],
          ),
          const Height(16),
          ...children,
        ],
      ),
    );
  }
}
