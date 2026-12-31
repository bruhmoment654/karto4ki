import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';

/// Морфинг формы при нажатии в стиле M3 Expressive: значение 0 — покой,
/// 1 — зажато, между ними пружина [AppMotion.shapeSpring].
///
/// Общая механика для нажимаемых карточек (`ShapePressable`) и кнопок
/// (`ShapeMorph`): быстрый тап держит форму нажатой не меньше
/// [minPressDuration], иначе морфинг не успевает стать видимым; в
/// reduced-motion значение меняется сразу, без пружины.
class ShapeMorphController {
  ShapeMorphController({required TickerProvider vsync, this.onPressedChanged})
    : _morph = AnimationController.unbounded(vsync: vsync);

  /// Быстрый тап короче кадра: держим форму нажатой, чтобы морфинг был виден.
  static const minPressDuration = Duration(milliseconds: 120);

  /// Зовётся, когда [isPressed] меняется, — в том числе при отложенном
  /// отпускании.
  final VoidCallback? onPressedChanged;

  /// Пружина с overshoot выходит за границы 0..1.
  final AnimationController _morph;
  Timer? _minPressTimer;
  bool _isPressed = false;
  bool _isReleasePending = false;
  bool _isDisposed = false;

  Animation<double> get animation => _morph;

  double get value => _morph.value;

  bool get isPressed => _isPressed;

  /// Форма сейчас не в покое: зажата или ещё возвращается.
  bool get isMorphing => _isPressed || _morph.value != 0;

  void press({required bool isReduced}) {
    _isReleasePending = false;
    _minPressTimer?.cancel();
    _minPressTimer = Timer(minPressDuration, () {
      if (!_isDisposed && _isReleasePending) _releaseNow(isReduced: isReduced);
    });
    if (!_isPressed) {
      _isPressed = true;
      onPressedChanged?.call();
    }
    _animateTo(1, isReduced: isReduced);
  }

  /// Отпускание. Пока не вышло [minPressDuration], откладывается до него.
  void release({required bool isReduced}) {
    if (_minPressTimer?.isActive ?? false) {
      _isReleasePending = true;
    } else {
      _releaseNow(isReduced: isReduced);
    }
  }

  /// Отпускание без ожидания [minPressDuration] — элемент стал недоступен.
  void cancel({required bool isReduced}) {
    _minPressTimer?.cancel();
    _releaseNow(isReduced: isReduced);
  }

  void dispose() {
    _isDisposed = true;
    _minPressTimer?.cancel();
    _morph.dispose();
  }

  void _releaseNow({required bool isReduced}) {
    _isReleasePending = false;
    if (!_isPressed) return;
    _isPressed = false;
    onPressedChanged?.call();
    _animateTo(0, isReduced: isReduced);
  }

  void _animateTo(double target, {required bool isReduced}) {
    if (isReduced) {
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
            if (!_isDisposed && !_morph.isAnimating) _morph.value = target;
          }),
    );
  }
}
