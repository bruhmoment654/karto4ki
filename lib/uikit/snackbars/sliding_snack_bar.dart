import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';

/// Снек, который выезжает снизу и так же уезжает.
///
/// Штатный [SnackBar] раскрывается на месте за четверть секунды: высота у него
/// невелика, поэтому движения почти не видно и кажется, что он просто
/// появился. Здесь оформление, действие и жесты остаются штатными, а
/// появление заменено: снек целиком сдвигается из-под нижнего края на свою
/// высоту и одновременно проявляется.
///
/// Показывается через [SlidingSnackBar.animationStyle] — длительность
/// перехода задаёт `ScaffoldMessenger`.
class SlidingSnackBar extends SnackBar {
  /// Длительности появления и ухода.
  static const animationStyle = AnimationStyle(
    duration: AppMotion.medium,
    reverseDuration: AppMotion.fast,
  );

  const SlidingSnackBar({
    required super.content,
    super.duration,
    super.action,
    super.persist,
    super.animation,
    super.key,
  });

  /// `ScaffoldMessenger` подставляет анимацию через этот метод. Штатная
  /// реализация вернула бы обычный [SnackBar] — переход потерялся бы.
  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) {
    return SlidingSnackBar(
      key: key ?? fallbackKey,
      content: content,
      duration: duration,
      action: action,
      persist: persist,
      animation: newAnimation,
    );
  }

  @override
  State<SnackBar> createState() => _SlidingSnackBarState();
}

class _SlidingSnackBarState extends State<SnackBar> {
  static const _hidden = Offset(0, 1);

  @override
  Widget build(BuildContext context) {
    final animation = widget.animation;
    // Штатный переход выключен: внутренний снек сразу в конечном состоянии,
    // двигает и проявляет его обёртка.
    final snackBar = SnackBar(
      content: widget.content,
      duration: widget.duration,
      action: widget.action,
      persist: widget.persist,
      animation: kAlwaysCompleteAnimation,
    );
    if (animation == null || AppMotion.reduced(context)) return snackBar;

    final curve = CurveTween(curve: AppMotion.emphasized);

    return SlideTransition(
      position: animation.drive(
        Tween(begin: _hidden, end: Offset.zero).chain(curve),
      ),
      child: FadeTransition(opacity: animation.drive(curve), child: snackBar),
    );
  }
}
