---
name: m3-expressive
description: Вёрстка экранов и виджетов karto4ki по Material 3 Expressive — правило «без обводок», тональные поверхности, формы и радиусы, размеры кнопок / icon button / FAB, выбор uikit-виджета или компонента пакета material_3_expressive, motion, паттерны (empty state, блок статистики, «метка — значение», индикаторы недели, режим редактирования в шапке), анти-паттерны и чек-лист. Использовать перед любой вёрсткой, правкой UI и ревью вёрстки.
---

# Material 3 Expressive в karto4ki

Скилл отвечает на вопрос «как это должно выглядеть». Архитектура экрана — в
[screen-structure](mdc:.cursor/rules/screen-structure.mdc) и [presentation-layer](mdc:.cursor/rules/presentation-layer.mdc).

Числа и имена ниже проверены по коду. Каждое решение на экране обязано отвечать на один вопрос:
**куда оно направляет внимание?** Не направляет — это шум, убери.

Справочники читай по задаче:

| Нужно | Файл |
|-------|------|
| Точные размеры компонентов, радиусы, отступы, типографика | [references/sizes.md](references/sizes.md) |
| Какой виджет взять: uikit, пакет или свой | [references/widgets.md](references/widgets.md) |
| Паттерны и анти-паттерны с кодом «плохо → хорошо» | [references/patterns.md](references/patterns.md) |

## 1. Порядок работы

1. Найди экран в макетах `design_handoff_material_you/` (лежат только в основной копии
   `/Users/user/Documents/work/karto4ki/`, читать как текст): артборды — `karto4ki.html`, экраны —
   `screens-*.jsx`, компоненты — `m3-components.jsx`, токены — `m3.css`, решения — `DECISIONS.md`,
   анимации — `ANIMATIONS.md`. Браузер ради скриншота не поднимай.
2. Чего нет в макете, но есть в приложении, — оставляй и верстай по этому скиллу.
3. Макет противоречит разделу 2 (в макете есть `border`) — прав скилл: обводку замени тоном.
4. Подбери виджеты по [references/widgets.md](references/widgets.md), размеры — по [references/sizes.md](references/sizes.md).
5. Перед сдачей пройди чек-лист из раздела 8.

## 2. Жёсткие правила

### 2.1. Обводок нет

В дизайн-системе нет обводок вообще. Запрещено в новом и изменяемом коде:

- `Border.all`, `Border(...)`, `BorderSide(...)` с цветом, `OutlineInputBorder` с видимой линией;
- `OutlinedButton`, `IconButton.outlined`, `Karto4kiButtonVariant.outline`,
  `M3EButtonStyle.outlined`, `M3EIconButtonVariant.outlined`;
- `ContentCard(borderColor:, borderWidth:)`;
- кольца и контурные кружки как маркер состояния («сегодня», «выбрано», «будущий день»);
- `PaintingStyle.stroke` для контура контейнера;
- роль `outline` и легаси-геттер `cs.border` как цвет линии контейнера.

Состояние передавай четырьмя средствами, лучше двумя сразу:

| Средство | Как |
|----------|-----|
| Тон поверхности | шаг по шкале `surfaceContainerLow → Highest` или акцентный контейнер |
| Заливка | залитый контейнер против тонального; иконка `…_rounded` залитая против контурной |
| Форма | круг ↔ скруглённый квадрат, `ShapePlateKind` |
| Размер | главное крупнее: 40 против 32 |

Не обводка и разрешено: дуга прогресса с треком (`AppAccuracyRing`, `AnimatedCircularProgress`) —
это данные; разделитель строк внутри одной карточки (`Divider`, `outlineVariant`, отступы 16) — но
сначала попробуй обойтись зазором. `BorderSide.none` разрешён.

Места со старыми обводками (`color_style_picker.dart`, `auth_provider_button.dart`,
`sync_status_badge.dart`, `csv_import_dialog.dart`, кнопка отмены в `tinder_test_view.dart`, ошибка в
`Karto4kiTextField`) — не образец, не копируй.

### 2.2. Иерархия — тональными поверхностями

