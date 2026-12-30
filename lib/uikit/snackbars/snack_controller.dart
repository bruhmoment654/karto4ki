import 'package:flutter/material.dart';
import 'package:quizzerg/uikit/snackbars/sliding_snack_bar.dart';

/// Единая точка показа снеков.
///
/// Экраны не собирают [SnackBar] руками: вызов идёт через [show] или
/// [showError], поэтому оформление и длительность правятся в одном месте.
/// Все снеки выезжают снизу и так же уезжают — см. [SlidingSnackBar].
/// Ошибки пока выглядят так же, как обычные снеки — [showError] размечает
/// места вызова, чтобы будущее оформление ошибок не пришлось искать по экранам.
class SnackController {
  const SnackController._();

  /// Длительность по умолчанию: совпадает с материальной для короткого текста.
  static const defaultDuration = Duration(seconds: 4);

  /// Длительность для длинных многострочных сообщений (пути к файлам и т.п.).
  static const longDuration = Duration(seconds: 6);

  /// Показывает информационный снек.
  static void show(
    BuildContext context,
    String message, {
    Duration duration = defaultDuration,
  }) {
    _show(context, message, duration);
  }

  /// Показывает снек об ошибке.
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = defaultDuration,
  }) {
    _show(context, message, duration);
  }

  /// Показывает снек с действием отмены («Удалено · Отменить»).
  ///
  /// Закрытие с [SnackBarClosedReason.action] значит «отменить»; любое
  /// другое — действие подтверждено.
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndo(
    BuildContext context,
    String message, {
    required String undoLabel,
    Duration duration = defaultDuration,
  }) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    return messenger.showSnackBar(
      SlidingSnackBar(
        content: Text(message),
        duration: duration,
        // Снек с действием по умолчанию висит, пока его не закроют, — здесь
        // он должен уйти по таймеру: тогда удаление и подтверждается.
        persist: false,
        action: SnackBarAction(label: undoLabel, onPressed: () {}),
      ),
      snackBarAnimationStyle: SlidingSnackBar.animationStyle,
    );
  }

  /// Гасит текущий снек, если он ещё висит.
  static void hide(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  static void _show(BuildContext context, String message, Duration duration) {
    // Предыдущий снек гасим: иначе быстрые события выстраиваются в очередь
    // и пользователь читает уже неактуальные сообщения.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SlidingSnackBar(content: Text(message), duration: duration),
        snackBarAnimationStyle: SlidingSnackBar.animationStyle,
      );
  }
}
