# karto4ki

## Code Style

- Use `Height`, `SliverHeight` (and analogous `Width`) instead of `SizedBox` for spacing. Example: `const Height(16)` instead of `const SizedBox(height: 16)`, `const SliverHeight(8)` instead of `SliverToBoxAdapter(child: SizedBox(height: 8))`.

## Workflow

Порядок работы над задачей — [WORKFLOW.md](mdc:WORKFLOW.md): путь задачи, команды, проверки, отчёт.

- karto4ki — личный проект одного разработчика: CI, трекера задач и командного ревью нет. Проверки выполняются локально.
- Команды запускаются через `fvm` напрямую (таблица в WORKFLOW.md §3). Цели `make` падают в дереве без `.env`; `.env` не создавай.
- `dart format` — только для новых файлов. Существующие файлы и папки не форматируй: `make format`, `make format-soft`, `make codegen` не запускай.
- Спека нужна только для крупной фичи и для изменений модели данных, синхронизации, формата ответов, scoring. Для багов и мелких правок — без спеки.
- Тесты — минимальное покрытие по [testing](mdc:.cursor/rules/testing.mdc).
- Push, pull request и слияние в `master` — только по явной команде владельца.

### Баг: шаги

1. [/task-intake](mdc:.claude/skills/task-intake/SKILL.md) — шаги, факт, ожидание, причина, затронутое.
2. Исправление и регресс-тест, если он дешёвый.
3. [/feedback-loop](mdc:.claude/skills/feedback-loop/SKILL.md), `fvm dart analyze lib test`, `fvm flutter test`.
4. [/defect-selfcheck](mdc:.claude/skills/defect-selfcheck/SKILL.md), затем [/review-change](mdc:.claude/skills/review-change/SKILL.md).
5. Коммит по [commit-rules](mdc:.cursor/rules/commit-rules.mdc), отчёт по WORKFLOW.md §6.

## Rules Index

Правила лежат в `.cursor/rules/`. До кода определи тип задачи в «Task-Rule Routing» и прочитай названные правила.

| Rule | Description |
|------|-------------|
| [project-structure](mdc:.cursor/rules/project-structure.mdc) | Структура `lib/`: feature, core, uikit, persistence, network |
| [feature-structure](mdc:.cursor/rules/feature-structure.mdc) | Три слоя фичи: data, domain, presentation |
| [screen-structure](mdc:.cursor/rules/screen-structure.mdc) | Экран: Flow, Screen (ViewModel), View |
| [presentation-layer](mdc:.cursor/rules/presentation-layer.mdc) | Границы presentation: без data-слоя и `setState`, UI через `StateStreamableBuilder` |
| [dependency-injection](mdc:.cursor/rules/dependency-injection.mdc) | DI фичи |
| [bloc-pattern](mdc:.cursor/rules/bloc-pattern.mdc) | Создание Bloc |
| [bloc-event](mdc:.cursor/rules/bloc-event.mdc) | Event для Bloc |
| [bloc-state](mdc:.cursor/rules/bloc-state.mdc) | State для Bloc |
| [result](mdc:.cursor/rules/result.mdc) | `Result` и обработка ошибок репозиториев |
| [converter-creation](mdc:.cursor/rules/converter-creation.mdc) | Конвертеры DTO → Entity |
| [retrofit-api-generation](mdc:.cursor/rules/retrofit-api-generation.mdc) | API и DTO на retrofit |
| [persistence-storage](mdc:.cursor/rules/persistence-storage.mdc) | Локальное хранилище, `lib/persistence/` |
| [freezed](mdc:.cursor/rules/freezed.mdc) | Модели на freezed |
| [uikit-usage](mdc:.cursor/rules/uikit-usage.mdc) | Вёрстка экранов и виджетов на uikit |
| [widget-components](mdc:.cursor/rules/widget-components.mdc) | Декомпозиция виджетов |
| [implement-widget-master-rule](mdc:.cursor/rules/implement-widget-master-rule.mdc) | Реализация виджета по изображению и Figma |
| [localization-process](mdc:.cursor/rules/localization-process.mdc) | Добавление строк в ARB |
| [dart-code-style](mdc:.cursor/rules/dart-code-style.mdc) | Стиль Dart-кода |
| [imports](mdc:.cursor/rules/imports.mdc) | Импорты |
| [testing](mdc:.cursor/rules/testing.mdc) | Минимальное покрытие: где тест обязателен, регресс-тест на баг, приёмы |
| [after-generation](mdc:.cursor/rules/after-generation.mdc) | Проверка своих правок в Dart-файлах |
| [commit-rules](mdc:.cursor/rules/commit-rules.mdc) | Оформление коммитов |
| [git-add-files](mdc:.cursor/rules/git-add-files.mdc) | Добавление файлов в git по одному |
| [makefile-usage](mdc:.cursor/rules/makefile-usage.mdc) | Команды проекта через `fvm`, ограничения `make` |
| [fvm-usage](mdc:.cursor/rules/fvm-usage.mdc) | Flutter и Dart только через `fvm` |
| [cursor-rules](mdc:.cursor/rules/cursor-rules.mdc) | Как писать сами правила |

