# Какой виджет брать

## Нужно → виджет → файл

Пути — от `lib/uikit/`.

### Каркас и контейнеры

| Нужно | Виджет | Файл |
|-------|--------|------|
| Каркас экрана | `AppScaffold` | `scaffold/app_scaffold.dart` |
| Шапка вкладки: заголовок, подзаголовок, действие | `AppPageHeader` | `appbar/app_page_header.dart` |
| Шапка внутреннего экрана с «назад» | `AppPageHeader.withBack` | `appbar/app_page_header.dart` |
| AppBar | `DefaultAppBar`, `.withBack`, `.expanded` | `appbar/karto4ki_app_bar.dart` |
| Карточка-поверхность | `ContentCard` + `ContentCardType` | `content_card/content_card.dart` |
| Строка списка: иконка, заголовок, описание | `AppItemCard` | `item_card/app_item_card.dart` |
| Нажимаемая карточка, плитка, строка | `ShapePressable.builder` | `pressable/shape_pressable.dart` |
| Раскрывающийся блок | `ExpandableSection` | `expandable/expandable_section.dart` |
| Плашка-фигура с иконкой | `ShapePlate` + `ShapePlateKind` | `shape/shape_plate.dart` |
| Плашка-счётчик на карточке | `AppStatChip` | `chip/app_stat_chip.dart` |
| Отступ | `Height`, `Width`, `SliverHeight`, `SliverWidth` | `spacing/` |

### Действия

| Нужно | Виджет | Файл |
|-------|--------|------|
| Кнопка с подписью, S (40) | `Karto4kiButton` + `Karto4kiButtonVariant` | `buttons/karto4ki_button.dart` |
| Кнопка со своим содержимым или стилем | `AppFilledButton`, `AppFilledButton.tonal`, `AppTextButton`, `AppOutlinedButton` | `buttons/app_material_buttons.dart` |
| Кнопка M / L / XL или квадратная | `M3EButton` в `M3EScope` | пакет |
| Иконка-кнопка с заливкой, в том числе в диалоге | `AppIconButton`; со своим стилем — `AppContainerIconButton` | `buttons/app_icon_button.dart`, `buttons/app_material_buttons.dart` |
| Нажатие своего контрола с формой | `ShapeMorph` | `pressable/shape_morph.dart` |
| Иконка-кнопка S без контейнера | `IconButton` (без параметров размера) | Flutter |
| Иконка-кнопка с заливкой, другой ступени, переключатель | `M3EIconButton` в `M3EScope` | пакет |
| Главное действие экрана | `AppFloatingActionButton` | `buttons/app_fab.dart` |
| Фильтр, одиночный выбор с подписями | `AppButtonGroup` | `buttons/app_button_group.dart` |
| Одиночный выбор иконками (режим темы) | `AppToggleButtonGroup` | `buttons/app_toggle_button_group.dart` |
| Кнопка с меню вариантов | `M3ESplitButton` в `M3EScope` | пакет |
| Несколько действий из FAB | `M3EFabMenu` в `M3EScope` | пакет |
| Панель действий | `M3EToolbar` в `M3EScope` | пакет |

### Ввод и выбор

| Нужно | Виджет | Файл |
|-------|--------|------|
| Текстовое поле | `Karto4kiTextField` | `fields/karto4ki_text_field.dart` |
| Переключатель | `AppSwitch` | `switch/app_switch.dart` |
| Слайдер, диапазон, оттенок | `AppSlider`, `AppRangeSlider`, `HueSlider` | `slider/` |
| Выпадающий список | `AppDropdown` | `dropdown/app_dropdown.dart` |

### Обратная связь и состояния

| Нужно | Виджет | Файл |
|-------|--------|------|
| Пустое состояние | `AppEmptyState` | `empty_state/app_empty_state.dart` |
| Загрузка, длительность неизвестна | `AppLoadingIndicator` | `progress/app_loading_indicator.dart` |
| Загрузка внутри кнопки | `AppWavyCircularProgress` | `progress/app_wavy_circular_progress.dart` |
| Скелетон | `SkeletonBox` в `SkeletonPulse` | `skeleton/` |
| Линейный прогресс | `AppLinearProgress` | `progress/app_linear_progress.dart` |
| Полоса точности в карточке | `WaveFillBar` | `progress/wave_fill_bar.dart` |
| Кольцо точности 48 / 64 / 88 | `AppAccuracyRing` | `progress/app_accuracy_ring.dart` |
| Кольцо-герой с содержимым в центре | `AnimatedCircularProgress` | `progress/animated_circular_progress.dart` |
| Итог теста | `LiquidScoreRing` | `progress/liquid_score_ring.dart` |
| Неделя стрика | `StreakWeekDays` | `progress/streak_week_days.dart` |
| Диалог | `AppDialog` + `AppDialogAction(variant:)`: «Отмена» — `ghost`, подтверждение — `primary`, удаление и выход — `destructive`; подтверждение одной строкой — `AppDialog.confirm(isDestructive:)`. Показ через `DialogController` | `dialogs/` |
| Шторка действий | `AppActionSheet` | `dialogs/app_action_sheet.dart` |
| Снек | `SnackController`, `SlidingSnackBar` | `snackbars/` |