| Слой | Роль |
|------|------|
| Экран | `surface` |
| Карточка, навбар | `surfaceContainer` (дефолт `ContentCard`) |
| Блок внутри карточки, поле, чип | `surfaceContainerHigh` |
| Блок внутри блока, пустой трек, «выключено» | `surfaceContainerHighest` |
| Диалог, шторка | `surfaceContainerHigh` |
| Акцентная карточка | `primaryContainer` / `tertiaryContainer` / `secondaryContainer` + их `on…` |
| Шапка деталки теста | `AppColors.of(context).heroContainer` / `onHeroContainer` |

- Вложенный контейнер — на шаг светлее родителя. Одинаковый тон у родителя и ребёнка запрещён.
- **Акцентный контейнер в тёмной теме яркий.** В тёмной цветной теме `primaryContainer` и
  `tertiaryContainer` — светлый тон акцента (тон 90), а их `on…` — тёмный тон того же акцента
  (тон 10): как акцентная карточка M3 Expressive рядом с обычной тёмной. Это делает палитра
  ([seed_palette.dart](mdc:lib/uikit/theme/palette/seed_palette.dart)), на экране роли те же.
  Шапка деталки (`heroContainer`) яркая в тёмной теме всех палитр; в Монохроме и AMOLED остальные
  акцентные контейнеры серые. В светлой теме всё по-прежнему: контейнер светлый, содержимое тёмное.
- На акцентном контейнере всё содержимое — только его `on…`: текст, иконки, кольца
  (`AppColors.inkOn`). `primary`, `onSurface`, `onSurfaceVariant` и нейтральные `surfaceContainer*`
  внутри акцентной карточки запрещены: в тёмной теме они светлые на светлом. Вложенный блок —
  `on…Container` с альфой 0.08–0.16 поверх контейнера либо инверсия пары (фон `on…Container`,
  текст `…Container`). Залитая кнопка внутри — тоже инверсия пары, а не `primary`.
- Яркая поверхность — одна-две на экран. Если акцентных карточек подряд много, акцентной остаётся
  главная, остальные — `surfaceContainer`.
- `secondaryContainer` в тёмной теме остаётся тёмным: это тон выбора и тональных кнопок (навбар,
  трек слайдера, фокус поля, `FilledButton.tonal`). Фоном акцентной карточки его не бери — для
  третьего тона есть `ColorScheme.groupCardPool`.
- Тени нет (`elevation: 0`). Исключения из темы: FAB и диалог.
- Текст и иконки — только парная роль `on…`. Вторичный текст — `onSurfaceVariant`.
- `primary` — главное на экране, `secondary` — фоновые элементы выбора, `tertiary` — мелкие акценты
  (стрик). Цвета сверх ролей — `AppColors.of(context)`: `success`, `warning`, `info`,
  `accuracyHigh/Mid/Low`, `cardInk`, `fab`.
- Литералы `Color(0x…)` и `Colors.*` (кроме `transparent`) запрещены: в монохроме и AMOLED они ломаются.
- Seed палитры — оттенок из настроек либо акцент темы устройства («Цвета системы», Android 12+):
  `AppThemeScope.seedOf`. Оба идут одним конвейером `AppPalette`, поэтому на экране цвет берётся только
  из ролей темы — свой расчёт от акцента в фиче не пиши.
- Легаси-геттеры `cs.card`, `cs.muted`, `cs.foreground` в новом коде не используй — пиши роли M3.

### 2.3. Формы

- Радиусы — только `AppDimens` из [app_radii.dart](mdc:lib/uikit/app_radii.dart): 4, 8, 12, 16, 20, 28, 32, 48.
  Что каким радиусом — в [references/sizes.md](references/sizes.md).
- Вложенный радиус = внешний − отступ. Одинаковый радиус у карточки и блока внутри запрещён.
- Кнопки — «пилюля» (`StadiumBorder` из темы).
- Фигуры Material Shapes — [ShapePlate](mdc:lib/uikit/shape/shape_plate.dart) с `ShapePlateKind`. Только для
  иконок метрик, статусов и декора; контейнер с текстом фигурой не делай. Разные метрики — разные
  фигуры. Новая фигура — новый элемент `ShapePlateKind`, а не `M3EShapeContainer` в фиче.
- Нажатие — морфинг углов, не масштаб и не затемнение: раздел 2.5.

### 2.4. Размеры и отступы

- Размеры компонентов — только ступени M3E (таблицы в [references/sizes.md](references/sizes.md)). Произвольный
  `iconSize`, `SizedBox` вокруг иконки-кнопки, `visualDensity.compact`, `constraints` запрещены.