### Task-Rule Routing

| Задача | Что прочитать |
|--------|---------------|
| Любая задача | [WORKFLOW.md](mdc:WORKFLOW.md), [makefile-usage](mdc:.cursor/rules/makefile-usage.mdc) |
| Любой Dart-код | [dart-code-style](mdc:.cursor/rules/dart-code-style.mdc), [imports](mdc:.cursor/rules/imports.mdc), [after-generation](mdc:.cursor/rules/after-generation.mdc) |
| Исправление бага | [/task-intake](mdc:.claude/skills/task-intake/SKILL.md), [testing](mdc:.cursor/rules/testing.mdc), [/defect-selfcheck](mdc:.claude/skills/defect-selfcheck/SKILL.md) |
| Новая фича или экран | [feature-structure](mdc:.cursor/rules/feature-structure.mdc), [screen-structure](mdc:.cursor/rules/screen-structure.mdc), [presentation-layer](mdc:.cursor/rules/presentation-layer.mdc), [dependency-injection](mdc:.cursor/rules/dependency-injection.mdc), [bloc-pattern](mdc:.cursor/rules/bloc-pattern.mdc) |
| Bloc | [bloc-pattern](mdc:.cursor/rules/bloc-pattern.mdc), [bloc-event](mdc:.cursor/rules/bloc-event.mdc), [bloc-state](mdc:.cursor/rules/bloc-state.mdc), [result](mdc:.cursor/rules/result.mdc), [freezed](mdc:.cursor/rules/freezed.mdc) |
| UI и вёрстка | [/m3-expressive](mdc:.claude/skills/m3-expressive/SKILL.md), [uikit-usage](mdc:.cursor/rules/uikit-usage.mdc), [widget-components](mdc:.cursor/rules/widget-components.mdc), [presentation-layer](mdc:.cursor/rules/presentation-layer.mdc), [localization-process](mdc:.cursor/rules/localization-process.mdc) |
| API и DTO | [retrofit-api-generation](mdc:.cursor/rules/retrofit-api-generation.mdc), [converter-creation](mdc:.cursor/rules/converter-creation.mdc) |
| База, хранилище, миграции | [persistence-storage](mdc:.cursor/rules/persistence-storage.mdc), [testing](mdc:.cursor/rules/testing.mdc), [/spec](mdc:.claude/skills/spec/SKILL.md) |
| Синхронизация, scoring, формат ответов | [/spec](mdc:.claude/skills/spec/SKILL.md), [testing](mdc:.cursor/rules/testing.mdc), документы из «Reference Materials» |
| Тесты | [testing](mdc:.cursor/rules/testing.mdc) |
| Коммит | [commit-rules](mdc:.cursor/rules/commit-rules.mdc), [git-add-files](mdc:.cursor/rules/git-add-files.mdc) |

## Skills Index

Скиллы лежат в `.claude/skills/`. Используй их в приоритете для соответствующих задач.

### Флоу задачи
- [task-intake](mdc:.claude/skills/task-intake/SKILL.md) — приём задачи до кода: для бага шаги, факт, ожидание, причина; вердикт «БРАТЬ / ЖДЁМ ОТВЕТА / РАЗБИТЬ».
- [spec](mdc:.claude/skills/spec/SKILL.md) — короткая спека `docs/specs/<имя>.md` для крупной фичи и изменений данных или синхронизации; реализация по ней и закрытие.
- [defect-selfcheck](mdc:.claude/skills/defect-selfcheck/SKILL.md) — самопроверка по классам дефектов перед коммитом: данные и миграции, синхронизация, гонки, тихие ошибки, аккуратность диффа.
- [review-change](mdc:.claude/skills/review-change/SKILL.md) — ревью своего диффа или ветки агента: шкала P0–P3, четыре прохода, вердикт.

