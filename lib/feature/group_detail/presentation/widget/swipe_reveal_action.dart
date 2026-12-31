import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';

/// Область, в которой открыта не больше чем одна [SwipeRevealAction].
///
/// Оборачивает прокручиваемый список: открытая карточка закрывается, когда
/// список начинают прокручивать, трогают другую карточку или открывают её.
class SwipeRevealScope extends StatefulWidget {
  final Widget child;

  const SwipeRevealScope({required this.child, super.key});

  @override
  State<SwipeRevealScope> createState() => _SwipeRevealScopeState();
}

class _SwipeRevealScopeState extends State<SwipeRevealScope> {
  _SwipeRevealActionState? _open;

  void _didOpen(_SwipeRevealActionState item) {
    _closeExcept(item);
    _open = item;
  }

  void _didClose(_SwipeRevealActionState item) {
    if (identical(_open, item)) _open = null;
  }

  void _closeExcept(_SwipeRevealActionState? item) {
    final open = _open;
    if (open != null && !identical(open, item)) open._close();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollStartNotification>(
      onNotification: (_) {
        _closeExcept(null);

        return false;
      },
      child: widget.child,
    );
  }
}

/// Карточка, которую смахивают влево, чтобы показать кнопку действия.
///
/// Смахнуть карточку целиком нельзя: она сдвигается ровно на ширину кнопки
/// и остаётся в этом положении. Само действие выполняет только нажатие на
/// кнопку; обратный смах или тап по карточке прячут кнопку.
class SwipeRevealAction extends StatefulWidget {
  /// Ключ кнопки действия — для тестов.
  static const actionKey = ValueKey('swipe_reveal_action');

  final Widget child;
  final IconData icon;

  /// Подпись кнопки для экранного диктора и подсказки.
  final String actionLabel;
  final VoidCallback onActionPressed;

  /// Скругление кнопки — то же, что у карточки.
  final BorderRadius borderRadius;

  /// Выключенная карточка не смахивается, открытая закрывается.
  final bool enabled;

  const SwipeRevealAction({
    required this.child,
    required this.icon,
    required this.actionLabel,
    required this.onActionPressed,
    required this.borderRadius,
    this.enabled = true,
    super.key,
  });

  @override
  State<SwipeRevealAction> createState() => _SwipeRevealActionState();
}

class _SwipeRevealActionState extends State<SwipeRevealAction>
    with SingleTickerProviderStateMixin {
  static const _actionWidth = 72.0;
  static const _gap = 8.0;
  static const _extent = _actionWidth + _gap;

  /// Доля ширины кнопки, на которую иконка отстоит от своего места, пока
  /// кнопка закрыта: задаёт, насколько иконка медленнее края контейнера.
  static const _parallaxFactor = 0.3;

  /// Скорость смаха, после которой карточка доезжает в сторону жеста,
  /// даже если не пройдена половина пути.
  static const _flingVelocity = 300.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
  );
  _SwipeRevealScopeState? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = context.findAncestorStateOfType<_SwipeRevealScopeState>();
  }

  @override
  void didUpdateWidget(SwipeRevealAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _controller.value = 0;
      _scope?._didClose(this);
    }
  }

  @override
  void dispose() {
    _scope?._didClose(this);
    _controller.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    _controller.stop();
    _scope?._didOpen(this);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _controller.value -= (details.primaryDelta ?? 0) / _extent;
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final shouldOpen = switch (velocity) {
      < -_flingVelocity => true,
      > _flingVelocity => false,
      _ => _controller.value >= 0.5,
    };
    if (shouldOpen) {
      _settle(1);
    } else {
      _close();
    }
  }

  void _close() {
    _scope?._didClose(this);
    if (mounted) _settle(0);
  }

  /// Доводит карточку до [target]; при отключённых анимациях — сразу.
  void _settle(double target) {
    if (AppMotion.reduced(context)) {
      _controller.value = target;
    } else {
      _controller.animateTo(target, curve: AppMotion.emphasized);
    }
  }

  void _onActionPressed() {
    _close();
    widget.onActionPressed();
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.enabled;

    return Listener(
      onPointerDown: (_) => _scope?._closeExcept(this),
      child: GestureDetector(
        onHorizontalDragStart: isEnabled ? _onDragStart : null,
        onHorizontalDragUpdate: isEnabled ? _onDragUpdate : null,
        onHorizontalDragEnd: isEnabled ? _onDragEnd : null,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final progress = _controller.value;
            final isRevealed = progress > 0;

            return Stack(
              children: [
                // Кнопка строится, только пока карточка сдвинута: иначе она
                // просвечивала бы под карточкой во время её появления.
                // Её контейнер занимает ровно открывшееся место и растёт
                // вместе со смещением карточки.
                if (isRevealed)
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: 0,
                    width: math.max(0, _extent * progress - _gap),
                    child: _ActionButton(
                      isActive: progress >= 1,
                      // Иконка едет к центру кнопки вслед за краем
                      // контейнера, но медленнее него. Привязана к пальцу,
                      // своей анимации у неё нет.
                      parallaxOffset: AppMotion.reduced(context)
                          ? 0
                          : (1 - progress) * _actionWidth * _parallaxFactor,
                      fullWidth: _actionWidth,
                      icon: widget.icon,
                      label: widget.actionLabel,
                      borderRadius: widget.borderRadius,
                      onPressed: _onActionPressed,
                    ),
                  ),
                Transform.translate(
                  offset: Offset(-_extent * progress, 0),
                  child: GestureDetector(
                    // Тап по сдвинутой карточке прячет кнопку, а не
                    // открывает карточку.
                    onTap: isRevealed ? _close : null,
                    child: IgnorePointer(ignoring: isRevealed, child: child),
                  ),
                ),
              ],
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

/// Кнопка действия: контейнер растягивается от нуля до [fullWidth] и
/// обрезает иконку своей формой; иконка в растяжении не участвует и лишь
/// сдвигается на [parallaxOffset].
class _ActionButton extends StatelessWidget {
  static const _iconSize = 24.0;

  /// Ширина полностью открытой кнопки.
  final double fullWidth;
  final IconData icon;
  final String label;
  final BorderRadius borderRadius;
  final VoidCallback onPressed;

  /// Нажимается только полностью открытая кнопка.
  final bool isActive;

  /// Сдвиг иконки от её конечного места к краю, от которого растёт
  /// контейнер.
  final double parallaxOffset;

  const _ActionButton({
    required this.isActive,
    required this.parallaxOffset,
    required this.fullWidth,
    required this.icon,
    required this.label,
    required this.borderRadius,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: label,
      // Нажатие — морфинг углов, как у остальных нажимаемых поверхностей.
      child: ShapePressable.builder(
        key: SwipeRevealAction.actionKey,
        onTap: onPressed,
        isEnabled: isActive,
        borderRadius: borderRadius,
        stateLayerColor: colorScheme.onErrorContainer,
        builder: (context, borderRadius) => ClipRRect(
          borderRadius: borderRadius,
          child: ColoredBox(
            color: colorScheme.errorContainer,
            // Содержимое свёрстано в полную ширину кнопки и прижато к
            // правому краю, от которого контейнер растёт. Иконка есть
            // всегда — контейнер обрезает её своей формой, пока до неё не
            // дорос.
            child: OverflowBox(
              alignment: Alignment.centerRight,
              minWidth: fullWidth,
              maxWidth: fullWidth,
              child: Center(
                child: Transform.translate(
                  offset: Offset(parallaxOffset, 0),
                  child: Icon(
                    icon,
                    size: _iconSize,
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