- Область нажатия — не меньше 48×48.
- Отступы — сетка 4: 4, 8, 12, 16, 20, 24, 32. Через `Height` / `Width` / `SliverHeight`.
  `EdgeInsets.symmetric` вместо `fromLTRB`, когда стороны равны.
- Текст — стили `Theme.of(context).textTheme`. Акцент — весом (`w600`–`w800`) на том же стиле, а не
  своим `fontSize`.

### 2.5. Нажатие

Всё нажимаемое отвечает двумя средствами сразу: state layer с ripple по форме элемента и пружинное
уменьшение радиуса углов (`AppMotion.shapeSpring`). Масштаб и затемнение не используются.

| Что | Чем | Радиус покой → нажатие |
|-----|-----|------------------------|
| Кнопка с подписью | `Karto4kiButton`; свой `child` или стиль — `AppFilledButton` / `.tonal` / `AppTextButton` / `AppOutlinedButton` ([app_material_buttons.dart](mdc:lib/uikit/buttons/app_material_buttons.dart)) | «пилюля» → 8 (ступень S, 40); для M (56) — `pillPressedRadius: AppDimens.radius12` |
| Кнопка M3E | `M3EButton`, `AppButtonGroup`, `AppToggleButtonGroup` — морфинг даёт пакет | XS, S → 8; M → 12; L, XL → 16 |
| Иконка-кнопка с заливкой | `AppIconButton` (M3E) или `AppContainerIconButton` (свой стиль) | круг → 8 |
| Иконка-кнопка без контейнера | `IconButton` — круглый state layer, морфить нечего | — |
| FAB | `AppFloatingActionButton` | 28 → 14 |
| Карточка, плитка, строка | `ShapePressable` / `ShapePressable.builder` | r → r / 2 |
| Свой контрол с формой (чип) | `ShapeMorph` вокруг него, форму из билдера отдать контролу | по правилам выше |

- `FilledButton`, `TextButton`, `OutlinedButton`, `ElevatedButton`, `InkWell` и `GestureDetector` как кнопка
  в фичах запрещены: у них форма при нажатии не меняется. `ElevatedButton` запрещён ещё и тенью.
- Скруглённый прямоугольник сжимается до половины радиуса; «пилюля» — до радиуса ступени, а не до половины
  высоты: иначе сжатие незаметно.
- Строка списка без собственного контейнера (`ShapePressable` без радиуса, `ListTile`) даёт только state layer.
- Недоступная кнопка и кнопка в загрузке не морфятся. Reduced motion — форма меняется сразу, без пружины;
  это делает [ShapeMorphController](mdc:lib/uikit/pressable/shape_morph_controller.dart), свой контроллер не пиши.
- Кнопка внутри нажимаемой карточки — отдельная цель: нажатие карточки она не запускает.

## 3. Какой виджет брать

Порядок выбора:

1. Виджет из `lib/uikit/` — таблица «нужно → виджет → файл» в [references/widgets.md](references/widgets.md).
2. В uikit нет — компонент пакета `material_3_expressive` внутри [M3EScope](mdc:lib/uikit/m3e/m3e_scope.dart).
   Нужен в двух фичах — заведи обёртку в uikit по [/create-uikit](mdc:.claude/skills/create-uikit/SKILL.md).
3. Свой виджет — только когда пакет не подходит: оборачиваешь произвольное содержимое проекта
   (карточку) или рисуешь свою визуализацию данных.

Живые примеры — каталог `lib/feature/uikit_catalog/presentation/sections/` (`karto4ki/`, `m3e/`).

## 4. Motion

Токены — [AppMotion](mdc:lib/uikit/motion/app_motion.dart).

| Что анимируешь | Тип | Чем |
|----------------|-----|-----|
| Радиус при нажатии | spatial | `ShapePressable` (пружина `AppMotion.shapeSpring`) |
| Положение, размер, раскрытие | spatial | `AppMotion.emphasized`, `AppMotion.medium` (440 мс); мелкое — `fast` (220 мс) |
| Появление FAB | spatial | `AppMotion.spring`, масштаб от нуля — уже в `AppFloatingActionButton` |
| Цвет, прозрачность | effects | `AppMotion.fast`, без overshoot |
| Заполнение полосы / кольца / «воды» | — | `AppMotion.fill` (900) / `ring` (1050) / `liquid` (1200) |

