# Паттерны и анти-паттерны

Примеры сокращены до сути. Импорты, `const` и локализация — по правилам проекта.

## 1. Empty state

Пустой экран — приглашение к действию, а не сообщение об ошибке.

Состав [AppEmptyState](mdc:lib/uikit/empty_state/app_empty_state.dart): морфящаяся фигура 112 на `primaryContainer` →
отступ 28 → заголовок `headlineSmall` w600 → отступ 8 → текст `bodyLarge`, `onSurfaceVariant`, не шире 300 →
отступ 28 → залитая кнопка и необязательная текстовая под ней. Эталон — `_EmptyCardsPlaceholder` в
`lib/feature/test_detail/presentation/test_detail_view.dart`.

- Заголовок говорит, что здесь будет («Пока нет карточек»). Текст — одно предложение, как это получить.
- Действие обязательно. Создавать на этом экране нечего — действие ведёт туда, где данные появляются
  (статистика пуста → «К группам»).
- Шапка и навигация остаются на месте.

```dart
// ❌ Серый текст по центру.
Center(
  child: Text(
    l10n.questionStatsEmptyMessage,
    style: textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
  ),
)
```

```dart
// ✅ Фигура, заголовок, пояснение, действие.
AppEmptyState(
  title: l10n.questionStatsEmptyTitle,
  message: l10n.questionStatsEmptyMessage,
  primaryLabel: l10n.questionStatsEmptyAction,
  primaryIcon: Icons.play_arrow_rounded,
  onPrimaryPressed: viewModel.onStartStudyPressed,
)
```

### Пустой результат поиска

Это другое состояние: данные есть, фильтр ничего не нашёл. Поле поиска остаётся на экране. Вместо
праздничной фигуры — обычная иконка на тональной плашке; в тексте — сам запрос; действие сбрасывает поиск.
Макет — `screens-stats.jsx`, ветка `results.length === 0`.

```dart
// ✅
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    ShapePlate(
      kind: ShapePlateKind.circle,
      size: 72,
      color: cs.surfaceContainerHigh,
      child: Icon(Icons.search_off_rounded, size: 32, color: cs.onSurfaceVariant),
    ),
    const Height(16),
    Text(l10n.questionStatsSearchEmptyTitle, style: textTheme.titleMedium),
    const Height(4),
    Text(
      l10n.questionStatsSearchEmptyMessage(query),
      textAlign: TextAlign.center,
      style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
    ),
    const Height(16),
    Karto4kiButton(
      label: l10n.questionStatsSearchReset,
      variant: Karto4kiButtonVariant.ghost,
      onPressed: viewModel.onSearchCleared,
    ),
  ],
)
```

## 2. Блок статистики

Одна метрика главная, остальные второстепенные. Эталон —
`lib/feature/profile/presentation/widget/profile_stats_card.dart`.

| Часть | Как |
|-------|-----|
| Контейнер | `ContentCard(type: ContentCardType.large)`, r28, отступ 20; нажимаемый — в `ShapePressable.builder` |
| Шапка блока | иконка 22 `primary` + `titleMedium` + «Подробнее» `labelLarge` `primary` + шеврон 20 |
| Главная метрика | `AnimatedCircularProgress` 132, толщина 10; число `CountUpText` w800 в цвет дуги; под ним `labelMedium` и `bodySmall` |
| Второстепенная | `ShapePlate` 40 с иконкой 18 → название `labelLarge` w600 + «n/всего» `bodySmall` → процент `titleMedium` w800, ширина фиксирована |
| Появление | кольцо и числа с задержками 140 / 340 / 460 мс |

- У каждой метрики своя фигура `ShapePlateKind` и свой цвет: `success`, `primary`, `warning`.
- Число без знаменателя или подписи не показывай: «71 %» → «Изучено · 142/200».
- Три одинаковых кольца в ряд — это равный вес, главного нет. Так не делай, даже если так в макете.

## 3. Строки «метка — значение»

Столбик «серая метка слева — жирное число справа» читается как таблица из отладки: все строки одного
веса, глазу не за что зацепиться.

```dart
// ❌ Таблица без иерархии.
Row(
  children: [
    Expanded(child: Text(label, style: textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
    Text(value, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
  ],
)
```

Правило по количеству значений:

| Значений | Раскладка |
|----------|-----------|
| 1 | Главное число блока: `headlineMedium` w800 + подпись |
| 2–3 | Ряд плиток равной ширины |
| 4–6 | Сетка в 2 колонки; главная плитка — на всю ширину первой строкой |
| Больше 6, или значение — текст | Список строк: иконка 24 + метка `bodyLarge` + значение `titleMedium` w700 справа; строки — отдельные сегменты с зазором 2 |

Плитка:

| Что | Значение |
|-----|----------|
| Фон | `surfaceContainerHigh` внутри карточки `surfaceContainer`; главная — `primaryContainer` (в тёмной теме она яркая, содержимое — только `onPrimaryContainer`) |
| Радиус | 20 при отступе карточки 8; 12 при отступе 16 |
| Отступ | 16 |
| Значение | `titleLarge` w700; у главной — `headlineMedium` w800; цвет `onSurface` или `on…Container` |
| Метка | `labelMedium`, `onSurfaceVariant`, под значением, до 2 строк |
| Иконка | необязательная, 20, над значением, цвет метки |
| Зазор между плитками | 8 |

```dart
// ✅ Плитка: значение крупно, метка под ним.
class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final bool isPrimary;

  const _StatTile({required this.value, required this.label, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = isPrimary ? cs.onPrimaryContainer : cs.onSurface;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isPrimary ? cs.primaryContainer : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: (isPrimary ? textTheme.headlineMedium : textTheme.titleLarge)?.copyWith(
                fontWeight: isPrimary ? FontWeight.w800 : FontWeight.w700,
                color: foreground,
              ),
            ),
            const Height(2),
            Text(
              label,
              maxLines: 2,
              style: textTheme.labelMedium?.copyWith(
                color: isPrimary ? foreground : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

Карточка с плитками получает отступ 8, а не 20–24: иначе вложенный радиус не сойдётся.

## 4. Неделя, шаги, прогресс

Состояние элемента читается без цвета: по форме, заливке и размеру. Обводки нет.

Дни недели стрика (огонёк остаётся — решение владельца):

| Состояние | Форма и размер | Фон | Содержимое |
|-----------|----------------|-----|------------|
| День пройден | `cookie7Sided`, 32 | `tertiary` | огонёк 18, `onTertiary` |
| Сегодня пройден | `softBurst`, 40, вращается | `tertiary` | огонёк 20, `onTertiary` |
| Сегодня ещё не пройден | `cookie7Sided`, 40 | `tertiaryContainer` | контурный огонёк 20, `onTertiaryContainer` |
| День пропущен | `circle`, 32 | `surfaceContainerHighest` | черта 16, `onSurfaceVariant` |
| День впереди | `circle`, 24 | `surfaceContainerHigh` | пусто |

```dart
// ❌ Кольцо как маркер «сегодня».
Container(
  width: 40,
  height: 40,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    border: Border.all(color: cs.tertiary, width: 2),
  ),
  child: Icon(Icons.local_fire_department_outlined, color: cs.tertiary),
)
```

```dart
// ✅ Тональная заливка, та же форма, что у пройденного дня, крупнее остальных.
ShapePlate(
  kind: ShapePlateKind.cookie7Sided,
  size: 40,
  color: cs.tertiaryContainer,
  child: Icon(
    Icons.local_fire_department_outlined,
    size: 20,
    color: cs.onTertiaryContainer,
  ),
)
```

Подпись под элементом: обычный день — `labelSmall` w500 `onSurfaceVariant`; сегодня — w800 `onSurface`.

Прогресс с известным значением:

- доля от целого в карточке — `AppAccuracyRing` (48 / 64 / 88) или `WaveFillBar`;
- длинная операция — `AppLinearProgress(value: …)`;
- трек — тональный: `surfaceContainerHigh` или цвет дуги с прозрачностью 18 %, как в `AppAccuracyRing`;
- шаги «2 из 5» — ряд сегментов: пройденные `primary`, текущий шире, оставшиеся `surfaceContainerHighest`.

## 5. Режим редактирования в шапке

Режим — состояние всей шапки, а не одна подменённая иконка.

1. Подзаголовок шапки заменяется подсказкой режима («Перетащите, чтобы изменить порядок»).
2. Действия, не относящиеся к режиму (синхронизация, настройки), скрыты.
3. Остаётся одно действие «Готово» — единственный залитый элемент шапки:
   `M3EIconButton(variant: filled, size: sm, width: wide)` — 52×40, иконка 24, либо
   `M3EButton(size: xs)` с иконкой и подписью, если в шапке есть место.
4. Вход в режим — `M3EIconButton(variant: standard, size: sm)`, 40×40.
5. Смена действий анимирована формой: `AppAnimatedSwitcher` внутри `AppAnimatedSize`, чтобы ширина
   доезжала, а не прыгала. Мгновенная подмена запрещена.
6. Системный «назад» отменяет режим (`PopScope`).
7. Шапка зависит от состояния блока — выноси действия в отдельный виджет с `StateStreamableBuilder`.

```dart
// ❌ Мгновенная подмена двух разных кнопок Flutter.
isReordering
    ? IconButton.filled(onPressed: onDone, icon: const Icon(Icons.check_rounded))
    : IconButton(onPressed: onSettings, icon: const Icon(Icons.tune_rounded))
