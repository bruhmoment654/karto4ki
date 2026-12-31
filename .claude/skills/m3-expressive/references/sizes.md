# Размеры, радиусы, отступы, типографика

Числа M3E — из m3.material.io и таблиц пакета `material_3_expressive`. Столбец «Где взять» — что в
проекте даёт этот размер. Компоненты пакета работают только внутри
[M3EScope](mdc:lib/uikit/m3e/m3e_scope.dart).

## Icon button

| Ступень | Контейнер | Иконка | Узкий / широкий контейнер | Область нажатия | Где взять |
|---------|-----------|--------|---------------------------|-----------------|-----------|
| XS | 32×32 | 20 | 28×32 / 40×32 | 48×48 | `M3EIconButton(size: M3EIconButtonSize.xs)` |
| S (по умолчанию) | 40×40 | 24 | 32×40 / 52×40 | 48×48 | `IconButton` без параметров размера или `M3EIconButton(size: M3EIconButtonSize.sm)` |
| M | 56×56 | 24 | 48×56 / 72×56 | 56×56 | `M3EIconButton(size: M3EIconButtonSize.md)` |
| L | 96×96 | 32 | 64×96 / 128×96 | 96×96 | `M3EIconButton(size: M3EIconButtonSize.lg)` |
| XL | 136×136 | 40 | 104×136 / 184×136 | 136×136 | `M3EIconButton(size: M3EIconButtonSize.xl)` |

- Ширина — `M3EIconButtonWidth.narrow` / `defaultWidth` / `wide`. Широкая — способ выделить главное действие.
- Вид — `M3EIconButtonVariant.standard` (без контейнера), `tonal`, `filled`. `outlined` запрещён.
- Форма — `M3EIconButtonShapeVariant.round` / `square`. Переключатель (`isSelected` + `selectedIcon`)
  при выборе меняет круг на квадрат — это и есть индикатор состояния.
- Где какая ступень: шапка и строки — S; плотный ряд внутри карточки — XS; главное действие
  экрана-инструмента (плеер, таймер) — M и крупнее. Равные по важности кнопки — одного размера.
- У Flutter `IconButton` не трогай `iconSize`, `padding`, `constraints`, `visualDensity`: дефолт уже S.
  Нужна другая ступень или заливка — бери `M3EIconButton`.

## Кнопки

| Ступень | Высота | Отступ по горизонтали | Иконка | Радиус квадратной / нажатой | Где взять |
|---------|--------|-----------------------|--------|-----------------------------|-----------|
| XS | 32 | 16 | 20 | 12 / 8 | `M3EButton(size: M3EButtonSize.xs)`; фильтры — `AppButtonGroup` |
| S (по умолчанию) | 40 | 16 | 20 | 12 / 8 | `Karto4kiButton` (тема: `minimumSize 0×40`, `StadiumBorder`, w600) или `M3EButton` |
| M | 56 | 24 | 24 | 16 / 12 | `M3EButton(size: M3EButtonSize.md)` |
| L | 96 | 48 | 32 | 28 / 16 | `M3EButton(size: M3EButtonSize.lg)` |
| XL | 136 | 64 | 40 | 28 / 16 | `M3EButton(size: M3EButtonSize.xl)` |

- Круглая кнопка — радиус «full» на любой ступени.
- Варианты `Karto4kiButton`: `primary` (залитая), `secondary` (тональная), `ghost` (текстовая),
  `accent` (`tertiaryContainer`), `destructive` (`errorContainer`), `success`. `outline` запрещён.
- Варианты `M3EButton`: `M3EButtonStyle.filled` / `tonal` / `text`. `outlined` запрещён.
- По умолчанию — S. M (56) — единственное главное действие внизу экрана или в пустом состоянии.
  L и XL — только hero-экраны.
- Кнопка во всю ширину — `Karto4kiButton(isExpanded: true)`.

## Группы кнопок

| Что | Число |
|-----|-------|
| Зазор стандартной группы | 8 (`AppButtonGroup`) |
| Внутренний отступ стандартной группы XS / S / M–XL | 18 / 12 / 8 |
| Зазор связанной группы | 2 на любой ступени |
| Внутренний радиус связанной группы XS / S / M / L / XL | 4 / 8 / 8 / 16 / 20 |
| Минимальная ширина кнопки XS и S | 48 |

