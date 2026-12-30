import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';

/// Строит контейнер с текущим (анимируемым) радиусом углов.
typedef ShapePressableBuilder =
    Widget Function(BuildContext context, BorderRadius borderRadius);

/// Нажатие в стиле M3 Expressive: state layer с ripple по форме контейнера и
/// пружинное уменьшение радиуса углов. Масштаб не меняется.
///
/// Форму рисует сам контейнер, поэтому морфинг углов работает только через
/// [ShapePressable.builder]: радиус из билдера передаётся контейнеру, и
/// ripple обрезается ровно по нему. Обычный конструктор — для содержимого без
/// собственного фона: там морфится только форма state layer.
///
/// Жесты ловит [InkWell] под содержимым, поэтому вложенные кнопки остаются
/// отдельными целями и гасят нажатие родителя, а перетаскивание и смахивание
/// отменяют нажатие через арену жестов. Ripple рисуется слоем поверх
/// содержимого: непрозрачный фон контейнера его не закрывает.
///
/// Без [onTap] и [onLongPress] или при `isEnabled: false` не нажимается.
class ShapePressable extends StatefulWidget {
  const ShapePressable({
    required Widget this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.borderRadius = BorderRadius.zero,
    this.pressedBorderRadius,
    this.stateLayerColor,
    this.isEnabled = true,
    this.enableFeedback = false,
  }) : builder = null;

  const ShapePressable.builder({
    required ShapePressableBuilder this.builder,
    super.key,
    this.onTap,
    this.onLongPress,
    this.borderRadius = BorderRadius.zero,
    this.pressedBorderRadius,
    this.stateLayerColor,
    this.isEnabled = true,
    this.enableFeedback = false,
  }) : child = null;

  final Widget? child;
  final ShapePressableBuilder? builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Радиус контейнера в покое. Должен совпадать с радиусом самого
  /// контейнера, иначе ripple выйдет за углы.
  final BorderRadius borderRadius;

  /// Радиус при зажатии. По умолчанию — половина [borderRadius].
  final BorderRadius? pressedBorderRadius;

  /// Цвет state layer — цвет содержимого контейнера. По умолчанию
  /// `onSurface` темы; для цветных контейнеров передавай их «on»-цвет,
  /// иначе слой сольётся с фоном.
  final Color? stateLayerColor;

  final bool isEnabled;

  /// Системный отклик [InkWell] (звук тапа, вибрация долгого нажатия на
  /// Android). Выключен: у прежнего эффекта отклика не было.
  final bool enableFeedback;

  @override
  State<ShapePressable> createState() => _ShapePressableState();
}

