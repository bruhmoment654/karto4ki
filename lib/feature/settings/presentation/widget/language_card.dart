import 'package:flutter/material.dart';
import 'package:quizzerg/feature/settings/presentation/widget/settings_card.dart';
import 'package:quizzerg/l10n/app_localizations_x.dart';
import 'package:quizzerg/persistence/settings/data/settings_dto.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/motion/app_motion.dart';
import 'package:quizzerg/uikit/pressable/shape_pressable.dart';
import 'package:quizzerg/uikit/spacing/height.dart';
import 'package:quizzerg/uikit/spacing/width.dart';

/// Карточка настроек «Язык»: системный или один из языков приложения.
///
/// Не `AppButtonGroup`: четыре подписи в один ряд не помещаются на ширине 360,
/// ряд уезжает в прокрутку и прячет выбранный язык. Плитки 2×2 видны целиком.
class LanguageCard extends StatelessWidget {
  static const _gap = 8.0;

  /// Порядок плиток: системный первым, дальше языки приложения.
  static const _languages = [
    [AppLanguage.system, AppLanguage.ru],
    [AppLanguage.en, AppLanguage.fr],
  ];

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;
  final Duration fadeInDelay;

  const LanguageCard({
    required this.language,
    required this.onChanged,
    this.fadeInDelay = Duration.zero,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SettingsCard(
      icon: Icons.translate_rounded,
      title: l10n.settingsLanguageTitle,
      fadeInDelay: fadeInDelay,
      children: [
        for (final (index, row) in _languages.indexed) ...[
          if (index > 0) const Height(_gap),
          Row(
            children: [
              for (final (column, option) in row.indexed) ...[
                if (column > 0) const Width(_gap),
                Expanded(
                  child: _LanguageTile(
                    label: _labelOf(context, option),
                    isSelected: option == language,
                    onTap: () {
                      if (option != language) onChanged(option);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
        const Height(12),
        Text(
          l10n.settingsLanguageSystemHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Языки подписаны самоназваниями и не переводятся: свой язык человек
  /// должен узнать при любом текущем языке интерфейса.
  String _labelOf(BuildContext context, AppLanguage option) => switch (option) {
    AppLanguage.system => context.l10n.settingsLanguageSystem,
    AppLanguage.ru => 'Русский',
    AppLanguage.en => 'English',
    AppLanguage.fr => 'Français',
  };
}

/// Плитка языка. Выбор без обводки — тоном, формой и галочкой: выбранная
/// плитка из «пилюли» становится скруглённым прямоугольником, как кнопка
/// в `AppToggleButtonGroup`.
class _LanguageTile extends StatelessWidget {
  static const _height = 48.0;
  static const _iconSize = 18.0;

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final duration = AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.fast;
    final foreground = isSelected ? cs.onSecondaryContainer : cs.onSurface;

    return Semantics(
      selected: isSelected,
      button: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: isSelected ? AppDimens.radius12 : _height / 2),
        duration: duration,
        curve: AppMotion.emphasized,
        builder: (context, radius, child) => ShapePressable.builder(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          pressedBorderRadius: BorderRadius.circular(AppDimens.radius8),
          stateLayerColor: foreground,
          builder: (context, borderRadius) => AnimatedContainer(
            duration: duration,
            curve: AppMotion.emphasized,
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? cs.secondaryContainer
                  : cs.surfaceContainerHigh,
              borderRadius: borderRadius,
            ),
            child: child,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected) ...[
              Icon(Icons.check_rounded, size: _iconSize, color: foreground),
              const Width(6),
            ],
            // Подпись длиннее плитки ужимается, а не переносится.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
