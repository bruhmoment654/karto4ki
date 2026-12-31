import 'package:flutter/material.dart';

import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/content_card/content_card_type.dart';
import 'package:quizzerg/uikit/motion/fade_in.dart';

class ContentCard extends StatelessWidget {
  final Widget child;
  final ContentCardType type;
  final Color? backgroundColor;

  /// Обводок в дизайн-системе нет: параметр ничего не рисует. Выделяй
  /// карточку тоном — [backgroundColor].
  @Deprecated('Обводок нет — выделяй карточку тоном (backgroundColor)')
  final Color? borderColor;

  @Deprecated('Обводок нет — выделяй карточку тоном (backgroundColor)')
  final double borderWidth;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;

  /// Теней у карточек нет: параметр ничего не рисует. Иерархия — тоном
  /// поверхности ([backgroundColor]).
  @Deprecated('Теней нет — иерархия тоном поверхности (backgroundColor)')
  final double? elevation;

  /// Появление карточки через [FadeIn] (fade + сдвиг снизу). Для каскада
  /// нескольких карточек задавайте [fadeInDelay] кратно их порядку.
  final bool fadeIn;
  final Duration fadeInDelay;

  const ContentCard({
    required this.child,
    this.type = ContentCardType.small,
    this.backgroundColor,
    @Deprecated('Обводок нет — выделяй карточку тоном (backgroundColor)')
    this.borderColor,
    @Deprecated('Обводок нет — выделяй карточку тоном (backgroundColor)')
    this.borderWidth = 0,
    this.borderRadius,
    this.padding,
    @Deprecated('Теней нет — иерархия тоном поверхности (backgroundColor)')
    this.elevation,
    this.fadeIn = false,
    this.fadeInDelay = Duration.zero,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final resolvedBorderRadius = borderRadius ?? _defaultBorderRadius(type);
    final bgColor = backgroundColor ?? colorScheme.surfaceContainer;

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: resolvedBorderRadius,
      ),
      child: ClipRRect(
        borderRadius: resolvedBorderRadius,
        child: Padding(
          padding: padding ?? _defaultPadding(type),
          child: child,
        ),
      ),
    );

    if (!fadeIn) return card;

    return FadeIn(delay: fadeInDelay, child: card);
  }

  // Маленькие карточки списков — r16 (lg); крупные/цветные — r28 (xl).
  static BorderRadius _defaultBorderRadius(ContentCardType type) =>
      switch (type) {
        ContentCardType.large ||
        ContentCardType.medium =>
          BorderRadius.circular(AppDimens.radius28),
        ContentCardType.smallWide ||
        ContentCardType.small =>
          BorderRadius.circular(AppDimens.radius16),
      };

  static EdgeInsetsGeometry _defaultPadding(ContentCardType type) =>
      switch (type) {
        ContentCardType.large => const EdgeInsets.all(24),
        ContentCardType.medium => const EdgeInsets.all(16),
        ContentCardType.smallWide =>
          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ContentCardType.small => const EdgeInsets.all(16),
      };
}
