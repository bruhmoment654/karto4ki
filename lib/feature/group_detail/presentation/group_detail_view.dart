import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/group_detail/domain/bloc/group_detail_bloc.dart';
import 'package:quizzerg/feature/group_detail/presentation/group_detail_screen.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/group_summary_card.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/swipe_reveal_action.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/test_stats_card.dart';
import 'package:quizzerg/feature/groups_list/domain/entity/test_group_entity.dart';
import 'package:quizzerg/feature/groups_list/presentation/widget/reorderable_cards_sliver.dart';
import 'package:quizzerg/feature/question_stats/presentation/study_progress_format.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/appbar/app_header_mode_action.dart';
import 'package:quizzerg/uikit/appbar/app_page_header.dart';
import 'package:quizzerg/uikit/buttons/app_fab.dart';
import 'package:quizzerg/uikit/empty_state/app_empty_state.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/scaffold/app_scaffold.dart';

/// UI-слой экрана деталки группы.
class GroupDetailView extends StatelessWidget {
  final IGroupDetailViewModel viewModel;

  const GroupDetailView({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return StateStreamableBuilder<GroupDetailState>(
      bloc: viewModel.groupDetailState,
      builder: (context, state) => ValueListenableBuilder<Set<String>>(
        valueListenable: viewModel.removedTestIds,
        builder: (context, removedIds, _) => _buildScaffold(
          context,
          state,
          // Убранные тесты пропадают сразу, ещё до записи в базу: снек
          // «Отменить» может вернуть их на место.
          tests: switch (state) {
            GroupDetailState$Loaded(:final tests) => tests
                .where((test) => !removedIds.contains(test.id))
                .toList(),
            _ => const [],
          },
        ),
      ),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    GroupDetailState state, {
    required List<TestEntity> tests,
  }) {
    return AppScaffold(
      useSafeArea: false,
      // В пустой группе новый тест предлагает кнопка пустого состояния —
      // FAB рядом с ней дублировал бы действие.
      floatingActionButton:
          state is GroupDetailState$Loaded &&
                  tests.isNotEmpty &&
                  !state.isReordering
              ? AppFloatingActionButton(
                  label: context.l10n.groupDetailNewTestButton,
                  onPressed: viewModel.onAddTestPressed,
                )
              : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: switch (state) {
        GroupDetailState$Loading() => const Center(
            child: CircularProgressIndicator(),
          ),
        GroupDetailState$Error(:final failure) => Center(
            child: Text(
              context.l10n.groupDetailErrorMessage(
                failure.message ?? context.l10n.groupDetailUnknownError,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        // «Назад» в режиме перетаскивания отменяет его, а не уводит с экрана.
        GroupDetailState$Loaded(:final group, :final isReordering) => PopScope(
            canPop: !isReordering,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) viewModel.onReorderCancelled();
            },
            child: _LoadedBody(
              group: group,
              tests: tests,
              isReordering: isReordering,
              viewModel: viewModel,
              onBackPressed: viewModel.onBackPressed,
            ),
          ),
      },
    );
  }
}

class _LoadedBody extends StatelessWidget {
  final TestGroupEntity group;
  final List<TestEntity> tests;
  final bool isReordering;
  final IGroupDetailViewModel viewModel;
  final VoidCallback onBackPressed;

  const _LoadedBody({
    required this.group,
    required this.tests,
    required this.isReordering,
    required this.viewModel,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (tests.isEmpty) {
      // Заглушка — по центру всего экрана, а не места под шапкой: иначе
      // она заметно съезжает вниз.
      return Stack(
        children: [
          Positioned.fill(
            child: _EmptyTestsPlaceholder(
              onAddTestPressed: viewModel.onAddTestPressed,
            ),
          ),
          _GroupDetailHeader(
            group: group,
            onBackPressed: onBackPressed,
            viewModel: viewModel,
          ),
        ],
      );
    }

    return AnimationLimiter(
      child: SwipeRevealScope(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _GroupDetailHeader(
                group: group,
                onBackPressed: onBackPressed,
                viewModel: viewModel,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GroupSummaryCard(progress: group.progress),
              ),
            ),
            const SliverToBoxAdapter(child: _TestsHeader()),
            _TestListSliver(
              tests: tests,
              isReordering: isReordering,
              viewModel: viewModel,
            ),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 80,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupDetailHeader extends StatelessWidget {
  final TestGroupEntity group;
  final VoidCallback onBackPressed;
  final IGroupDetailViewModel viewModel;

  const _GroupDetailHeader({
    required this.group,
    required this.onBackPressed,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    // Режим перетаскивания — состояние всей шапки: подзаголовок сменяет
    // подсказка, а кнопку настроек — «Готово».
    return StateStreamableBuilder<GroupDetailState>(
      bloc: viewModel.groupDetailState,
      builder: (context, state) {
        final isReordering = state.isReorderingOrFalse;

        return AppPageHeader.withBack(
          title: group.title,
          subtitle: isReordering
              ? context.l10n.commonReorderHint
              : StudyProgressFormat.groupSubtitle(
                  l10n: context.l10n,
                  testCount: group.testCount,
                  lastStudiedAt: group.progress.lastStudiedAt,
                  now: DateTime.now(),
                ),
          onBackPressed: onBackPressed,
          onTitlePressed: viewModel.onEditTitlePressed,
          action: AppHeaderModeAction(
            isEditing: isReordering,
            doneKey: const ValueKey('group_reorder_done'),
            doneTooltip: context.l10n.commonReorderDone,
            onDonePressed: viewModel.onReorderDonePressed,
            idle: AppHeaderIconAction(
              icon: Icons.tune_rounded,
              tooltip: context.l10n.groupDetailSettingsButton,
              onPressed: viewModel.onSettingsPressed,
            ),
          ),
        );
      },
    );
  }
}

class _EmptyTestsPlaceholder extends StatelessWidget {
  final VoidCallback onAddTestPressed;

  const _EmptyTestsPlaceholder({required this.onAddTestPressed});

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: context.l10n.groupDetailEmptyTitle,
      message: context.l10n.groupDetailEmptyMessage,
      primaryLabel: context.l10n.groupDetailNewTestButton,
      onPrimaryPressed: onAddTestPressed,
    );
  }
}

class _TestListSliver extends StatelessWidget {
  final List<TestEntity> tests;
  final bool isReordering;
  final IGroupDetailViewModel viewModel;

  const _TestListSliver({
    required this.tests,
    required this.isReordering,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: ReorderableCardsSliver(
        ids: [for (final test in tests) test.id],
        isReordering: isReordering,
        spacing: 10,
        onReordered: viewModel.onTestsReordered,
        itemBuilder: (context, slot) {
          final test = tests[slot.index];

          return _TestListItem(
            test: test,
            dragHandle: slot.dragHandle,
            onTap: () => viewModel.onTestTapped(test),
            onLongPress: () => viewModel.onTestLongPressed(test),
            onRemovePressed: () => viewModel.onTestRemovePressed(test),
          );
        },
      ),
    );
  }
}

/// Карточка теста в списке группы.
///
/// Смах влево показывает кнопку «убрать из группы»; сам смах тест не убирает.
/// В режиме перетаскивания ([dragHandle] задан) смах, тап и долгое нажатие
/// отключены.
class _TestListItem extends StatelessWidget {
  final TestEntity test;
  final Widget? dragHandle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRemovePressed;

  const _TestListItem({
    required this.test,
    required this.dragHandle,
    required this.onTap,
    required this.onLongPress,
    required this.onRemovePressed,
  });

  @override
  Widget build(BuildContext context) {
    final isReordering = dragHandle != null;

    return SwipeRevealAction(
      enabled: !isReordering,
      icon: Icons.delete_outline_rounded,
      actionLabel: context.l10n.groupDetailTestActionsRemove,
      borderRadius: BorderRadius.circular(AppDimens.radius16),
      onActionPressed: onRemovePressed,
      child: ShapePressable.builder(
        onTap: onTap,
        onLongPress: onLongPress,
        isEnabled: !isReordering,
        borderRadius: BorderRadius.circular(AppDimens.radius16),
        builder: (context, borderRadius) => TestStatsCard(
          test: test,
          onAddCardsPressed: onTap,
          borderRadius: borderRadius,
          dragHandle: dragHandle,
        ),
      ),
    );
  }
}

/// Подпись «ТЕСТЫ» над списком.
class _TestsHeader extends StatelessWidget {
  const _TestsHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      child: Text(
        context.l10n.groupDetailTestsHeader.toUpperCase(),
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
