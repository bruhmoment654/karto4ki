import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:quizzerg/core/bloc/state_streamable_builder.dart';
import 'package:quizzerg/core/feature/core/failure.dart';
import 'package:quizzerg/core/utils/answer_parser.dart';
import 'package:quizzerg/feature/question_stats/domain/bloc/question_stats_bloc.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_entity.dart';
import 'package:quizzerg/feature/question_stats/domain/entity/question_stats_sort.dart';
import 'package:quizzerg/feature/question_stats/presentation/question_stats_screen.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/appbar/app_page_header.dart';
import 'package:quizzerg/uikit/buttons/app_material_buttons.dart';
import 'package:quizzerg/uikit/buttons/karto4ki_button.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/empty_state/app_empty_state.dart';
import 'package:quizzerg/uikit/fields/karto4ki_text_field.dart';
import 'package:quizzerg/uikit/motion/app_animated_size.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/motion/staggered_appear.dart';
import 'package:quizzerg/uikit/pressable/shape_morph.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/progress/accuracy_color.dart';
import 'package:quizzerg/uikit/progress/fill_number.dart';
import 'package:quizzerg/uikit/scaffold/app_scaffold.dart';
import 'package:quizzerg/uikit/shape/shape_plate.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';

class QuestionStatsView extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;

  const QuestionStatsView({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: _Body(viewModel: viewModel),
      floatingActionButton: _ScrollToTopFab(viewModel: viewModel),
    );
  }
}

class _Body extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;

  const _Body({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return StateStreamableBuilder<QuestionStatsState>(
      bloc: viewModel.statsState,
      builder: (context, state) => switch (state) {
        QuestionStatsState$Loading() =>
          const Center(child: CircularProgressIndicator()),
        QuestionStatsState$Error(:final failure) => _ErrorContent(
            failure: failure,
            onRetry: viewModel.onRetryTap,
          ),
        QuestionStatsState$Loaded(hasAnyStats: false) => _EmptyContent(
            onGoHomePressed: viewModel.onGoHomePressed,
          ),
        QuestionStatsState$Loaded() => _LoadedContent(
            viewModel: viewModel,
            state: state,
          ),
      },
    );
  }
}

