import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Раскрывающийся блок: кликабельная шапка с шевроном и тело под ней.
///
/// Тело остаётся смонтированным и плавно схлопывается по высоте в обе
/// стороны. Свёрнутое тело исключено из семантики и фокуса. Состояние
/// раскрытия локальное.
///
/// reduced-motion ([AppMotion.reduced]): раскрывается без анимации.
class ExpandableSection extends StatefulWidget {
  /// Содержимое шапки. Шеврон справа добавляется автоматически.
  final Widget header;
  final Widget child;
  final bool initiallyExpanded;

  /// Отступы содержимого шапки внутри области нажатия.
  final EdgeInsetsGeometry headerPadding;

  static const _minHeaderHeight = 48.0;

  const ExpandableSection({
    required this.header,
    required this.child,
    this.initiallyExpanded = false,
    this.headerPadding = const EdgeInsets.symmetric(vertical: 8),
    super.key,
  });

  @override
  State<ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<ExpandableSection> {
  late bool _isExpanded = widget.initiallyExpanded;

  void _toggle() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    final duration =
        AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _isExpanded,
          child: ShapePressable(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(AppDimens.radius12),
            child: Container(
              constraints: const BoxConstraints(
                minHeight: ExpandableSection._minHeaderHeight,
              ),
              padding: widget.headerPadding,
              child: Row(
                children: [
                  Expanded(child: widget.header),
                  const Width(8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0,
                    duration: duration,
                    curve: AppMotion.emphasized,
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ClipRect(
          child: AnimatedAlign(
            alignment: Alignment.topCenter,
            heightFactor: _isExpanded ? 1 : 0,
            duration: duration,
            curve: AppMotion.emphasized,
            child: ExcludeFocus(
              excluding: !_isExpanded,
              child: ExcludeSemantics(
                excluding: !_isExpanded,
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
