import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;

import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Стандартное текстовое поле приложения (M3 Expressive «pill»).
///
/// Тональная заливка без обводки, скругление-стадион для однострочного поля и
/// r28 для многострочного. Состояние — тоном заливки: фокус —
/// `secondaryContainer`, ошибка — `errorContainer`, недоступное —
/// `surfaceContainer` с приглушённым текстом. Подпись всплывает мелкой
/// строкой внутри заливки, поддержаны иконки и helper/error под полем.
class Karto4kiTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool obscureText;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;

  /// Цвет заливки в покое. По умолчанию `surfaceContainerHighest`.
  /// Задавайте, если поле сливается с фоном (например, на диалогах).
  final Color? fillColor;

  /// Отступы контента (для компактных вариантов поля).
  final EdgeInsetsGeometry? contentPadding;

  /// Стиль текста (для компактных вариантов поля).
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final TapRegionCallback? onTapOutside;

  const Karto4kiTextField({
    this.controller,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onEditingComplete,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.autofocus = false,
    this.inputFormatters,
    this.fillColor,
    this.contentPadding,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.onTapOutside,
    super.key,
  });

  @override
  State<Karto4kiTextField> createState() => _Karto4kiTextFieldState();
}

class _Karto4kiTextFieldState extends State<Karto4kiTextField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  /// Радиус «пилюли»: заведомо больше половины высоты поля.
  static const _pillRadius = 999.0;

  static const _horizontalPadding = 22.0;
  static const _verticalPadding = 18.0;
  static const _labeledVerticalPadding = 10.0;

  bool get _multiline => widget.maxLines > 1;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(
      () => setState(() => _focused = _focusNode.hasFocus),
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final hasError = widget.errorText != null;
    final hasLabel = widget.labelText != null;
    final isEnabled = widget.enabled;

    final Color fill;
    if (!isEnabled) {
      fill = cs.surfaceContainer;
    } else if (hasError) {
      fill = cs.errorContainer;
    } else if (_focused) {
      fill = cs.secondaryContainer;
    } else {
      fill = widget.fillColor ?? cs.surfaceContainerHighest;
    }
    final onFill = hasError && isEnabled ? cs.onErrorContainer : cs.onSurface;
    final mutedOnFill =
        hasError && isEnabled ? cs.onErrorContainer : cs.onSurfaceVariant;
    final accent = _focused && !hasError ? cs.primary : mutedOnFill;

    final radius = _multiline
        ? BorderRadius.circular(AppDimens.radius28)
        : BorderRadius.circular(_pillRadius);
    // Линии нет. С UnderlineInputBorder всплывшая подпись остаётся внутри
    // заливки; у OutlineInputBorder она встаёт на верхнюю кромку «пилюли».
    final border = UnderlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    final labelStyle = textTheme.bodyLarge?.copyWith(color: mutedOnFill);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(color: fill, borderRadius: radius),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            maxLines: widget.maxLines,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onChanged: widget.onChanged,
            onEditingComplete: widget.onEditingComplete,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            inputFormatters: widget.inputFormatters,
            textAlign: widget.textAlign,
            onTapOutside: widget.onTapOutside,
            style: widget.textStyle ??
                textTheme.bodyLarge?.copyWith(
                  color: isEnabled ? onFill : cs.onSurfaceVariant,
                ),
            cursorColor: hasError ? cs.error : cs.primary,
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              prefixIconColor: accent,
              suffixIconColor: mutedOnFill,
              // Всплывшая подпись — тот же стиль в масштабе 0,75 (12).
              floatingLabelStyle: labelStyle?.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
              labelStyle: labelStyle,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: cs.onSurfaceVariant,
              ),
              // Заливку рисует AnimatedContainer (её можно анимировать).
              filled: false,
              isDense: widget.contentPadding != null,
              contentPadding: widget.contentPadding ??
                  EdgeInsets.symmetric(
                    horizontal: _horizontalPadding,
                    // С подписью отступ меньше: над текстом встаёт её строка,
                    // высота поля остаётся прежней.
                    vertical: hasLabel
                        ? _labeledVerticalPadding
                        : (_multiline ? 16 : _verticalPadding),
                  ),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
              disabledBorder: border,
            ),
          ),
        ),
        if (widget.errorText != null || widget.helperText != null)
          Padding(
            padding: const EdgeInsets.only(
              left: _horizontalPadding,
              top: 4,
              right: _horizontalPadding,
            ),
            child: Row(
              children: [
                if (hasError) ...[
                  Icon(Icons.error_outline_rounded, size: 16, color: cs.error),
                  const Width(4),
                ],
                Expanded(
                  child: Text(
                    widget.errorText ?? widget.helperText!,
                    style: textTheme.bodySmall?.copyWith(
                      color: hasError ? cs.error : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
