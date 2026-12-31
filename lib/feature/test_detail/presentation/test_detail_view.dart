import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/feature/experiments/domain/entity/experiments.dart';
import 'package:quizzerg/feature/group_detail/presentation/widget/swipe_reveal_action.dart';
import 'package:quizzerg/feature/main/domain/entity/card_entity.dart';
import 'package:quizzerg/feature/test_detail/domain/bloc/test_detail_bloc.dart';
import 'package:quizzerg/feature/test_detail/presentation/test_detail_screen.dart';
import 'package:quizzerg/feature/tests_list/domain/entity/test_entity.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/buttons/app_fab.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/empty_state/app_empty_state.dart';
import 'package:quizzerg/uikit/motion/staggered_appear.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/progress/app_loading_indicator.dart';
import 'package:quizzerg/uikit/scaffold/app_scaffold.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';
import 'package:quizzerg/uikit/theme/app_theme.dart';

/// UI layer for test detail screen.
///
/// Responsible for visual representation of test detail:
/// test info, list of cards, add/edit/delete functionality.
class TestDetailView extends StatelessWidget {
  /// Ключ крупного названия теста в шапке — для тестов.
  static const titleKey = ValueKey('test_detail_title');

  final ITestDetailViewModel viewModel;

  const TestDetailView({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return StateStreamableBuilder<TestDetailState>(
      bloc: viewModel.testDetailState,
      builder: (context, state) => ValueListenableBuilder<Set<String>>(
        valueListenable: viewModel.deletedCardIds,
        // Удалённые карточки пропадают сразу, ещё до записи в базу: снек
        // «Отменить» может вернуть их на место.
        builder: (context, deletedIds, _) => _Body(
          viewModel: viewModel,
          state: switch (state) {
            TestDetailState$Loaded(:final cards) when deletedIds.isNotEmpty =>
              state.copyWith(
                cards: cards
                    .where((card) => !deletedIds.contains(card.id))
                    .toList(),
              ),
            _ => state,
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final ITestDetailViewModel viewModel;
  final TestDetailState state;

  const _Body({required this.viewModel, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      useSafeArea: false,
      body: switch (state) {
        TestDetailState$Loading() => _StatusBody(
            onBackPressed: viewModel.onBackPressed,
            child: const Center(child: AppLoadingIndicator(size: 48)),
          ),
        TestDetailState$Error() => _StatusBody(
            onBackPressed: viewModel.onBackPressed,
            child: AppEmptyState(
              title: context.l10n.testDetailErrorTitle,
              message: context.l10n.testDetailErrorDescription,
              primaryLabel: context.l10n.testDetailRetryButton,
              primaryIcon: Icons.refresh_rounded,
              onPrimaryPressed: viewModel.onRetryPressed,
            ),
          ),
        TestDetailState$Loaded(:final test, :final cards) =>
          _TestDetailLoadedBody(
            test: test,
            cards: cards,
            viewModel: viewModel,
            onBackPressed: viewModel.onBackPressed,
          ),
      },
      // В пустом тесте первую карточку предлагает кнопка пустого состояния —
      // FAB рядом с ней дублировал бы действие.
      floatingActionButton: switch (state) {
        TestDetailState$Loaded(:final cards) when cards.isNotEmpty =>
          AppFloatingActionButton(
            label: context.l10n.testDetailAddCardFab,
            onPressed: viewModel.onAddCardPressed,
            icon: Icons.add_rounded,
          ),
        _ => null,
      },
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

/// Загрузка и ошибка: шапки теста ещё нет, но «назад» стоит на том же
/// месте, что и в ней.
class _StatusBody extends StatelessWidget {
  final VoidCallback onBackPressed;
  final Widget child;

  const _StatusBody({required this.onBackPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Height(
            kToolbarHeight,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: IconButton(
                  onPressed: onBackPressed,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _TestDetailLoadedBody extends StatelessWidget {
  final TestEntity test;
  final List<CardEntity> cards;
  final ITestDetailViewModel viewModel;
  final VoidCallback onBackPressed;

  const _TestDetailLoadedBody({
    required this.test,
    required this.cards,
    required this.viewModel,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: SwipeRevealScope(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // Шрифт названия — эксперимент: смена варианта на экране
            // разработчика перестраивает шапку сразу.
            ValueListenableBuilder<TestDetailTitleFont>(
              valueListenable: viewModel.titleFont,
              builder: (context, titleFont, _) => _TestDetailHeader(
                test: test,
                cardsCount: cards.length,
                canStart: cards.isNotEmpty,
                titleFont: titleFont,
                viewModel: viewModel,
                onBackPressed: onBackPressed,
              ),
            ),
            SliverToBoxAdapter(
              child: _ActionsRow(
                hasCards: cards.isNotEmpty,
                onImportCsvPressed: viewModel.onImportCsvPressed,
                onSettingsPressed: viewModel.onTestSettingsPressed,
              ),
            ),
            if (cards.isEmpty)
              // Не SliverFillRemaining: тот меряет заглушку intrinsic-высотой,
              // M3E-кнопки её занижают, и на низком экране низ обрезается.
              // Здесь заглушка занимает остаток вьюпорта, но может быть выше.
              SliverLayoutBuilder(
                builder: (context, constraints) => SliverToBoxAdapter(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        0,
                        constraints.viewportMainAxisExtent -
                            constraints.precedingScrollExtent,
                      ),
                    ),
                    child: _EmptyCardsPlaceholder(
                      onAddCardPressed: viewModel.onAddCardPressed,
                      onImportCsvPressed: viewModel.onImportCsvPressed,
                    ),
                  ),
                ),
              )
            else ...[
              SliverList.builder(
                itemCount: cards.length,
                itemBuilder: (context, index) {
                  final card = cards[index];
                  return StaggeredAppear(
                    // Ключ на самом элементе списка: после удаления карточки
                    // открытый смах не переезжает на следующую.
                    key: ValueKey(card.id),
                    position: index,
                    child: _CardListItem(
                      card: card,
                      onTap: () => viewModel.onCardTapped(card),
                      onDelete: () => viewModel.onCardDeletePressed(card),
                    ),
                  );
                },
              ),
              // Место под FAB. В пустом тесте его нет: заглушка уже добрана
              // до высоты вьюпорта, лишний отступ дал бы прокрутку.
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 80,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TestDetailHeader extends StatelessWidget {
  final TestEntity test;
  final int cardsCount;
  final bool canStart;
  final TestDetailTitleFont titleFont;
  final ITestDetailViewModel viewModel;
  final VoidCallback onBackPressed;

  /// Область нажатия иконки-кнопки в строке кнопок.
  static const _toolbarButtonSize = 48.0;

  /// Пропорции высокого шрифта — как у чисел в плитках профиля.
  static const _tallTitleHeight = 0.9;

  /// Высота строки высокого заголовка в свёрнутой шапке.
  static const _collapsedTallTitleExtent = 32.0;
  static const _tallTitleWidth = 25.0;
  static const _tallTitleOpticalSize = 144.0;

  const _TestDetailHeader({
    required this.test,
    required this.cardsCount,
    required this.canStart,
    required this.titleFont,
    required this.viewModel,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Шапка цветная во всех палитрах: в монохроме primaryContainer серый.
    final colors = AppColors.of(context);
    final onContainer = colors.onHeroContainer;
    final titleStyle = textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      color: onContainer,
    );
    final countStyle = textTheme.bodyMedium?.copyWith(
      color: onContainer.withValues(alpha: 0.78),
    );
    // Высоту шапки в обоих вариантах задаёт обычный заголовок.
    final titleLineHeight = _lineHeight(context, titleStyle);
    // Высокому заголовку отдано всё место до области нажатия «назад»:
    // строка обычного заголовка, отступ над ней и поле строки кнопок под
    // кнопкой. Подзаголовок при этом остаётся на месте.
    final tallTitleExtent = titleLineHeight +
        _HeaderSpace.titleBlockPadding +
        (kToolbarHeight - _toolbarButtonSize) / 2;

    return SliverAppBar(
      backgroundColor: colors.heroContainer,
      // Шапка цветная и в тёмной теме яркая: иконки статус-бара подбираются
      // под её тон, а не под тему, иначе сливаются с фоном.
      systemOverlayStyle: AppTheme.systemOverlayStyle(
        ThemeData.estimateBrightnessForColor(colors.heroContainer),
      ),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppDimens.radius28),
        ),
      ),
      // Верхний системный отступ SliverAppBar добавляет сам. Высота текста
      // меряется с системным масштабом шрифта, иначе крупный шрифт не влезет.
      expandedHeight: kToolbarHeight +
          _HeaderSpace.titleBlockPadding * 2 +
          titleLineHeight +
          _HeaderSpace.titleGap +
          _lineHeight(context, countStyle) +
          _HeaderSpace.bottomPadding,
      pinned: true,
      stretch: true,
      automaticallyImplyLeading: false,
      leading: IconButton(
        onPressed: onBackPressed,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        color: onContainer,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      actions: [
        IconButton(
          onPressed: canStart ? viewModel.onStartTestPressed : null,
          tooltip: context.l10n.testDetailStartButton,
          color: onContainer,
          // Роли «выключено» для цвета шапки нет — стандартные 38 %.
          disabledColor: onContainer.withValues(alpha: 0.38),
          icon: const Icon(Icons.play_arrow_rounded),
        ),
        const Width(4),
      ],
      flexibleSpace: _HeaderSpace(
        title: test.title,
        subtitle: context.l10n.testDetailCardsCount(cardsCount),
        titleStyle: switch (titleFont) {
          TestDetailTitleFont.current => titleStyle,
          TestDetailTitleFont.tall => _tallTitleStyle(
              context,
              extent: tallTitleExtent,
            ).copyWith(color: onContainer),
        },
        tallTitleExtent: switch (titleFont) {
          TestDetailTitleFont.current => null,
          TestDetailTitleFont.tall => tallTitleExtent,
        },
        subtitleStyle: countStyle,
        collapsedTitleStyle: switch (titleFont) {
          TestDetailTitleFont.current => textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: onContainer,
            ),
          // Тот же высокий шрифт в тех же пропорциях, уменьшенный под строку
          // кнопок: заглавные выходят вровень с иконками.
          TestDetailTitleFont.tall => _tallTitleStyle(
              context,
              extent: _collapsedTallTitleExtent,
            ).copyWith(color: onContainer),
        },
        stateLayerColor: onContainer,
        onStartPressed: canStart ? viewModel.onStartTestPressed : null,
        onTitlePressed: viewModel.onEditTestPressed,
      ),
    );
  }

  /// Высокий шрифт самого крупного размера, строка которого с системным
  /// масштабом шрифта занимает ровно [extent].
  static TextStyle _tallTitleStyle(
    BuildContext context, {
    required double extent,
  }) {
    TextStyle styleOf(double size) => appDisplayType(
          size: size,
          wdth: _tallTitleWidth,
          opsz: _tallTitleOpticalSize,
          weight: FontWeight.w600,
          height: _tallTitleHeight,
        );

    // Строка растёт пропорционально размеру шрифта: меряем строку пробного
    // размера и берём размер, при котором она равна extent.
    const probeSize = 100.0;
    final probeLineHeight = _lineHeight(context, styleOf(probeSize));

    return styleOf(probeSize * extent / probeLineHeight);
  }

  /// Высота одной строки [style] с учётом системного масштаба шрифта.
  static double _lineHeight(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final height = painter.height;
    painter.dispose();

    return height;
  }
}

/// Содержимое шапки под кнопками: крупное название со счётчиком в
/// развёрнутой шапке и название в строке кнопок — в свёрнутой.
///
/// Свёрнутая шапка остаётся цветной панелью с «назад», названием и запуском,
/// а не пустой полосой под статус-баром.
class _HeaderSpace extends StatelessWidget {
  static const titleBlockPadding = 4.0;
  static const titleGap = 4.0;
  static const bottomPadding = 20.0;

  /// Доля раскрытия, ниже которой крупное название уже не видно.
  static const _expandedTitleHiddenAt = 0.6;

  /// Доля раскрытия, ниже которой проявляется название в строке кнопок.
  static const _collapsedTitleShownAt = 0.3;

  /// Сдвиг названия в строке кнопок, пока оно проявляется.
  static const _collapsedTitleShift = 8.0;

  final String title;
  final String subtitle;
  final TextStyle? titleStyle;

  /// Высота, отведённая высокому заголовку; `null` — заголовок обычный и
  /// занимает свою строку.
  final double? tallTitleExtent;
  final TextStyle? subtitleStyle;
  final TextStyle? collapsedTitleStyle;
  final Color stateLayerColor;
  final VoidCallback? onStartPressed;
  final VoidCallback onTitlePressed;

  const _HeaderSpace({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
    required this.tallTitleExtent,
    required this.subtitleStyle,
    required this.collapsedTitleStyle,
    required this.stateLayerColor,
    required this.onStartPressed,
    required this.onTitlePressed,
  });

  @override
  Widget build(BuildContext context) {
    final settings =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    final range = settings == null ? 0 : settings.maxExtent - settings.minExtent;
    // 1 — шапка раскрыта, 0 — свёрнута до строки кнопок.
    final expansion = settings == null || range <= 0
        ? 1.0
        : ((settings.currentExtent - settings.minExtent) / range).clamp(0.0, 1.0);
    final expandedTitleOpacity = ((expansion - _expandedTitleHiddenAt) /
            (1 - _expandedTitleHiddenAt))
        .clamp(0.0, 1.0);
    final collapsedTitleProgress =
        (1 - expansion / _collapsedTitleShownAt).clamp(0.0, 1.0);
    final tallTitleExtent = this.tallTitleExtent;
    final titleText = Text(
      // Высокий вариант набирается заглавными: строчные буквы ниже, и
      // заголовок выходит «высоким» не целиком.
      tallTitleExtent == null ? title : title.toUpperCase(),
      key: TestDetailView.titleKey,
      style: titleStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Тап по шапке запускает тест, пока видно крупное название: у
      // свёрнутой панели для этого есть кнопка.
      onTap: expandedTitleOpacity > 0 ? onStartPressed : null,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Крупное название привязано к нижнему краю шапки: уезжает
            // вверх вместе с ним и по дороге гаснет.
            Positioned(
              left: 8,
              right: 8,
              bottom: bottomPadding,
              child: IgnorePointer(
                ignoring: expandedTitleOpacity < 1,
                child: Opacity(
                  opacity: expandedTitleOpacity,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ShapePressable(
                      onTap: onTitlePressed,
                      borderRadius: BorderRadius.circular(AppDimens.radius12),
                      stateLayerColor: stateLayerColor,
                      child: Padding(
                        // Высокий заголовок занимает и отступ над собой:
                        // иначе блок заехал бы на кнопку «назад».
                        padding: EdgeInsets.only(
                          left: 12,
                          right: 12,
                          top: tallTitleExtent == null ? titleBlockPadding : 0,
                          bottom: titleBlockPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (tallTitleExtent == null)
                              titleText
                            else
                              Height(
                                tallTitleExtent,
                                // widthFactor: без него Align растягивается
                                // на всю ширину шапки, и вместе с ним —
                                // область нажатия названия.
                                child: Align(
                                  alignment: Alignment.bottomLeft,
                                  widthFactor: 1,
                                  child: titleText,
                                ),
                              ),
                            const Height(titleGap),
                            Text(
                              subtitle,
                              style: subtitleStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (collapsedTitleProgress > 0)
              Positioned(
                top: MediaQuery.paddingOf(context).top,
                left: kToolbarHeight,
                right: kToolbarHeight,
                height: kToolbarHeight,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: collapsedTitleProgress,
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          _collapsedTitleShift * (1 - collapsedTitleProgress),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            tallTitleExtent == null
                                ? title
                                : title.toUpperCase(),
                            style: collapsedTitleStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionsRow extends StatelessWidget {
  final bool hasCards;
  final VoidCallback onImportCsvPressed;
  final VoidCallback onSettingsPressed;

  const _ActionsRow({
    required this.hasCards,
    required this.onImportCsvPressed,
    required this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.testDetailCardsSectionTitle,
              style: Theme.of(context).textTheme.titleMedium,
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
          // В пустом тесте импорт предлагает пустое состояние. Зазоры вокруг
          // текстовой кнопки дают её собственные поля: на ширине 360 строка
          // помещается без обрезки заголовка.
          if (hasCards)
            Karto4kiButton(
              label: context.l10n.testDetailImportShortButton,
              icon: Icons.upload_file_rounded,
              variant: Karto4kiButtonVariant.ghost,
              onPressed: onImportCsvPressed,
            )
          else
            const Width(8),
          Karto4kiButton(
            label: context.l10n.testDetailSettingsButton,
            icon: Icons.tune_rounded,
            variant: Karto4kiButtonVariant.secondary,
            onPressed: onSettingsPressed,
          ),
        ],
      ),
    );
  }
}

class _EmptyCardsPlaceholder extends StatelessWidget {
  final VoidCallback onAddCardPressed;
  final VoidCallback onImportCsvPressed;

  const _EmptyCardsPlaceholder({
    required this.onAddCardPressed,
    required this.onImportCsvPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: context.l10n.testDetailEmptyCardsTitle,
      message: context.l10n.testDetailEmptyCardsMessage,
      primaryLabel: context.l10n.testDetailEmptyAddCardButton,
      onPrimaryPressed: onAddCardPressed,
      secondaryLabel: context.l10n.csvImportButton,
      secondaryIcon: Icons.upload_file_rounded,
      onSecondaryPressed: onImportCsvPressed,
    );
  }
}

class _CardListItem extends StatelessWidget {
  final CardEntity card;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CardListItem({
    required this.card,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      // Тот же смах, что у теста в деталке группы: кнопка удаления
      // открывается жестом, удаляет только нажатие на неё.
      child: SwipeRevealAction(
        icon: Icons.delete_outline_rounded,
        actionLabel: context.l10n.testDetailDeleteCardAction,
        borderRadius: BorderRadius.circular(AppDimens.radius16),
        onActionPressed: onDelete,
        child: ShapePressable.builder(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radius16),
          builder: (context, borderRadius) => ContentCard(
            borderRadius: borderRadius,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.front,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const Height(2),
                      Text(
                        card.formattedBack,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