### Motion

| Нужно | Виджет | Файл |
|-------|--------|------|
| Появление блока | `FadeIn` или `ContentCard(fadeIn: true)` | `motion/fade_in.dart` |
| Каскад списка | `StaggeredAppear` в `AnimationLimiter` | `motion/staggered_appear.dart` |
| Смена содержимого на месте | `AppAnimatedSwitcher` + `AppSwitcherTransition` | `motion/app_animated_switcher.dart` |
| Плавная смена размера | `AppAnimatedSize` | `motion/app_animated_size.dart` |
| Накрутка числа | `CountUpText` | `motion/count_up_text.dart` |
| Токены | `AppMotion` | `motion/app_motion.dart` |

## Пакет или свой виджет

| Ситуация | Что брать |
|----------|-----------|
| Есть обёртка в `lib/uikit/` | Обёртку. Компонент пакета в обход неё не бери |
| Обёртки нет; нужен компонент M3E со своим поведением — ступени XS–XL, морфинг формы, группа кнопок, split button, FAB menu, тулбар, индикатор | Компонент пакета в `M3EScope` |
| Тот же компонент пакета нужен второй фиче | Обёртку в uikit по [/create-uikit](mdc:.claude/skills/create-uikit/SKILL.md), фичи переводятся на неё |
| Нужно нажатие на произвольном содержимом проекта: карточка, плитка, строка | `ShapePressable` — свой. `M3ETappable` не бери |
| Модальное окно: диалог, шторка, меню | Свои: `AppDialog`, `AppActionSheet`, `AppDropdown` |
| Визуализация данных, которой нет в M3 | Свой `CustomPainter` в `lib/uikit/progress/` на токенах темы и `AppMotion` |
| Простая кнопка S с подписью | `Karto4kiButton` |

Почему так:

- Пакет построен на `material_ui` — отдельной копии Material. Тему, `Material` и локализации приложения
  он не видит, поэтому каждый компонент пакета стоит в `M3EScope`: тот отдаёт роли схемы приложения и шрифт.
- Подпись `M3EButton` пакет берёт мельче темы (XS — 11, S — 12). Каждой кнопке с подписью передавай
  `decoration: M3EButtonDecoration.styleFrom(textStyle: M3EScope.buttonLabelStyleOf(context))`.
- `M3EScope` подменяет `IconTheme` и `DefaultTextStyle`. Заворачивай в него только компонент пакета,
  а не экран, карточку или строку с текстом проекта.
- Модальные компоненты пакета пушатся в корневой навигатор — за пределы `M3EScope` — и теряют тему.
- `ShapePressable` свой: он живёт в теме приложения, обрезает ripple по анимируемому радиусу
  контейнера, не гасит вложенные кнопки и отменяется прокруткой и свайпом.
- Пружины пакета — `M3EMotion.spatialFast / spatialDefault / spatialSlow` и `effectsFast / effectsDefault /
  effectsSlow`. В проекте им соответствуют `AppMotion.shapeSpring` (fast spatial: жёсткость 1400,
  затухание 0.9) и кривые `AppMotion`. В коде фич бери `AppMotion`.

## Пример: компонент пакета в фиче

```dart
// ✅ Только компонент пакета внутри скоупа.
M3EScope(
  child: M3EIconButton(
    icon: const Icon(Icons.check_rounded),
    variant: M3EIconButtonVariant.filled,
    size: M3EIconButtonSize.sm,
    width: M3EIconButtonWidth.wide,
    tooltip: context.l10n.commonReorderDone,
    onPressed: viewModel.onReorderDonePressed,
  ),
)
```

```dart
// ❌ Скоуп вокруг строки: текст и иконки проекта получат тему пакета.
M3EScope(
  child: Row(
    children: [
      Text(title, style: textTheme.titleMedium),
      M3EIconButton(icon: const Icon(Icons.check_rounded), onPressed: onPressed),
    ],
  ),
)
```
