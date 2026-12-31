import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quizzerg/uikit/app_radii.dart';
import 'package:quizzerg/uikit/dialogs/open_modals_observer.dart';
import 'package:quizzerg/uikit/motion/reduced_motion_page_transitions_builder.dart';
import 'package:quizzerg/uikit/slider/bar_slider_shapes.dart';
import 'package:quizzerg/uikit/theme/app_colors.dart';
import 'package:quizzerg/uikit/theme/app_display_type.dart';
import 'package:quizzerg/uikit/theme/hidden_theme_freeze.dart';
import 'package:quizzerg/uikit/theme/palette/app_palette.dart';
import 'package:quizzerg/uikit/theme/palette/seed_palette.dart';

/// Тема Material You (M3 Expressive) для karto4ki / quizzerg.
///
/// Цвета приходят из палитры ([AppPalette]): «Цветной» строит всё из seed
/// (слайдер акцента в настройках), «Монохром» и «AMOLED» — серые с одним
/// акцентом. Здесь только темы компонентов: NavigationBar, Card, FAB, Dialog,
/// FilledButton, SearchBar, Slider — они берут роли схемы и [AppColors],
/// поэтому новая палитра правок здесь не требует.
///
/// Легаси-геттеры [AppThemeColorSchemeX] (card/muted/border/foreground…)
/// отображены на тональные роли M3 и тоже следуют за палитрой.
///
/// Шрифт текста — Onest; заголовки (`display*`, `headline*`) — узкий высокий
/// Roboto Flex, см. [appDisplayType]. Радиусы — см. AppDimens.
class AppTheme {
  /// Фиолетовый seed (раньше дефолт был зелёным). Слайдер в настройках его меняет.
  static const defaultSeedColor = Color(0xFF6750A4);

  /// Текст приложения: body, title, label, кнопки.
  static const _fontFamily = 'Onest';

  /// Ширина заголовков Roboto Flex: display уже, headline чуть шире —
  /// на 24–32 px слишком узкое начертание теряет читаемость.
  static const _displayWidth = 50.0;
  static const _headlineWidth = 62.0;

  /// Заголовки: размеры шкалы M3, начертание узкое и высокое. `opsz`
  /// следует за размером. Display тяжелее headline; акцент — весом через
  /// `copyWith(fontWeight: …)`.
  static final _displayTextTheme = TextTheme(
    displayLarge: appDisplayType(
      size: 57,
      wdth: _displayWidth,
      opsz: 144,
      weight: FontWeight.w700,
      height: 64 / 57,
    ),
    displayMedium: appDisplayType(
      size: 45,
      wdth: _displayWidth,
      opsz: 120,
      weight: FontWeight.w700,
      height: 52 / 45,
    ),
    displaySmall: appDisplayType(
      size: 36,
      wdth: _displayWidth,
      opsz: 96,
      weight: FontWeight.w700,
      height: 44 / 36,
    ),
    headlineLarge: appDisplayType(
      size: 32,
      wdth: _headlineWidth,
      opsz: 96,
      weight: FontWeight.w600,
      height: 40 / 32,
    ),
    headlineMedium: appDisplayType(
      size: 28,
      wdth: _headlineWidth,
      opsz: 72,
      weight: FontWeight.w600,
      height: 36 / 28,
    ),
    headlineSmall: appDisplayType(
      size: 24,
      wdth: _headlineWidth,
      opsz: 60,
      weight: FontWeight.w600,
      height: 32 / 24,
    ),
  );

