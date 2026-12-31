import 'dart:math' as math;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/content_card/content_card.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

class QuestionCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final VoidCallback? onFlip;

  const QuestionCard({
    required this.front,
    required this.back,
    this.onFlip,
    super.key,
  });

  factory QuestionCard.fromText({
    required String frontText,
    required String backText,
    VoidCallback? onFlip,
    Key? key,
  }) {
    return QuestionCard(
      front: CardBodyText(frontText),
      back: CardBodyText(backText),
      onFlip: onFlip,
      key: key,
    );
  }

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  final ValueNotifier<bool> _isFlipped = ValueNotifier(false);

  void _flip() {
    _isFlipped.value = !_isFlipped.value;
    widget.onFlip?.call();
  }

  @override
  void dispose() {
    _isFlipped.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: ValueListenableBuilder<bool>(
        valueListenable: _isFlipped,
        builder: (context, isFlipped, child) {
          return QuestionCardContent(
            front: widget.front,
            back: widget.back,
            showAnswer: isFlipped,
            cardOffset: Offset.zero,
          );
        },
      ),
    );
  }
}

class _QuestionCardText extends StatelessWidget {
  final String text;

  const _QuestionCardText({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Text(
      text,
      style: textTheme.headlineMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Текст тела карточки (вопрос/ответ): сам подбирает размер шрифта под
/// доступное место с переносом по ширине. Короткий текст растёт до
/// [maxFontSize], а длинный переносится на несколько строк и ужимается
/// только при нехватке места.
class CardBodyText extends StatelessWidget {
  final String text;

  /// Максимальный (и стартовый) размер шрифта в px — задаётся настройкой.
  final double maxFontSize;

  const CardBodyText(this.text, {this.maxFontSize = 96, super.key});

  /// Минимальный размер шрифта при нехватке места.
  static const double _minFontSize = 14;

  /// Максимум строк при переносе.
  static const int _maxLines = 2;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AutoSizeText(
      text,
      style: TextStyle(
        fontSize: maxFontSize,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
      minFontSize: _minFontSize,
      maxLines: _maxLines,
      // Не рвать слова по частям: длинное слово целиком, иначе уменьшаем шрифт.
      wrapWords: false,
    );
  }
}

class QuestionCardContent extends StatelessWidget {
  final Widget front;
  final Widget back;
  final bool showAnswer;
  final Offset cardOffset;
  final bool enableFlipAnimation;
  final Duration flipDuration;
  final String? leftBadgeText;
  final String? rightBadgeText;
  final bool isMixedIn;

  /// Подсказка внизу лицевой стороны (например, «Нажмите, чтобы
  /// перевернуть»). На обороте не показывается.
  final String? frontHint;

  const QuestionCardContent({
    required this.front,
    required this.back,
    required this.showAnswer,
    required this.cardOffset,
    this.enableFlipAnimation = true,
    this.flipDuration = AppMotion.fast,
    this.isMixedIn = false,
    super.key,
    this.leftBadgeText,
    this.rightBadgeText,
    this.frontHint,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final badgeText = switch (cardOffset.dx) {
      < 0 => leftBadgeText ?? '',
      > 0 => rightBadgeText ?? '',
      _ => '',
    };
    final showBadge = badgeText.isNotEmpty;
    final dxAbs = cardOffset.dx.abs();
    final showThreshold = screenWidth * 0.08;
    final maxDistance = screenWidth * 0.3;
    final badgeOpacity = dxAbs <= showThreshold
        ? 0.0
        : ((dxAbs - showThreshold) / (maxDistance - showThreshold))
            .clamp(0.0, 1.0);

    // reduced-motion: карточка сразу показывает нужную сторону.
    if (!enableFlipAnimation || AppMotion.reduced(context)) {
      final angle = showAnswer ? math.pi : 0.0;
      final isBackVisible = angle > math.pi / 2;
      final transform = Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateY(angle);
      final face = isBackVisible
          ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(math.pi),
              child: _QuestionCardFace(
                badgeText: badgeText,
                showBadge: showBadge,
                badgeOpacity: badgeOpacity,
                body: back,
              ),
            )
          : _QuestionCardFace(
              badgeText: badgeText,
              showBadge: showBadge,
              badgeOpacity: badgeOpacity,
              body: front,
              hint: frontHint,
            );

      return Transform(
        alignment: Alignment.center,
        transform: transform,
        child: ContentCard(
          type: ContentCardType.large,
          borderRadius: BorderRadius.circular(AppDimens.radius48),
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: SizedBox.expand(
            child: face,
          ),
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: showAnswer ? math.pi : 0,
      ),
      duration: flipDuration,
      curve: AppMotion.emphasized,
      builder: (context, angle, child) {
        final isBackVisible = angle > math.pi / 2;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angle);
        final face = isBackVisible
            ? Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(math.pi),
                child: _QuestionCardFace(
                  badgeText: badgeText,
                  showBadge: showBadge,
                  badgeOpacity: badgeOpacity,
                  body: back,
                ),
              )
            : _QuestionCardFace(
                badgeText: badgeText,
                showBadge: showBadge,
                badgeOpacity: badgeOpacity,
                body: front,
                hint: frontHint,
              );

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: ContentCard(
            type: ContentCardType.large,
            borderRadius: BorderRadius.circular(AppDimens.radius48),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: SizedBox.expand(
              child: face,
            ),
          ),
        );
      },
    );
  }
}

class _QuestionCardFace extends StatelessWidget {
  /// Поле под подсказку: тело ужимается симметрично, чтобы крупный текст
  /// не наезжал на неё и оставался по центру.
  static const double _hintReserve = 28;

  /// Фиксированный горизонтальный отступ текста от краёв карточки.
  /// Подсказка его не учитывает — ей нужна вся ширина.
  static const double _contentHorizontalPadding = 24;

  final String badgeText;
  final bool showBadge;
  final double badgeOpacity;
  final Widget body;
  final String? hint;

  const _QuestionCardFace({
    required this.badgeText,
    required this.showBadge,
    required this.badgeOpacity,
    required this.body,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;

    // Тело занимает всю площадь карточки и центрируется; размер шрифта
    // подбирает сам `CardBodyText` (AutoSizeText) под доступное место.
    // Бейдж лежит поверх сверху, чтобы не сдвигать текст вниз.
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _contentHorizontalPadding,
            vertical: hint == null ? 0 : _hintReserve,
          ),
          child: Center(child: body),
        ),
        Positioned(
          top: 0,
          left: _contentHorizontalPadding,
          right: _contentHorizontalPadding,
          child: AnimatedOpacity(
            opacity: showBadge ? badgeOpacity : 0,
            duration:
                AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
            child: Center(child: _QuestionCardText(text: badgeText)),
          ),
        ),
        if (hint != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _QuestionCardHint(text: hint),
          ),
      ],
    );
  }
}

/// Подсказка внизу лицевой стороны: иконка касания и подпись.
class _QuestionCardHint extends StatelessWidget {
  final String text;

  const _QuestionCardHint({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.touch_app_outlined, size: 18, color: color),
        const Width(6),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
