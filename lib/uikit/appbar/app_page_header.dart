import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/motion/app_animated_switcher.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/skeleton_gif/skeleton_gif.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Переиспользуемый заголовок страницы.
///
/// Два варианта:
/// - [AppPageHeader] — заголовок + подзаголовок слева, экшен справа.
/// - [AppPageHeader.withBack] — шеврон назад, SkeletonGif + заголовок
///   в колонке, экшен справа.
class AppPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onTitlePressed;
  final Widget? action;

  const AppPageHeader({
    required this.title,
    this.subtitle,
    this.onTitlePressed,
    this.action,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onTitlePressed,
                  child: Text(
                    title,
                    style: textTheme.displaySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                _CollapsibleSubtitle(
                  subtitle: subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[
            const Width(16),
            action!,
          ],
        ],
      ),
    );
  }

  /// Вариант с кнопкой назад (шеврон).
  static Widget withBack({
    required String title,
    required VoidCallback onBackPressed,
    String? subtitle,
    VoidCallback? onTitlePressed,
    Widget? action,
    Widget? trailing,
    Color? foregroundColor,
    Color? subtitleColor,
    Key? key,
  }) {
    return _AppPageHeaderWithBack(
      title: title,
      onBackPressed: onBackPressed,
      subtitle: subtitle,
      onTitlePressed: onTitlePressed,
      action: action,
      trailing: trailing,
      foregroundColor: foregroundColor,
      subtitleColor: subtitleColor,
      key: key,
    );
  }
}

/// Подзаголовок, который может появляться и пропадать (подсказка режима
/// редактирования): высота шапки доезжает, а не прыгает.
///
/// Раскрытие — по высоте через [SizeTransition], а не `AnimatedSize`: рядом
/// в шапке в тот же момент меняет ширину действие, ширина колонки плывёт
/// каждый кадр, и `AnimatedSize` из-за этого бросает анимацию и встаёт сразу
/// в конечный размер.
class _CollapsibleSubtitle extends StatelessWidget {
  final String? subtitle;
  final TextStyle? style;

  const _CollapsibleSubtitle({required this.subtitle, required this.style});

  @override
  Widget build(BuildContext context) {
    final text = subtitle;

    return AnimatedSwitcher(
      duration: AppMotion.reduced(context)
          ? Duration.zero
          : AppAnimatedSwitcher.duration,
      switchInCurve: AppMotion.emphasized,
      switchOutCurve: AppMotion.emphasized,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topLeft,
        child: FadeTransition(opacity: animation, child: child),
      ),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        children: [...previousChildren, ?currentChild],
      ),
      child: text == null
          ? const SizedBox.shrink()
          : Padding(
              key: ValueKey(text),
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: style),
            ),
    );
  }
}

class _AppPageHeaderWithBack extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onBackPressed;
  final VoidCallback? onTitlePressed;
  final Widget? action;

  /// Блок справа на уровне заголовка: по вертикали — по центру блока
  /// «заголовок + подзаголовок». Заголовок уступает ему ширину.
  final Widget? trailing;
  final Color? foregroundColor;
  final Color? subtitleColor;

  const _AppPageHeaderWithBack({
    required this.title,
    required this.onBackPressed,
    this.subtitle,
    this.onTitlePressed,
    this.action,
    this.trailing,
    this.foregroundColor,
    this.subtitleColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: onBackPressed,
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: foregroundColor ?? colorScheme.onSurface,
                    size: 28,
                  ),
                ),
                const SkeletonGif(height: 36),
                const Spacer(),
                if (action != null) action!,
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(44, 12, 16, 24),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onTitlePressed,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: textTheme.displaySmall?.copyWith(
                            color: foregroundColor ?? colorScheme.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null) ...[
                          const Height(4),
                          Text(
                            subtitle!,
                            style: textTheme.bodyMedium?.copyWith(
                              color:
                                  subtitleColor ?? colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