### Кодогенерация и качество
- [code-generation](mdc:.claude/skills/code-generation/SKILL.md) — `build_runner` (freezed, json_serializable, retrofit, auto_route, theme_tailor, flutter_gen, drift), локализация, pigeon. Вызывай после правки файлов, требующих кодогенерации.
- [after-generation](mdc:.claude/skills/after-generation/SKILL.md) — кодогенерация, затем проверка качества для созданных и изменённых Dart-файлов.
- [feedback-loop](mdc:.claude/skills/feedback-loop/SKILL.md) — автофикс и статический анализ до нуля ошибок. Запускай после изменений кода.

### Создание сущностей
Скиллы этой и следующих двух групп пришли из шаблона монорепо. Их архитектурные указания действуют, а пути `apps/main/…`, `modules/…` и цели `make gen-*`, `make *-scope` читай как пути от корня `lib/` и команды из WORKFLOW.md §3.
- [create-api](mdc:.claude/skills/create-api/SKILL.md) — Retrofit API-интерфейсы и DTO с nullability и JSON-сериализацией.
- [create-storage](mdc:.claude/skills/create-storage/SKILL.md) — локальное хранилище (key-value/secure) или Drift/SQLite DAO с интерфейсами, DTO и DI.
- [create-uikit](mdc:.claude/skills/create-uikit/SKILL.md) — новый переиспользуемый компонент дизайн-системы в `lib/uikit/`.
- [create-golden-test](mdc:.claude/skills/create-golden-test/SKILL.md) — golden-тесты. Скилл описывает Alchemist, а в проекте `zoloto`: API бери из `.claude/ZOLOTO-SKILL.md`. Golden пишется только по [testing](mdc:.cursor/rules/testing.mdc).

### Локализация
- [extract-strings](mdc:.claude/skills/extract-strings/SKILL.md) — извлечение хардкод-строк из Dart-файла в ARB-ключи с заменой на `context.l10n`.
- [localize](mdc:.claude/skills/localize/SKILL.md) — добавление локализованных строк в ARB (`lib/l10n/`), затем `fvm flutter gen-l10n`.

### Дизайн
- [m3-expressive](mdc:.claude/skills/m3-expressive/SKILL.md) — вёрстка по Material 3 Expressive: без обводок, тональные поверхности, формы, размеры кнопок и icon button, выбор uikit-виджета или компонента пакета, motion, паттерны, анти-паттерны, чек-лист. Читать перед любой вёрсткой и правкой UI.
- [implement-design](mdc:.claude/skills/implement-design/SKILL.md) — перенос Figma-дизайнов в код с 1:1 fidelity (требует Figma MCP).

### Поддержка инфраструктуры
- [validate-ai-setup](mdc:.claude/skills/validate-ai-setup/SKILL.md) — проверка консистентности `.cursor/rules` и `.claude/skills`.
- [sync-review-rules](mdc:.claude/skills/sync-review-rules/SKILL.md) — регенерация `AI_CODE_REVIEW_RULES.md` из `.cursor/rules/*.mdc`. Файла в проекте нет: он нужен боту ревью MR, которого здесь нет.

### Из шаблона, в karto4ki не работают
- [mason-gen](mdc:.claude/skills/mason-gen/SKILL.md) — Mason-bricks; в репозитории нет ни bricks, ни `mason.yaml`.
- [create-pr](mdc:.claude/skills/create-pr/SKILL.md) — MR в GitLab с ключом JIRA; репозиторий на GitHub, трекера нет.
- [commit-submodule](mdc:.claude/skills/commit-submodule/SKILL.md) — работа с submodule; submodule в проекте нет.
- [validate-init-project-setup](mdc:.claude/skills/validate-init-project-setup/SKILL.md) — проверка `init_project.sh`; скрипта в проекте нет.

## Reference Materials

- [Zoloto — Golden Testing](.claude/ZOLOTO-SKILL.md) — full documentation for the `zoloto` library (API, examples, usage patterns)
- [Система множественных ответов](.claude/docs/answer_system.md) — парсинг, форматирование, хранение и импорт множественных вариантов ответа
- [Анализ статистики карточек](.claude/STATS-ANALYSIS-SKILL.md) — словарь колонок CSV-экспорта, формула score, рецепты pandas и sensitivity-анализа
- [Mixup research — multiplicative streak decay](.claude/MIXUP-RESEARCH-SKILL.md) — контекст и результаты исследования по перераспределению весов scoring (май 2026): почему сменили формулу, цифры, риски, что ещё не сделано
