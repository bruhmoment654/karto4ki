import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/pressable/shape_morph.dart';

enum _Kind { filled, tonal, text, outlined }

/// Залитая кнопка: главное действие. `tonal` — второстепенное.
///
/// Вид и параметры — как у [FilledButton], [TextButton] и [OutlinedButton]
/// (оформляет тема), добавлено одно: при зажатии углы пружинно уменьшаются
/// ([ShapeMorph]). Ripple и state layer — штатные, по той же форме.
///
/// В фичах бери эти кнопки или `Karto4kiButton`, а не Material-кнопки
/// напрямую: у тех форма при нажатии не меняется.
class AppFilledButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget? icon;
  final Widget child;

  /// Радиус зажатой «пилюли»: 8 для ступени S (40), 12 для M (56).
  final double pillPressedRadius;
  final _Kind _kind;

  const AppFilledButton({
    required this.onPressed,
    required this.child,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : icon = null,
       _kind = _Kind.filled;

  const AppFilledButton.icon({
    required this.onPressed,
    required Widget this.icon,
    required Widget label,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : child = label,
       _kind = _Kind.filled;

  const AppFilledButton.tonal({
    required this.onPressed,
    required this.child,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : icon = null,
       _kind = _Kind.tonal;

  const AppFilledButton.tonalIcon({
    required this.onPressed,
    required Widget this.icon,
    required Widget label,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : child = label,
       _kind = _Kind.tonal;

  @override
  Widget build(BuildContext context) => _MorphButton(
    kind: _kind,
    onPressed: onPressed,
    style: style,
    icon: icon,
    pillPressedRadius: pillPressedRadius,
    child: child,
  );
}

/// Текстовая кнопка: «Отмена», ссылка-действие.
class AppTextButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget? icon;
  final Widget child;

  /// Радиус зажатой «пилюли»: 8 для ступени S (40), 12 для M (56).
  final double pillPressedRadius;

  const AppTextButton({
    required this.onPressed,
    required this.child,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : icon = null;

  const AppTextButton.icon({
    required this.onPressed,
    required Widget this.icon,
    required Widget label,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : child = label;

  @override
  Widget build(BuildContext context) => _MorphButton(
    kind: _Kind.text,
    onPressed: onPressed,
    style: style,
    icon: icon,
    pillPressedRadius: pillPressedRadius,
    child: child,
  );
}

/// Кнопка на стиле `outlinedButtonTheme`: в теме это тональная «пилюля»
/// без линии. Обводку задаёт только бренд-кнопка входа — своим стилем.
class AppOutlinedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget? icon;
  final Widget child;

  /// Радиус зажатой «пилюли»: 8 для ступени S (40), 12 для M (56).
  final double pillPressedRadius;

  const AppOutlinedButton({
    required this.onPressed,
    required this.child,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : icon = null;

  const AppOutlinedButton.icon({
    required this.onPressed,
    required Widget this.icon,
    required Widget label,
    this.style,
    this.pillPressedRadius = AppDimens.radius8,
    super.key,
  }) : child = label;

  @override
  Widget build(BuildContext context) => _MorphButton(
    kind: _Kind.outlined,
    onPressed: onPressed,
    style: style,
    icon: icon,
    pillPressedRadius: pillPressedRadius,
    child: child,
  );
}

class _MorphButton extends StatelessWidget {
  final _Kind kind;
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget? icon;
  final Widget child;
  final double pillPressedRadius;

  const _MorphButton({
    required this.kind,
    required this.onPressed,
    required this.style,
    required this.icon,
    required this.child,
    required this.pillPressedRadius,
  });

  /// Форма покоя — та же, что получит кнопка: свой стиль, затем тема,
  /// затем «пилюля» M3.
  OutlinedBorder _restShape(BuildContext context) {
    final themeStyle = switch (kind) {
      _Kind.filled || _Kind.tonal => FilledButtonTheme.of(context).style,
      _Kind.text => TextButtonTheme.of(context).style,
      _Kind.outlined => OutlinedButtonTheme.of(context).style,
    };

    return style?.shape?.resolve(const {}) ??
        themeStyle?.shape?.resolve(const {}) ??
        const StadiumBorder();
  }

  @override
  Widget build(BuildContext context) {
    return ShapeMorph(
      shape: _restShape(context),
      pillPressedRadius: pillPressedRadius,
      isEnabled: onPressed != null,
      builder: (context, shape, states) => _button(
        // В покое стиль не трогаем: кнопка выглядит как без обёртки.
        shape == null
            ? style
            : (style ?? const ButtonStyle()).copyWith(
                shape: WidgetStatePropertyAll(shape),
                // Форму ведёт пружина; своя анимация Material её догоняла бы.
                animationDuration: Duration.zero,
              ),
        states,
      ),
    );
  }

  Widget _button(ButtonStyle? style, WidgetStatesController states) {
    final icon = this.icon;

    return switch (kind) {
      _Kind.filled =>
        icon == null
            ? FilledButton(
                onPressed: onPressed,
                style: style,
                statesController: states,
                child: child,
              )
            : FilledButton.icon(
                onPressed: onPressed,
                style: style,
                statesController: states,
                icon: icon,
                label: child,
              ),
      _Kind.tonal =>
        icon == null
            ? FilledButton.tonal(
                onPressed: onPressed,
                style: style,
                statesController: states,
                child: child,
              )
            : FilledButton.tonalIcon(
                onPressed: onPressed,
                style: style,
                statesController: states,
                icon: icon,
                label: child,
              ),
      _Kind.text =>
        icon == null
            ? TextButton(
                onPressed: onPressed,
                style: style,
                statesController: states,
                child: child,
              )
            : TextButton.icon(
                onPressed: onPressed,
                style: style,
                statesController: states,
                icon: icon,
                label: child,
              ),
      _Kind.outlined =>
        icon == null
            ? OutlinedButton(
                onPressed: onPressed,
                style: style,
                statesController: states,
                child: child,
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                style: style,
                statesController: states,
                icon: icon,
                label: child,
              ),
    };
  }
}

/// Иконка-кнопка с видимым контейнером (заливка задана в [style]) и
/// нажатием M3 Expressive: круглый контейнер сжимается до скруглённого
/// квадрата.
///
/// Вид — как у [IconButton] с тем же стилем. Кнопке без контейнера (стрелка
/// «назад», действие шапки) морфить нечего: бери обычный [IconButton], его
/// state layer круглый.
class AppContainerIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final ButtonStyle? style;
  final String? tooltip;
  final VisualDensity? visualDensity;

  const AppContainerIconButton({
    required this.onPressed,
    required this.icon,
    this.style,
    this.tooltip,
    this.visualDensity,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final style = this.style;

    return ShapeMorph(
      shape: style?.shape?.resolve(const {}) ?? const StadiumBorder(),
      isEnabled: onPressed != null,
      builder: (context, shape, states) => IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        visualDensity: visualDensity,
        statesController: states,
        style: shape == null
            ? style
            : (style ?? const ButtonStyle()).copyWith(
                shape: WidgetStatePropertyAll(shape),
                animationDuration: Duration.zero,
              ),
        icon: icon,
      ),
    );
  }
}