  /// Экраны под текущим маршрутом не пересобираются на смене темы — см.
  /// [HiddenThemeFreeze].
  static const _pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: HiddenThemeFreezePageTransitionsBuilder(
        ReducedMotionPageTransitionsBuilder(
          ModalAwarePageTransitionsBuilder(
            PredictiveBackPageTransitionsBuilder(),
          ),
        ),
      ),
      TargetPlatform.iOS: HiddenThemeFreezePageTransitionsBuilder(
        CupertinoPageTransitionsBuilder(),
      ),
      TargetPlatform.macOS: HiddenThemeFreezePageTransitionsBuilder(
        CupertinoPageTransitionsBuilder(),
      ),
      TargetPlatform.windows: HiddenThemeFreezePageTransitionsBuilder(
        ReducedMotionPageTransitionsBuilder(ZoomPageTransitionsBuilder()),
      ),
      TargetPlatform.linux: HiddenThemeFreezePageTransitionsBuilder(
        ReducedMotionPageTransitionsBuilder(ZoomPageTransitionsBuilder()),
      ),
    },
  );

  static ThemeData light({
    Color seedColor = defaultSeedColor,
    AppPalette palette = const SeedPalette(),
  }) =>
      fromPalette(palette, brightness: Brightness.light, accent: seedColor);

  static ThemeData dark({
    Color seedColor = defaultSeedColor,
    AppPalette palette = const SeedPalette(),
  }) =>
      fromPalette(palette, brightness: Brightness.dark, accent: seedColor);

  static ThemeData fromPalette(
    AppPalette palette, {
    required Brightness brightness,
    required Color accent,
  }) {
    final cs = palette.colorScheme(brightness: brightness, accent: accent);

    return _build(cs, palette.appColors(cs, accent: accent));
  }

  /// Статус-бар контрастный теме: тёмные иконки на светлой, светлые на
  /// тёмной.
  static SystemUiOverlayStyle systemOverlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // Android: цвет иконок; iOS: яркость фона под статус-баром.
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    );
  }

  static ThemeData _build(ColorScheme cs, AppColors colors) {
    final theme = _buildBase(cs, colors);

    // Стиль заголовка диалога собирается из готовой темы вторым шагом:
    // AlertDialog не сливает его со своим дефолтом, а размеры шкалы лежат
    // в `typography`, цвет и шрифт — в `textTheme`.
    final dialogTitleStyle = theme.typography.englishLike.headlineSmall
        ?.merge(theme.textTheme.headlineSmall)
        .copyWith(fontWeight: FontWeight.w600);

    return theme.copyWith(
      dialogTheme: theme.dialogTheme.copyWith(
        titleTextStyle: dialogTitleStyle,
      ),
    );
  }

  /// Обводок в дизайн-системе нет: компоненты, которые Material рисует
  /// с контуром (OutlinedButton, SegmentedButton, Chip, Switch, поле ввода),
  /// здесь переведены на тональную заливку.
  static ThemeData _buildBase(ColorScheme cs, AppColors colors) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      extensions: [colors],
      scaffoldBackgroundColor: cs.surface,
      fontFamily: _fontFamily,
      textTheme: _displayTextTheme,
      pageTransitionsTheme: _pageTransitionsTheme,
      appBarTheme: AppBarTheme(
        // Фон прозрачный, и без явного стиля AppBar считает его тёмным —
        // иконки статус-бара становятся белыми и на светлой теме.
        systemOverlayStyle: systemOverlayStyle(cs.brightness),
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: cs.onSurface,
      ),
      // M3-навигация снизу (заменяет BottomNavigationBar).
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: cs.surfaceContainer,
        indicatorColor: cs.secondaryContainer,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      cardTheme: CardThemeData(
        color: cs.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // Крупный expressive FAB 64dp, r28; цвет главного действия — из палитры.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.fab,
        foregroundColor: colors.onFab,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        sizeConstraints: const BoxConstraints.tightFor(width: 64, height: 64),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: _fontFamily,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: _fontFamily,
          ),
        ),
      ),
      // Контура нет: OutlinedButton рисуется тональной «пилюлей».
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: cs.surfaceContainerHighest,
          foregroundColor: cs.onSurface,
          minimumSize: const Size(0, 40),
          shape: const StadiumBorder(),
          side: BorderSide.none,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: _fontFamily,
          ),
        ),
      ),
      // Сегменты без контура: невыбранные — тон на шаг светлее диалога,
      // выбранный — secondaryContainer.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: cs.surfaceContainerHighest,
          foregroundColor: cs.onSurfaceVariant,
          selectedBackgroundColor: cs.secondaryContainer,
          selectedForegroundColor: cs.onSecondaryContainer,
          side: BorderSide.none,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: _fontFamily,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      // Выключенный свитч — без контура трека: трек тоном, включённый —
      // primary с галочкой в ручке.
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackOutlineWidth: const WidgetStatePropertyAll(0),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          if (states.contains(WidgetState.selected)) return null;

          return cs.surfaceContainerHighest;
        }),
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) return null;
          // Недоступный — цвет по умолчанию.
          if (states.contains(WidgetState.disabled)) {
            return const Icon(Icons.check_rounded);
          }

          // Ручка включённого — onPrimary; галочка на ней — primary.
          return Icon(Icons.check_rounded, color: cs.primary);
        }),
      ),
      // Шторка — тот же слой, что диалог: в AMOLED surfaceContainerLow
      // совпадает с фоном экрана.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        modalBackgroundColor: cs.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: cs.onSurfaceVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radius28),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surfaceContainerHigh,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        // Внешние поля диалога — 16 со всех сторон (дефолт M3 — 40×24).
        insetPadding: const EdgeInsets.all(16),
      ),
      // Поле без линии: тональная заливка. Karto4kiTextField рисует заливку
      // сам, это оформление — для «голого» TextField.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHigh,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppDimens.radius28)),
          borderSide: BorderSide.none,
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStatePropertyAll(cs.surfaceContainerHigh),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 16,
        activeTrackColor: cs.primary,
        inactiveTrackColor: cs.secondaryContainer,
        thumbColor: cs.primary,
        // Деления остаются (значение «прилипает» к шагу), но точки не рисуем.
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        // Ручка-«пилюля» M3 Expressive: 4×44, вместо круглого thumb.
        thumbShape: const BarSliderThumbShape(),
        rangeThumbShape: const BarRangeSliderThumbShape(),
        // Трек с «вырезом» под ручку (сегменты со скруглёнными концами).
        trackShape: const CutoutSliderTrackShape(),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant, thickness: 1),
    );
  }

  /// Конвертация hue (0–360) в seed-цвет для слайдера в настройках.
  static Color seedColorFromHue(double hue) =>
      HSLColor.fromAHSL(1, hue.clamp(0, 360), 0.5, 0.55).toColor();
}

