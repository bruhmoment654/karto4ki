import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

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
import 'package:quizzerg/uikit/motion/app_motion.dart';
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

  /// Кегль свёрнутого обычного заголовка, если в теме нет `titleLarge`.
  static const _collapsedTitleFontSize = 22.0;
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

    final subtitleLineHeight = _lineHeight(context, countStyle);
    final titleExtent = switch (titleFont) {
      TestDetailTitleFont.current => titleLineHeight,
      TestDetailTitleFont.tall => tallTitleExtent,
    };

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
          subtitleLineHeight +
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
        titleExtent: titleExtent,
        isTallTitle: titleFont == TestDetailTitleFont.tall,
        // Свёрнутое название — то же самое, уменьшенное; в строке кнопок
        // оно не выше области нажатия кнопки.
        collapsedTitleScale: math.min(
          switch (titleFont) {
            // До кегля заголовка панели (`titleLarge`).
            TestDetailTitleFont.current =>
              (textTheme.titleLarge?.fontSize ?? _collapsedTitleFontSize) /
                  (titleStyle?.fontSize ?? _collapsedTitleFontSize),
            // До строки, в которой заглавные выходят вровень с иконками.
            TestDetailTitleFont.tall =>
              _collapsedTallTitleExtent / titleExtent,
          },
          math.min(1, _toolbarButtonSize / titleExtent),
        ),
        subtitleStyle: countStyle,
        subtitleExtent: subtitleLineHeight,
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

/// Содержимое шапки под кнопками: название теста и счётчик карточек.
///
/// Название одно на оба состояния шапки. При сворачивании оно же переезжает
/// из-под кнопок в строку кнопок и уменьшается до [collapsedTitleScale];
/// счётчик гаснет на месте. Свёрнутая шапка остаётся цветной панелью с
/// «назад», названием и запуском.
class _HeaderSpace extends StatelessWidget {
  static const titleBlockPadding = 4.0;
  static const titleGap = 4.0;
  static const bottomPadding = 20.0;

  /// Левый край названия в развёрнутой шапке и поле справа от него.
  static const _expandedTitleInset = 20.0;

  /// Поля области нажатия названия по горизонтали.
  static const _titlePressPadding = 12.0;

  /// Область нажатия иконки-кнопки в строке кнопок.
  static const _toolbarButtonSize = 48.0;

  /// Правый край области нажатия «назад».
  static const _backButtonRight = (kToolbarHeight + _toolbarButtonSize) / 2;

  /// Доля сворачивания, к которой название уже сдвинулось вправо.
  /// Сдвиг опережает подъём: название успевает уйти
  /// из-под кнопки «назад» раньше, чем поднимется на её высоту.
  static const _leadSpan = 0.6;

  /// Доля сворачивания, с которой название начинает уменьшаться.
  static const _shrinkDelay = 0.5;

  /// Доля сворачивания, с которой название начинает подниматься.
  static const _riseDelay = 0.15;

  /// Доля сворачивания, к которой счётчик карточек уже погас.
  static const _subtitleHiddenAt = 0.25;

  /// Доля сворачивания, до которой тап по шапке запускает тест.
  static const _startTapUntil = 0.4;

  /// Зазор между названием и нижним краем шапки, пока она сворачивается.
  static const _edgeGap = 4.0;

  final String title;
  final String subtitle;
  final TextStyle? titleStyle;

  /// Высота строки названия в развёрнутой шапке.
  final double titleExtent;

  /// Высокое название занимает и отступ над собой — вплотную к области
  /// нажатия «назад».
  final bool isTallTitle;

  /// Во сколько раз название меньше в свёрнутой шапке.
  final double collapsedTitleScale;
  final TextStyle? subtitleStyle;

  /// Высота строки счётчика карточек.
  final double subtitleExtent;
  final Color stateLayerColor;
  final VoidCallback? onStartPressed;
  final VoidCallback onTitlePressed;

  const _HeaderSpace({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
    required this.titleExtent,
    required this.isTallTitle,
    required this.collapsedTitleScale,
    required this.subtitleStyle,
    required this.subtitleExtent,
    required this.stateLayerColor,
    required this.onStartPressed,
    required this.onTitlePressed,
  });