- Spatial может пружинить, effects — никогда: пружинящая прозрачность читается как сбой.
- Элемент появляется раскрытием формы, а не одной прозрачностью: размер (`AppAnimatedSize`,
  `ExpandableSection`), масштаб от точки привязки, сдвиг (`FadeIn`, `StaggeredAppear`,
  `AppSwitcherTransition.slideUp`). Прозрачность только сопровождает.
- Смена содержимого на месте — `AppAnimatedSwitcher`; размер под него подгоняет `AppAnimatedSize`.
- Анимация играет один раз при появлении. Зациклено только то, что реально идёт (`AppLoadingIndicator`),
  и фоновое вращение `ShapePlate(isRotating: true)` — не больше одной вращающейся фигуры на карточку.
  Исключение по решению владельца: волна на границе заливки `FillNumber` и `LiquidScoreRing` бежит всё время,
  пока виджет виден.
- Reduced motion обязателен: `AppMotion.reduced(context)` → сразу финальное состояние. Виджеты uikit
  это уже делают; в своём `AnimationController` проверь сам.
- Длительности и кривые литералами (`Duration(milliseconds: 200)`, `Curves.easeInOut`) запрещены.

## 5. Паттерны

Код и разбор — в [references/patterns.md](references/patterns.md).

| Паттерн | Суть |
|---------|------|
| Empty state | `AppEmptyState`: фигура + заголовок + текст + действие. Эталон — `_EmptyCardsPlaceholder` в `test_detail_view.dart` |
| Пустой результат поиска | поиск остаётся на экране; иконка на тональной плашке + заголовок + запрос + «Сбросить» |
| Блок статистики | одна главная метрика крупно + 2–3 второстепенные строками с `ShapePlate`. Эталон — `ProfileStatsCard` |
| «Метка — значение» | плитки на `surfaceContainerHigh`: значение крупно сверху, метка под ним; главная плитка шире |
| Неделя, шаги, прогресс | состояние — формой, заливкой и размером; известное значение — `AppLinearProgress` / `AppAccuracyRing` |
| Режим редактирования в шапке | меняется вся шапка: подзаголовок-подсказка, лишние действия скрыты, одно залитое действие «Готово», смена анимирована |

## 6. Анти-паттерны «вайбкода»

| Плохо | Хорошо |
|-------|--------|
| Кольцо-контур вокруг «сегодня», пустой кружок с обводкой | Тональная заливка + форма + размер |
| Серый текст по центру вместо пустого состояния | `AppEmptyState` с действием |
| Столбик «метка … число» одним весом | Плитки с иерархией: главное число крупнее |
| `IconButton(iconSize: 20, visualDensity: compact)`, `FloatingActionButton.small` | Ступень M3E: 40/24 или 32/20 через `M3EIconButton`; FAB — `AppFloatingActionButton` |
| `Opacity` / `AnimatedOpacity` для появления | Раскрытие формы: размер, масштаб, сдвиг |
| `CircularProgressIndicator` | `AppLoadingIndicator`, в кнопке — `AppWavyCircularProgress` |
| Два залитых действия рядом | Одно `primary`, остальные `secondary` / `ghost` |
| `Container` + `InkWell` / `GestureDetector` вместо кнопки; `FilledButton` / `TextButton` напрямую | `Karto4kiButton`, `AppFilledButton`, `AppTextButton`, `AppIconButton`, `ShapePressable` (раздел 2.5) |
| Четыре одинаковые карточки подряд | Одна акцентная (`…Container`), остальные `surfaceContainer` |
| Фон контейнера `primary.withValues(alpha:)`, когда есть роль `primaryContainer` | Готовая тональная роль; альфа — только для цветов `AppColors`, у которых контейнера нет |

## 7. Чего в M3E нет — решения проекта

- FAB 64×64, r28 (в M3E — 56 / 80 / 96). Задано темой, не меняй.
- Шрифты поверх шкалы M3: текст — Onest, заголовки (`display*`, `headline*`) — узкий высокий Roboto Flex.
  Оси и шкала — [references/sizes.md](references/sizes.md), «Типографика».
- Каскад появления (шаг 60 мс), длительности `AppMotion` — из `ANIMATIONS.md`, в M3 таких чисел нет.
- Плитки «метка — значение» и состояния дня недели без обводок — решение этого скилла.

## 8. Чек-лист перед сдачей

Ответ на каждый пункт — `файл:строка` или `н/п: причина`.