/// Легаси-геттеры палитры, использовавшиеся по экранам, переотображены на
/// реальные тональные роли M3 — старые места вызова (`cs.card`, `cs.muted`,
/// `cs.foreground`…) продолжают работать и следуют за палитрой.
/// В новом коде предпочитай нативные роли. Цвета сверх ролей M3 (`success`,
/// `warning`…) — в [AppColors].
extension AppThemeColorSchemeX on ColorScheme {
  Color get scaffoldBackground => surface;

  Color get card => surfaceContainer;

  Color get muted => surfaceContainerHigh;

  Color get mutedForeground => onSurfaceVariant;

  Color get border => outlineVariant;

  Color get foreground => onSurface;

  Color get secondaryForeground => onSecondaryContainer;

  Color get accent => tertiary;

  /// Пул тональных контейнеров для карточек групп: (container, onContainer).
  /// Цвет берётся по позиции группы в списке: `pool[index % pool.length]`,
  /// поэтому меняется вместе с порядком групп.
  ///
  /// В тёмной цветной теме акцентные контейнеры яркие (`…Fixed`), а
  /// `secondaryContainer` остаётся тёмным тоном выбора — третья карточка
  /// берёт `secondaryFixed`, чтобы не выпадать из ряда. В монохроме
  /// контейнеры серые, и пул остаётся серым.
  List<(Color, Color)> get groupCardPool {
    final hasBrightAccents =
        brightness == Brightness.dark && primaryContainer == primaryFixed;

    return [
      (primaryContainer, onPrimaryContainer),
      (tertiaryContainer, onTertiaryContainer),
      if (hasBrightAccents)
        (secondaryFixed, onSecondaryFixed)
      else
        (secondaryContainer, onSecondaryContainer),
    ];
  }
}