class _ShapePressableState extends State<ShapePressable>
    with SingleTickerProviderStateMixin {
  /// Непрозрачность pressed state layer по M3.
  static const _stateLayerOpacity = 0.1;
  static const _pressedRadiusFactor = 0.5;

  /// Быстрый тап короче кадра: держим форму нажатой, чтобы морфинг был виден.
  static const _minPressDuration = Duration(milliseconds: 120);
  static const _stateLayerFade = Duration(milliseconds: 150);

  /// 0 — покой, 1 — зажато. Пружина с overshoot выходит за границы.
  late final AnimationController _morph = AnimationController.unbounded(
    vsync: this,
  );
  final _inkKey = GlobalKey();
  final _splashes = <InteractiveInkFeature>{};
  InteractiveInkFeature? _currentSplash;
  Timer? _minPressTimer;
  bool _isPressed = false;
  bool _isReleasePending = false;

  bool get _isInteractive =>
      widget.isEnabled && (widget.onTap != null || widget.onLongPress != null);

  Color get _stateLayerColor =>
      (widget.stateLayerColor ?? Theme.of(context).colorScheme.onSurface)
          .withValues(alpha: _stateLayerOpacity);

  BorderRadius get _currentRadius {
    final rest = widget.borderRadius;
    final t = _morph.value;
    if (t == 0) return rest;

    final pressed = widget.pressedBorderRadius ?? rest * _pressedRadiusFactor;
    final radius = BorderRadius.lerp(rest, pressed, t)!;

    return BorderRadius.only(
      topLeft: radius.topLeft.clamp(minimum: Radius.zero),
      topRight: radius.topRight.clamp(minimum: Radius.zero),
      bottomLeft: radius.bottomLeft.clamp(minimum: Radius.zero),
      bottomRight: radius.bottomRight.clamp(minimum: Radius.zero),
    );
  }

  @override
  void didUpdateWidget(covariant ShapePressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isInteractive && _isPressed) _release();
  }

  @override
  void deactivate() {
    // Как в InkWell: ink-эффекты снимаются до того, как пропадёт их Material.
    for (final splash in _splashes.toList()) {
      splash.dispose();
    }
    _splashes.clear();
    _currentSplash = null;
    super.deactivate();
  }

  @override
  void dispose() {
    _minPressTimer?.cancel();
    _morph.dispose();
    super.dispose();
  }

  void _onHighlightChanged(bool isHighlighted) {
    if (!mounted) return;
    if (isHighlighted) {
      _press();
    } else {
      // Отмену жеста уже обработал `_onTapCancel`; сюда доходит отпускание.
      _currentSplash?.confirm();
      _currentSplash = null;
      if (_minPressTimer?.isActive ?? false) {
        _isReleasePending = true;
      } else {
        _release();
      }
    }
  }

  void _press() {
    _isReleasePending = false;
    _minPressTimer?.cancel();
    _minPressTimer = Timer(_minPressDuration, () {
      if (mounted && _isReleasePending) _release();
    });
    setState(() => _isPressed = true);
    _animateMorph(1);
  }

  void _release() {
    _isReleasePending = false;
    if (!_isPressed) return;
    setState(() => _isPressed = false);
    _animateMorph(0);
  }

  void _animateMorph(double target) {
    if (AppMotion.reduced(context)) {
      _morph.value = target;

      return;
    }
    unawaited(
      _morph
          .animateWith(
            SpringSimulation(
              AppMotion.shapeSpring,
              _morph.value,
              target,
              _morph.velocity,
            ),
          )
          // Пружина останавливается в пределах допуска, а не точно в цели.
          .then<void>((_) {
            if (mounted) _morph.value = target;
          }),
    );
  }

  void _onTapDown(TapDownDetails details) {
    // InkWell зовёт onTapDown и тогда, когда нажата вложенная кнопка, —
    // highlight в этом случае не включается, ripple не нужен.
    if (!_isPressed) return;
    final inkContext = _inkKey.currentContext;
    final box = inkContext?.findRenderObject();
    if (inkContext == null || box is! RenderBox) return;

    late final InteractiveInkFeature splash;
    splash = Theme.of(context).splashFactory.create(
      controller: Material.of(inkContext),
      referenceBox: box,
      position: box.globalToLocal(details.globalPosition),
      color: _stateLayerColor,
      containedInkWell: true,
      textDirection: Directionality.of(context),
      onRemoved: () {
        _splashes.remove(splash);
        if (_currentSplash == splash) _currentSplash = null;
      },
    );
    _splashes.add(splash);
    _currentSplash = splash;
  }

  void _onTapCancel() {
    _currentSplash?.cancel();
    _currentSplash = null;
  }

  @override
  Widget build(BuildContext context) {
    final builder = widget.builder;
    final textStyle = DefaultTextStyle.of(context);
    final content = builder == null
        ? widget.child!
        : AnimatedBuilder(
            animation: _morph,
            builder: (context, _) => builder(context, _currentRadius),
          );

    return Stack(
      // Содержимое получает те же ограничения, что и без обёртки.
      fit: StackFit.passthrough,
      children: [
        // InkWell нужен Material-предок; сам он ничего не рисует.
        Material(
          type: MaterialType.transparency,
          // Material подменяет DefaultTextStyle — возвращаем внешний.
          child: DefaultTextStyle(
            style: textStyle.style,
            textAlign: textStyle.textAlign,
            softWrap: textStyle.softWrap,
            overflow: textStyle.overflow,
            maxLines: textStyle.maxLines,
            textWidthBasis: textStyle.textWidthBasis,
            textHeightBehavior: textStyle.textHeightBehavior,
            child: InkWell(
              onTap: _isInteractive ? widget.onTap : null,
              onLongPress: _isInteractive ? widget.onLongPress : null,
              // InkWell с любым tap-колбэком считает себя включённым.
              onTapDown: _isInteractive ? _onTapDown : null,
              onTapCancel: _isInteractive ? _onTapCancel : null,
              onHighlightChanged: _onHighlightChanged,
              enableFeedback: widget.enableFeedback,
              // Свои ink-эффекты InkWell легли бы под непрозрачный контейнер.
              splashFactory: NoSplash.splashFactory,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              child: content,
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _morph,
              builder: (context, child) =>
                  ClipRRect(borderRadius: _currentRadius, child: child),
              child: Material(
                type: MaterialType.transparency,
                child: AnimatedOpacity(
                  key: _inkKey,
                  opacity: _isPressed ? 1 : 0,
                  duration: _stateLayerFade,
                  child: ColoredBox(
                    color: _stateLayerColor,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
