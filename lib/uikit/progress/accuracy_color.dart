import 'package:flutter/widgets.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';

/// Цвет шкалы точности для процента [percent]: ≥90 %, ≥60 %, ниже.
///
/// Единственное место выбора цвета заливки для `FillNumber` в профиле и на
/// экране результата: решит владелец «всегда зелёный» — меняется здесь.
Color accuracyColorOf(AppColors colors, int percent) {
  if (percent >= 90) return colors.accuracyHigh;
  if (percent >= 60) return colors.accuracyMid;

  return colors.accuracyLow;
}