class _LoadedContent extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;
  final QuestionStatsState$Loaded state;

  const _LoadedContent({required this.viewModel, required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;
    final query = state.searchQuery.trim();

    return Column(
      children: [
        AppPageHeader(title: context.l10n.questionStatsTitle),
        _SearchBar(viewModel: viewModel, searchQuery: state.searchQuery),
        _InfoPanel(
          viewModel: viewModel,
          state: state,
          foundCount: stats.length,
        ),
        Expanded(
          child: stats.isEmpty
              ? _SearchEmptyContent(
                  query: query,
                  onResetPressed: viewModel.onSearchCleared,
                )
              : AnimationLimiter(
                  child: CustomScrollView(
                    controller: viewModel.scrollController,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList.separated(
                          itemCount: stats.length,
                          separatorBuilder: (_, __) =>
                              const Height(10),
                          itemBuilder: (_, index) => StaggeredAppear(
                            position: index,
                            // Своя область перерисовки: заливка числа и
                            // раскрытие не трогают соседние строки.
                            child: RepaintBoundary(
                              child: _StatsCard(
                                key: ValueKey(stats[index].questionKey),
                                viewModel: viewModel,
                                stat: stats[index],
                                query: query,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SliverPadding(
                        padding: EdgeInsets.only(bottom: 24),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;
  final String searchQuery;

  const _SearchBar({required this.viewModel, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Karto4kiTextField(
        controller: viewModel.searchController,
        hintText: context.l10n.questionStatsSearchHint,
        textInputAction: TextInputAction.search,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: viewModel.onSearchCleared,
              )
            : null,
        onChanged: viewModel.onSearchChanged,
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;
  final QuestionStatsState$Loaded state;
  final int foundCount;

  const _InfoPanel({
    required this.viewModel,
    required this.state,
    required this.foundCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (state.searchQuery.trim().isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            l10n.questionStatsSearchFound(foundCount),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final sortLabel = switch (state.sort) {
      QuestionStatsSort.byDate => l10n.questionStatsSortByDate,
      QuestionStatsSort.byStreak => l10n.questionStatsSortByStreak,
      QuestionStatsSort.byAccuracy => l10n.questionStatsSortByAccuracy,
    };
    final isAsc = state.order == SortOrder.ascending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          ShapeMorph(
            shape: const StadiumBorder(),
            detectsPointer: true,
            builder: (context, shape, _) => ActionChip(
              avatar:
                  Icon(Icons.sort, size: 18, color: cs.onSecondaryContainer),
              label: Text(sortLabel),
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: cs.secondaryContainer,
              side: BorderSide.none,
              shape: shape,
              onPressed: viewModel.onSortTap,
            ),
          ),
          const SizedBox(width: 8),
          AppContainerIconButton(
            icon: Icon(
              isAsc ? Icons.arrow_upward : Icons.arrow_downward,
              size: 20,
            ),
            onPressed: viewModel.onSortOrderTap,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: cs.surfaceContainerHigh,
              foregroundColor: cs.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            l10n.questionStatsTotalCount(foundCount),
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Данные есть, но поиск ничего не нашёл: поле поиска остаётся на экране,
/// действие сбрасывает запрос.
class _SearchEmptyContent extends StatelessWidget {
  static const _messageMaxWidth = 240.0;

  final String query;
  final VoidCallback onResetPressed;

  const _SearchEmptyContent({
    required this.query,
    required this.onResetPressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    // Прижат к верху: под клавиатурой центр уезжает.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      child: Column(
        children: [
          ShapePlate(
            kind: ShapePlateKind.circle,
            size: 72,
            color: cs.surfaceContainerHigh,
            child: Icon(
              Icons.search_off_rounded,
              size: 32,
              color: cs.onSurfaceVariant,
            ),
          ),
          const Height(16),
          Text(
            l10n.questionStatsSearchEmpty,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const Height(4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _messageMaxWidth),
            child: Text(
              l10n.questionStatsSearchEmptyMessage(query),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          const Height(16),
          Karto4kiButton(
            label: l10n.questionStatsSearchReset,
            variant: Karto4kiButtonVariant.ghost,
            onPressed: onResetPressed,
          ),
        ],
      ),
    );
  }
}

class _ScrollToTopFab extends StatelessWidget {
  final IQuestionStatsViewModel viewModel;

  const _ScrollToTopFab({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: viewModel.showScrollToTop,
      builder: (context, isVisible, child) => AnimatedScale(
        scale: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedOpacity(
          opacity: isVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: child,
        ),
      ),
      // Нажатие M3 Expressive: форма темы (r28) сжимается вдвое.
      child: ShapeMorph(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius28),
        ),
        detectsPointer: true,
        builder: (context, shape, _) => FloatingActionButton.small(
          onPressed: viewModel.onScrollToTopTap,
          shape: shape,
          child: const Icon(Icons.keyboard_arrow_up),
        ),
      ),
    );
  }
}

class _ErrorContent extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const _ErrorContent({required this.failure, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.testsListErrorMessage(
                failure.message ?? context.l10n.testsListUnknownError,
              ),
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AppFilledButton(
              onPressed: onRetry,
              child: Text(context.l10n.testsListRetryButton),
            ),
          ],
        ),
      ),
    );
  }
}

/// Статистики ещё нет: создавать здесь нечего, действие ведёт к группам.
class _EmptyContent extends StatelessWidget {
  final VoidCallback onGoHomePressed;

  const _EmptyContent({required this.onGoHomePressed});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      children: [
        AppPageHeader(title: l10n.questionStatsTitle),
        Expanded(
          child: AppEmptyState(
            title: l10n.questionStatsEmptyTitle,
            message: l10n.questionStatsEmptyMessage,
            primaryLabel: l10n.questionStatsEmptyAction,
            primaryIcon: Icons.play_arrow_rounded,
            onPrimaryPressed: onGoHomePressed,
          ),
        ),
      ],
    );
  }
}

/// Карточка статистики по вопросу: вопрос и ответы, счётчики и в конце
/// строки — точность высоким числом с заливкой.
///
/// Если вопрос или ответы не помещаются в одну строку, карточка
/// нажимается и раскрывает текст целиком; повторное нажатие сворачивает.
/// У таких карточек внизу по центру стоит шеврон; у остальных его нет, и
/// они не нажимаются.
class _StatsCard extends StatelessWidget {
  /// Число вровень с двумя строками текста: карточка из-за него не растёт.
  static const _numberFontSize = 56.0;

  /// Знак «%» крупнее доли по умолчанию: при малом числе он нечитаем.
  static const _suffixFontSize = 12.0;
  static const _numberGap = 12.0;

  final IQuestionStatsViewModel viewModel;
  final QuestionStatsEntity stat;
  final String query;

  const _StatsCard({
    required this.viewModel,
    required this.stat,
    required this.query,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colors = AppColors.of(context);
    final total = stat.totalCorrect + stat.totalIncorrect;
    final accuracy = total > 0 ? (stat.totalCorrect / total * 100).round() : 0;
    final answers = AnswerParser.parse(stat.backText).join(' | ');
    final frontStyle = theme.textTheme.titleMedium;
    final answersStyle = theme.textTheme.bodySmall?.copyWith(
      color: cs.onSurfaceVariant,
    );
    final number = FillNumber(
      value: accuracy,
      fraction: accuracy / 100,
      color: accuracyColorOf(colors, accuracy),
      trackColor: cs.outlineVariant,
      fontSize: _numberFontSize,
      suffix: '%',
      suffixFontSize: _suffixFontSize,
      // В списке десятки строк: волна стоит, подъём играет один раз.
      isWavy: false,
      isAnimated: viewModel.takeFillAnimation(stat.questionKey),
      semanticsLabel: context.l10n.profileAccuracySemantics(accuracy),
    );

    return ValueListenableBuilder<Set<String>>(
      valueListenable: viewModel.expandedQuestionKeys,
      builder: (context, expandedKeys, _) {
        final isExpanded = expandedKeys.contains(stat.questionKey);
        final radius = BorderRadius.circular(AppDimens.radius16);

        return LayoutBuilder(
          builder: (context, constraints) {
            // Нажимается, только когда текст действительно обрезан; уже
            // раскрытую карточку можно свернуть всегда.
            final canToggle =
                isExpanded ||
                _isClipped(
                  context,
                  texts: [(stat.frontText, frontStyle), (answers, answersStyle)],
                  cardWidth: constraints.maxWidth,
                  numberWidth: _numberWidth(context, accuracy),
                );
            final maxLines = isExpanded ? null : 1;

            return Semantics(
              // Раскрытие — действие всей карточки, шеврон не кнопка.
              expanded: canToggle ? isExpanded : null,
              child: ShapePressable.builder(
                onTap: canToggle
                    ? () => viewModel.onQuestionExpandToggled(stat.questionKey)
                    : null,
                borderRadius: radius,
                builder: (context, borderRadius) => ContentCard(
                  borderRadius: borderRadius,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        // Число остаётся сверху и при раскрытии текста.
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppAnimatedSize(
                              alignment: Alignment.topLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _HighlightedText(
                                    text: stat.frontText,
                                    query: query,
                                    style: frontStyle,
                                    maxLines: maxLines,
                                  ),
                                  const Height(2),
                                  _HighlightedText(
                                    text: answers,
                                    query: query,
                                    style: answersStyle,
                                    maxLines: maxLines,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Width(_numberGap),
                          number,
                        ],
                      ),
                      const Height(8),
                      // Шеврон стоит в строке счётчиков: карточки с ним и без
                      // него одной высоты.
                      Row(
                            children: [
                              _MiniStat(
                                icon: Icons.check_circle,
                                value: stat.totalCorrect,
                                color: colors.success,
                              ),
                              const Width(8),
                              _MiniStat(
                                icon: Icons.cancel,
                                value: stat.totalIncorrect,
                                color: cs.error,
                              ),
                              const Width(8),
                              _MiniStat(
                                icon: Icons.local_fire_department,
                                value: stat.streak,
                                color: cs.primary,
                              ),
                              // Шеврон — ровно под числом процента: в
                              // колонке той же ширины у правого края.
                              if (canToggle) ...[
                                const Spacer(),
                                SizedBox(
                                  width: _numberWidth(context, accuracy),
                                  child: Center(
                                    child: _ExpandIndicator(
                                      isExpanded: isExpanded,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Обрезан ли хоть один из [texts] в одну строку при ширине карточки
  /// [cardWidth] и текущем масштабе шрифта.
  bool _isClipped(
    BuildContext context, {
    required List<(String, TextStyle?)> texts,
    required double cardWidth,
    required double numberWidth,
  }) {
    final textWidth =
        cardWidth - _cardPadding * 2 - _numberGap - numberWidth;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);

    for (final (text, style) in texts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout(maxWidth: textWidth > 0 ? textWidth : 0);
      final isClipped = painter.didExceedMaxLines;
      painter.dispose();
      if (isClipped) return true;
    }

    return false;
  }

  /// Ширина числа с «%»: та же, что займёт [FillNumber].
  double _numberWidth(BuildContext context, int accuracy) => FillNumber.widthOf(
    context,
    value: accuracy,
    fontSize: _numberFontSize,
    suffix: '%',
    suffixFontSize: _suffixFontSize,
  );

  /// Отступ `ContentCard` типа `small`.
  static const _cardPadding = 16.0;
}

/// Шеврон раскрытия: переворачивается, когда карточка раскрыта.
class _ExpandIndicator extends StatelessWidget {
  final bool isExpanded;

  const _ExpandIndicator({required this.isExpanded});

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: isExpanded ? 0.5 : 0,
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
      curve: AppMotion.emphasized,
      child: Icon(
        Icons.keyboard_arrow_down_rounded,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Иконка + числовое значение для строки статов карточки.
class _MiniStat extends StatelessWidget {
  final IconData icon;
  final int value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Счётчик лежит на своей плашке на шаг светлее карточки: без неё строка
    // выглядела плоской.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppDimens.radius8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const Width(4),
            Text(
              '$value',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Текст с подсветкой совпавшего с поисковым запросом фрагмента.
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;

  const _HighlightedText({
    required this.text,
    required this.query,
    this.style,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        // Без ограничения строк многоточие обрезало бы текст до одной.
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    }

    final cs = Theme.of(context).colorScheme;
    final highlightStyle = (style ?? const TextStyle()).copyWith(
      backgroundColor: cs.primaryContainer,
      color: cs.onPrimaryContainer,
    );

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(normalizedQuery, start);
      if (index < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      final end = index + normalizedQuery.length;
      spans.add(
          TextSpan(text: text.substring(index, end), style: highlightStyle));
      start = end;
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