Одиночный выбор с подписями — [AppButtonGroup](mdc:lib/uikit/buttons/app_button_group.dart) (XS, тональная).
Одиночный выбор иконками — [AppToggleButtonGroup](mdc:lib/uikit/buttons/app_toggle_button_group.dart).
Выбранная кнопка меняет цвет и форму, галочку не добавляй.

Split button: зазор между частями 2; внутренний радиус XS–M — 4, L — 8, XL — 12. Виджет — `M3ESplitButton`.

## FAB

| Вариант | Размер | Где взять |
|---------|--------|-----------|
| FAB проекта | 64×64, r28, иконка 28, `AppColors.fab` / `onFab` | [AppFloatingActionButton](mdc:lib/uikit/buttons/app_fab.dart) |
| M3E FAB / medium / large | 56 / 80 / 96 | `M3EFab` — только если владелец попросил другой размер |
| Extended FAB small / medium / large | высота 56 / 80 / 96, ширина от 80 | пакет |
| FAB menu | 2–6 пунктов, пункты размера M-кнопки, кнопка закрытия 56 | `M3EFabMenu` |

- Один FAB на экран — главное действие. Малый FAB (`FloatingActionButton.small`) в M3E не рекомендован.
- Голый `FloatingActionButton` не используй: теряется появление и reduced motion.

## Тулбары и шапки

| Что | Число | Где взять |
|-----|-------|-----------|
| Высота тулбара M3E | 64, внешний отступ ≥ 16 | `M3EToolbar` |
| Отступ плавающего тулбара от края | 16 (вертикального — 24) | — |
| Шапка экрана-вкладки | отступы 16 / 16 / 16 / 24, заголовок `displaySmall` w500, −0.5 | [AppPageHeader](mdc:lib/uikit/appbar/app_page_header.dart) |
| Шапка с «назад» | отступы 4 / 4 / 16 / 0, шеврон 28 в `IconButton` | `AppPageHeader.withBack` |
| AppBar | высота `kToolbarHeight` (56) или +32 для `expanded` | [DefaultAppBar](mdc:lib/uikit/appbar/karto4ki_app_bar.dart) |
| Навбар | высота 80, индикатор `secondaryContainer` | тема |

Тулбар M3E бывает `standard` (спокойный) и `vibrant` (акцентный). Акцентный цвет обозначает
временный режим экрана — например, редактирование.

## Индикаторы

| Что | Размер | Где взять |
|-----|--------|-----------|
| Загрузка 0,2–5 с | 48 (фигура 38); меньше 0,2 с — ничего | [AppLoadingIndicator](mdc:lib/uikit/progress/app_loading_indicator.dart), размер 24…240 |
| Загрузка в кнопке | — | [AppWavyCircularProgress](mdc:lib/uikit/progress/app_wavy_circular_progress.dart) |
| Линейный прогресс | на всю ширину | [AppLinearProgress](mdc:lib/uikit/progress/app_linear_progress.dart) (`isWavy` — «змейка») |
| Кольцо точности | 48 / 64 / 88, толщина 5 / 6 / 7 | [AppAccuracyRing](mdc:lib/uikit/progress/app_accuracy_ring.dart), `AppAccuracyRingSize.small / medium / large` |
| Кольцо-герой | 132 (на узком экране до 88), толщина 10 (8) | [AnimatedCircularProgress](mdc:lib/uikit/progress/animated_circular_progress.dart) |
| Полоса с волной | высота 6 | [WaveFillBar](mdc:lib/uikit/progress/wave_fill_bar.dart) |

Неопределённый индикатор в определённый не превращай: это два разных компонента.

## Радиусы

Класс `AppDimens`, файл [app_radii.dart](mdc:lib/uikit/app_radii.dart).

