import 'dart:ui' show Color;

/// Источник акцентного цвета системы (Material You, Android 12+).
abstract interface class ISystemColorSource {
  /// Акцент текущей темы устройства — seed для палитры приложения.
  ///
  /// `null` — системных цветов нет: iOS, Android младше 12, десктоп.
  /// Значение меняется со сменой обоев, поэтому читается заново при
  /// возврате приложения из фона.
  Future<Color?> loadAccent();
}
