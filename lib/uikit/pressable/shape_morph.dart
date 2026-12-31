import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/pressable/shape_morph_controller.dart';

/// Строит кнопку с текущей формой.
///
/// [shape] — `null`, пока кнопка в покое: тогда форму даёт её собственный
/// стиль, и вид не отличается от кнопки без обёртки. [states] передаётся
/// кнопке как `statesController` — по нему обёртка узнаёт о нажатии.
typedef ShapeMorphBuilder =
    Widget Function(
      BuildContext context,
      OutlinedBorder? shape,
      WidgetStatesController states,
    );

/// Нажатие кнопки в стиле M3 Expressive: при зажатии углы пружинно
/// уменьшаются, масштаб не меняется. Ripple и state layer рисует сама
/// кнопка — по той же форме.
///
/// «Пилюля» ([StadiumBorder]) сжимается до скруглённого прямоугольника с
/// радиусом [pillPressedRadius] (ступень S кнопок M3E — 8, M — 12),
/// скруглённый прямоугольник — до половины своего радиуса, как
/// `ShapePressable`. Остальные формы не морфятся.
///
/// reduced-motion ([AppMotion.reduced]): форма меняется сразу, без пружины.
class ShapeMorph extends StatefulWidget {
  const ShapeMorph({
    required this.shape,
    required this.builder,
    this.pillPressedRadius = AppDimens.radius8,
    this.isEnabled = true,
    this.detectsPointer = false,
    super.key,
  });

  /// Форма кнопки в покое.
  final OutlinedBorder shape;
  final ShapeMorphBuilder builder;
  final double pillPressedRadius;

  /// Недоступная кнопка не морфится.
  final bool isEnabled;

  /// Нажатие ловится по указателю, а не по `statesController`: для кнопок,
  /// которые его не принимают (FAB, чип). Палец, уехавший с кнопки, держит
  /// форму нажатой до отпускания.
  final bool detectsPointer;

  /// Форма зажатой кнопки для формы покоя [rest]; `null` — не морфится.
  static OutlinedBorder? pressedShapeOf(
    OutlinedBorder rest, {
    double pillPressedRadius = AppDimens.radius8,
  }) {
    const pressedRadiusFactor = 0.5;

    return switch (rest) {
      StadiumBorder(:final side) => RoundedRectangleBorder(
        side: side,
        borderRadius: BorderRadius.circular(pillPressedRadius),
      ),
      RoundedRectangleBorder(:final side, :final borderRadius) =>
        RoundedRectangleBorder(
          side: side,
          borderRadius: borderRadius * pressedRadiusFactor,
        ),
      _ => null,
    };
  }

  @override
  State<ShapeMorph> createState() => _ShapeMorphState();
}

class _ShapeMorphState extends State<ShapeMorph>
    with SingleTickerProviderStateMixin {
  final _states = WidgetStatesController();
  late final ShapeMorphController _controller = ShapeMorphController(
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _states.addListener(_onStatesChanged);
  }

  @override
  void didUpdateWidget(covariant ShapeMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isEnabled && _controller.isPressed) {
      _controller.cancel(isReduced: AppMotion.reduced(context));
    }
  }

  @override
  void dispose() {
    _states
      ..removeListener(_onStatesChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onStatesChanged() {
    if (!mounted) return;
    final isReduced = AppMotion.reduced(context);
    final isPressed =
        widget.isEnabled && _states.value.contains(WidgetState.pressed);
    if (isPressed == _controller.isPressed) return;

    if (isPressed) {
      _controller.press(isReduced: isReduced);
    } else {
      _controller.release(isReduced: isReduced);
    }
  }

  OutlinedBorder? _shapeAt(double t) {
    if (t == 0) return null;
    final pressed = ShapeMorph.pressedShapeOf(
      widget.shape,
      pillPressedRadius: widget.pillPressedRadius,
    );
    if (pressed == null) return null;

    // Overshoot пружины за пределы 0..1 форме не нужен: «пилюля» круглее
    // стать не может.
    if (t >= 1) return pressed;
    final shape = ShapeBorder.lerp(widget.shape, pressed, t.clamp(0, 1));

    return shape is OutlinedBorder ? shape : null;
  }

  void _setPointerPressed(bool isPressed) =>
      _states.update(WidgetState.pressed, isPressed);

  @override
  Widget build(BuildContext context) {
    final button = AnimatedBuilder(
      animation: _controller.animation,
      builder: (context, _) =>
          widget.builder(context, _shapeAt(_controller.value), _states),
    );
    if (!widget.detectsPointer) return button;

    return Listener(
      onPointerDown: (_) => _setPointerPressed(true),
      onPointerUp: (_) => _setPointerPressed(false),
      onPointerCancel: (_) => _setPointerPressed(false),
      child: button,
    );
  }
}