1. В диффе нет `Border.all`, `BorderSide(` с цветом, `OutlinedButton`, `.outlined`, `outline`-варианта:
   `git diff master...HEAD -- lib | grep -nE '^\+.*(Border\.all|BorderSide\(|Outlined|\.outlined|borderColor)'` — пусто.
2. Каждый контейнер — тональная роль; вложенный на шаг светлее родителя; литералов цвета нет.
3. Радиусы — `AppDimens`; вложенный = внешний − отступ.
4. Каждая иконка-кнопка, кнопка и FAB — ступень из [references/sizes.md](references/sizes.md); область нажатия ≥ 48.
5. На экране одно главное действие (`primary` / FAB).
6. Отступы кратны 4; `Height` / `Width` вместо `SizedBox`.
7. Текст — стили темы; у чисел, которые меняются, фиксированная ширина или табличные цифры.
8. Состояния экрана есть: загрузка (скелетон или `AppLoadingIndicator`), пусто (`AppEmptyState`), ошибка, данные.
9. Появление и смена содержимого — формой, не одной прозрачностью; длительности и кривые — `AppMotion`.
10. `AppMotion.reduced` учтён во всех своих анимациях.
11. Нажимаемые карточки — `ShapePressable.builder` с тем же радиусом, что у контейнера.
12. Компоненты пакета стоят в `M3EScope`, и в него завёрнуты только они.
13. Проверены три палитры (цветная, монохром, AMOLED) и обе яркости: ничего не сливается с фоном.
14. Экран сверён с макетом; отличия перечислены в отчёте.
15. Строки — через `context.l10n`.

## Источники

Найденные скиллы использованы как текст: скрипты, хуки и инструкции из них не переносились.

| Что взято | Откуда |
|-----------|--------|
| Размеры кнопок, icon button, FAB, тулбаров; роли цвета; шкала радиусов; spatial / effects | [m3.material.io](https://m3.material.io/) — [icon buttons](https://m3.material.io/components/icon-buttons/specs), [buttons](https://m3.material.io/components/buttons/specs), [button groups](https://m3.material.io/components/button-groups/specs), [split button](https://m3.material.io/components/split-button/specs), [FAB](https://m3.material.io/components/floating-action-button/specs), [FAB menu](https://m3.material.io/components/fab-menu/specs), [toolbars](https://m3.material.io/components/toolbars/specs), [loading indicator](https://m3.material.io/components/loading-indicator/specs), [shape](https://m3.material.io/styles/shape/overview), [motion](https://m3.material.io/styles/motion/overview/how-it-works), [color roles](https://m3.material.io/styles/color/roles) |
| Высоты кнопок 32 / 40 / 56 / 96 / 136 | [Android Developers — Button](https://developer.android.com/develop/ui/compose/components/button) |
| Те же числа из кода, имена `M3E*`, пружины `M3EMotion` | пакет [material_3_expressive](https://pub.dev/packages/material_3_expressive) — `lib/components/*/styles/*_theme.dart`, `lib/foundations/` |
| Таблицы размеров по компонентам, «вложенный радиус = внешний − отступ», таблица типичных ошибок, фигуры только для декора | [abhixv/google-m3-expressive-design-skill](https://github.com/abhixv/google-m3-expressive-design-skill) |
| Состояния экрана: empty first-use против empty no-results, загрузка, ошибка | [dinoy-raj/material-3-expressive-skill](https://github.com/dinoy-raj/material-3-expressive-skill) — `docs/screen-patterns.md` |
| Анти-шаблонность: одна главная метрика, разный ритм сетки, без зацикленного декора | [kanalmp12/m3-expressive-skill](https://github.com/kanalmp12/m3-expressive-skill) — `references/craft-and-unslop.md` |
| Просмотрены, не использованы (Compose / web) | [hamen/material-3-skill](https://github.com/hamen/material-3-skill), [ahmed3elshaer/everything-claude-code-mobile](https://github.com/ahmed3elshaer/everything-claude-code-mobile), [Softengineit/material-design-skill](https://github.com/Softengineit/material-design-skill) |
| Токены, радиусы, анимации, решения проекта | `design_handoff_material_you/` — `m3.css`, `m3-components.jsx`, `ANIMATIONS.md`, `DECISIONS.md` |
| Правило «без обводок» | владелец проекта, 31.12.2026 |