  @override
  Widget build(BuildContext context) {
    final settings =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    final topInset = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    final minExtent = settings?.minExtent ?? topInset + kToolbarHeight;
    final maxExtent = settings?.maxExtent ?? minExtent;
    final currentExtent = settings?.currentExtent ?? maxExtent;
    final range = maxExtent - minExtent;
    // 0 — шапка раскрыта, 1 — свёрнута до строки кнопок.
    final collapse = range <= 0
        ? 0.0
        : (1 - (currentExtent - minExtent) / range).clamp(0.0, 1.0);
    final lead = AppMotion.emphasized.transform(
      (collapse / _leadSpan).clamp(0.0, 1.0),
    );
    final rise = ((collapse - _riseDelay) / (1 - _riseDelay)).clamp(0.0, 1.0);
    // Масштаб меняется во второй половине сворачивания и линейно по пальцу:
    // в начале прокрутки название только сдвигается, уменьшается — в конце.
    final shrink =
        ((collapse - _shrinkDelay) / (1 - _shrinkDelay)).clamp(0.0, 1.0);
    final scale = lerpDouble(1, collapsedTitleScale, shrink)!;
    final left = lerpDouble(_expandedTitleInset, kToolbarHeight, lead)!;

    // Название привязано левым нижним углом строки: от него и уменьшается,
    // поэтому текст не «плавает». В растянутой шапке оно остаётся у низа.
    final expandedBottom = math.max(currentExtent, maxExtent) -
        bottomPadding -
        titleBlockPadding -
        subtitleExtent -
        titleGap;
    final collapsedBottom = topInset +
        (kToolbarHeight + collapsedTitleScale * titleExtent) / 2;
    final scaledTitleExtent = scale * titleExtent;
    var bottom = lerpDouble(expandedBottom, collapsedBottom, rise)!;
    // Название не ложится на нижний край шапки…
    bottom = math.min(bottom, math.max(currentExtent - _edgeGap, collapsedBottom));
    // …и не заходит на область нажатия «назад», пока стоит под ней.
    final backButtonBottom = topInset + _backButtonRight;
    if (left < _backButtonRight) {
      bottom = math.max(bottom, backButtonBottom + scaledTitleExtent);
    }

    final titlePressTop = isTallTitle ? 0.0 : titleBlockPadding;
    final subtitleOpacity = (1 - collapse / _subtitleHiddenAt).clamp(0.0, 1.0);
    // В свёрнутой шапке названию остаётся место между «назад» и запуском.
    // Ширина ограничена сразу под него, чтобы многоточие не прыгало в конце.
    final titleMaxWidth = math.max<double>(
      0,
      math.min(
        width - _expandedTitleInset * 2,
        (width - kToolbarHeight * 2) / collapsedTitleScale,
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Тап по шапке запускает тест, пока она почти раскрыта: у свёрнутой
      // панели для этого есть кнопка.
      onTap: collapse < _startTapUntil ? onStartPressed : null,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (subtitleOpacity > 0)
              Positioned(
                left: _expandedTitleInset,
                right: _expandedTitleInset,
                top: bottom + titleGap,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: subtitleOpacity,
                    child: Text(
                      subtitle,
                      style: subtitleStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              top: 0,
              // Название рисуется один раз в крупном кегле; сворачивание
              // только двигает и уменьшает его, без новой вёрстки текста.
              child: Transform(
                transform: Matrix4.translationValues(
                  left - _titlePressPadding * scale,
                  bottom - scale * (titleExtent + titlePressTop),
                  0,
                )..scaleByDouble(scale, scale, 1, 1),
                // Название нажимается только в раскрытой шапке: в полёте и
                // в строке кнопок оно — подпись.
                child: IgnorePointer(
                  ignoring: collapse > 0,
                  child: ShapePressable(
                    onTap: onTitlePressed,
                    borderRadius: BorderRadius.circular(AppDimens.radius12),
                    stateLayerColor: stateLayerColor,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: _titlePressPadding,
                        right: _titlePressPadding,
                        top: titlePressTop,
                        bottom: titleBlockPadding,
                      ),
                      child: SizedBox(
                        height: titleExtent,
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          widthFactor: 1,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: titleMaxWidth,
                            ),
                            child: Text(
                              // Высокий вариант набирается заглавными:
                              // строчные буквы ниже, и заголовок выходит
                              // «высоким» не целиком.
                              isTallTitle ? title.toUpperCase() : title,
                              key: TestDetailView.titleKey,
                              style: titleStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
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