| Токен | Число | Для чего |
|-------|-------|----------|
| `radius4` | 4 | подсветка найденного текста, мелкие метки |
| `radius8` | 8 | чип статистики (`AppStatChip`) |
| `radius12` | 12 | плашка-иконка 48–52 (`AppItemCard`), вложенный блок в карточке r28 с отступом 16 |
| `radius16` | 16 | карточка списка (`ContentCardType.small`, `smallWide`) |
| `radius20` | 20 | строка настроек, плитка внутри карточки r28 с отступом 8 |
| `radius28` | 28 | крупная карточка (`ContentCardType.medium`, `large`), диалог, шторка, FAB, поиск |
| `radius32` | 32 | большая карточка прохождения |
| `radius48` | 48 | карточка прохождения теста |
| — | full | кнопки, чипы-«пилюли», поля в одну строку (`StadiumBorder`) |

Вложенный радиус = внешний − отступ: карточка r28 с отступом 16 → блок r12; с отступом 8 → r20.
Большой радиус на плотном содержимом режет текст — бери шаг меньше.

## Отступы

| Что | Число |
|-----|-------|
| Поля экрана по горизонтали | 16 |
| Между карточками в списке | 8 или 12; в макетах — 10 (статистика) и 14 (дашборд профиля) |
| Отступ карточки | `ContentCardType.large` — 24, `medium` — 16, `small` — 16, `smallWide` — 24×16; дашборд профиля — 20 |
| Иконка — текст в строке | 12–16; в кнопке — 8 |
| Заголовок — подзаголовок | 2–4 |
| Между разделами экрана | 24–32 |
| Поля диалога | 16 от края экрана |

Новый код без макета — только кратные 4. Некратные числа (11, 14, 18) — из макета, свои не добавляй.

## Типографика

Шкала M3 из `Theme.of(context).textTheme`, два шрифта:

| Стили | Шрифт | Начертание |
|-------|-------|------------|
| `display*` (57 / 45 / 36) | Roboto Flex | `wdth` 50, `opsz` 144 / 120 / 96, w700 |
| `headline*` (32 / 28 / 24) | Roboto Flex | `wdth` 62, `opsz` 96 / 72 / 60, w600 |
| `title*`, `body*`, `label*`, кнопки | Onest | вес — `fontWeight` |

- Оба шрифта variable. Вес — только `fontWeight` (`copyWith(fontWeight: …)`): ось `wght` Flutter ставит сам.
  Ширина и оптический размер Roboto Flex — `fontVariations`, они уже в стилях темы.
- Заголовку нужен размер вне шкалы — `appDisplayType(size:, wdth:, opsz:, weight:, height:)` из
  [app_display_type.dart](mdc:lib/uikit/theme/app_display_type.dart): `opsz` бери близким к размеру (до 144),
  `wdth` — 50 для экранного заголовка, 62 для строки мельче 32. `fontFamily` в фиче не пиши.
- Roboto Flex — только для коротких заголовков и крупных чисел. Абзац, подпись, кнопка — Onest.
- Акцент на заголовке — весом (`w800`) на том же стиле; `letterSpacing` заголовкам не задавай.

| Что | Стиль | Вес, цвет |
|-----|-------|-----------|
| Заголовок экрана | `displaySmall` (36) | вес темы (w700) |
| Заголовок пустого состояния | `headlineSmall` (24) | w600 |
| Главное число блока | `headlineMedium` (28) и крупнее | w800, акцентный цвет |
| Заголовок карточки, имя | `titleLarge` (22) | w600–w700 |
| Заголовок строки, значение в строке | `titleMedium` (16) | w500; значение — w700–w800 |
| Название метрики, подпись кнопки | `labelLarge` (14) | w600 |
| Основной текст | `bodyLarge` (16) / `bodyMedium` (14) | `onSurface` |
| Пояснение, знаменатель «142/200» | `bodySmall` (12) | `onSurfaceVariant` |
| Подпись дня, мелкая метка | `labelSmall` (11) | w500, «сегодня» — w800 |

- Иерархия — размером и весом, не цветом одного размера. Число и его подпись — разные стили.
- Число, которое меняется или накручивается (`CountUpText`), — в контейнере фиксированной ширины
  или с `FontFeature.tabularFigures()`.
- Свой `fontSize` — только когда размер зависит от геометрии (число внутри кольца).