```

```dart
// ✅ Одна точка смены, размер доезжает, выделение — заливкой и шириной.
AppAnimatedSize(
  alignment: Alignment.centerRight,
  child: AppAnimatedSwitcher(
    child: M3EScope(
      key: ValueKey(isReordering),
      child: isReordering
          ? M3EIconButton(
              icon: const Icon(Icons.check_rounded),
              variant: M3EIconButtonVariant.filled,
              width: M3EIconButtonWidth.wide,
              tooltip: l10n.commonReorderDone,
              onPressed: onDone,
            )
          : M3EIconButton(
              icon: const Icon(Icons.tune_rounded),
              tooltip: l10n.groupDetailSettingsButton,
              onPressed: onSettings,
            ),
    ),
  ),
)
```

Действие «Готово» нужно двум экранам (список групп, деталка группы) — это один виджет в
`lib/uikit/appbar/`, а не две копии в фичах.

## 6. Иконка-кнопка произвольного размера

```dart
// ❌ Размеры «на глаз»: контейнер 36, иконка 20, сжатая область нажатия.
IconButton(
  icon: Icon(Icons.arrow_upward, size: 20),
  visualDensity: VisualDensity.compact,
  style: IconButton.styleFrom(backgroundColor: cs.surfaceContainerHigh),
  onPressed: onPressed,
)
```

```dart
// ✅ Ступень XS: контейнер 32, иконка 20, область нажатия 48 — всё даёт компонент.
M3EScope(
  child: M3EIconButton(
    icon: const Icon(Icons.arrow_upward_rounded),
    variant: M3EIconButtonVariant.tonal,
    size: M3EIconButtonSize.xs,
    tooltip: l10n.questionStatsSortOrder,
    onPressed: onPressed,
  ),
)
```

Иконка-кнопка без `tooltip` запрещена: это её подпись для экранного диктора.

## 7. Появление через прозрачность

```dart
// ❌ Кнопка просто проявляется.
Opacity(opacity: progress, child: _ActionButton(...))
```

```dart
// ✅ Кнопка раскрывается из края вместе с жестом: растёт ширина, форма остаётся целой.
Align(
  alignment: Alignment.centerRight,
  child: SizedBox(
    width: _actionWidth * progress.clamp(0, 1),
    child: _ActionButton(...),
  ),
)
```

- Раскрытие привязано к точке, из которой элемент появляется: край карточки, FAB, место нажатия.
- Прозрачность допустима как сопровождение в первой трети движения, но не как единственный эффект.
- Смена «скелетон → данные» — `AppAnimatedSwitcher(transition: AppSwitcherTransition.fadeOutBehind)`:
  данные сами появляются каскадом, это не «голая» прозрачность.

## 8. Обводка вместо тона

```dart
// ❌
ContentCard(borderColor: cs.outlineVariant, borderWidth: 1, child: child)
Karto4kiButton(label: label, variant: Karto4kiButtonVariant.outline, onPressed: onPressed)
```

```dart
// ✅
ContentCard(backgroundColor: cs.surfaceContainerHigh, child: child)
Karto4kiButton(label: label, variant: Karto4kiButtonVariant.secondary, onPressed: onPressed)
```

Выбранный элемент в наборе (цвет, стиль, вариант): не кольцо вокруг, а смена формы (круг → скруглённый
квадрат), размер и залитая галочка внутри.
