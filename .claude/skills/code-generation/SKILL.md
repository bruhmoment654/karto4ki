---
name: code-generation
description: Execute code generation for created source files. Handles build_runner (freezed, json_serializable, retrofit, auto_route, theme_tailor, flutter_gen, drift), localization and pigeon. Use after creating or modifying source files that require code generation.
---

# Code Generation Skill

## When to Use

After creating or modifying source files that contain `part` directives for generated files
(`.g.dart`, `.freezed.dart`, `.gr.dart`, `.tailor.dart`), Drift tables or DAOs, localization `.arb`
files in `lib/l10n/`, or pigeon definitions in `pigeons/`.

Generated files are tracked in git. A fresh worktree does not need generation until you change a source.

## Prerequisites

- All source files are saved with correct annotations and `part` directives
- No syntax errors in source files
- Dependencies are fetched: `fvm flutter pub get`

## Execution

The project is a single package (`quizzerg`); every command runs from the project root.

### 1. Run Generation

**build_runner** — always for the whole project. It takes about 15 seconds.

```bash
fvm dart run build_runner build
```

Do NOT pass `--build-filter`: in a worktree without a build cache a filtered run deletes every
generated file outside the filter. If `git status --short lib` shows deleted `*.g.dart` or
`*.freezed.dart` files, run the full build again — it restores them byte for byte.

`--delete-conflicting-outputs` was removed from `build_runner` and is ignored; do not add it.

**Localization only** — after modifying `lib/l10n/app_en.arb` or `lib/l10n/app_ru.arb`:

```bash
fvm flutter gen-l10n
```

**Pigeon** — after modifying `pigeons/google_auth.dart`:

```bash
fvm dart run pigeon --input pigeons/google_auth.dart
```

Do not use `make codegen`: it formats the whole project afterwards and fills the diff with unrelated lines.

### 2. Verify Results

- Check expected generated files exist and are non-empty
- Review command output for errors
- `git status --short lib`: only outputs of the sources you changed are modified. A clean tree
  regenerates with no diff, so unrelated generated files in the diff are a defect to report, not to commit.

### 3. Handle Failures

**CRITICAL: NEVER modify generated files directly.**

If generation fails:
1. Fix syntax/annotation errors in **source files only**
2. Delete problematic generated file if corrupted
3. Re-run generation

For verbose output: add `--verbose` to the `build_runner` command.

## Output

```markdown
### Code Generation Results

**Command:** {executed command}

| Source File | Generated File | Status |
|-------------|----------------|--------|
| path/to/source.dart | path/to/source.g.dart | SUCCESS |

**Issues:** {any warnings or errors, or "None"}
**Final status:** SUCCESS / FAILED
```
