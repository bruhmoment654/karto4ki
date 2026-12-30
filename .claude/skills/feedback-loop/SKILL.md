---
name: feedback-loop
description: Verification and quality assurance feedback loop. Runs auto-fix, static analysis, and iterates until all errors are resolved.
---

# Feedback Loop

Run automated fixes and static analysis iteratively until zero errors remain.

**Critical rule:** DO NOT STOP until all errors are resolved.

---

## Commands

Run from the project root. A fresh worktree needs `fvm flutter pub get` first.

| Action | Command |
|--------|---------|
| Autofix (scoped) | `fvm dart fix --apply <path>` |
| Analyze (scoped) | `fvm dart analyze <path>` |
| DCM lints (scoped) | `dcm analyze <path>` |
| Analyze whole project | `fvm dart analyze lib test` |

`<path>` is a file or folder relative to the project root, e.g. `lib/feature/sync/domain/service/sync_engine.dart`.

**Do NOT run:**
- `make format`, `make format-soft`, `make codegen`, or `dart format` on a folder or an existing file —
  existing code uses the old formatter style and the diff fills with unrelated lines.
  Format only files you created: `fvm dart format <new_file>`.
- `dcm fix` without reading its diff afterwards.
- bare `dart` / `flutter` without `fvm`.

`make` targets are not used: they fail in a worktree without `.env`
(see [makefile-usage](mdc:.cursor/rules/makefile-usage.mdc)).

---

## Workflow

For each target file (newly created or modified `*.dart` files):

```
REPEAT:
    1. fvm dart fix --apply <path/to/file.dart>
    2. fvm dart analyze <path/to/file.dart>
    3. dcm analyze <path/to/file.dart>
    4. IF errors persist after autofix → fix manually, then GOTO 1
    5. CONTINUE until zero errors and zero new warnings
```

Then run `fvm dart analyze lib test` once: a change can break callers outside the edited files.

The project baseline has a few `info` deprecation notices in files you did not touch — leave them.
Report the count before and after; your change must not add to it.

**Escalation:** If the same error persists after 3+ manual fix attempts, document as blocker.

---

## Output

```markdown
### Verification Results

**Files verified:** {count}
**Iterations:** {number}
**Project analyze:** {N issues before} → {N issues after}

| File | Iterations | Status |
|------|------------|--------|
| path/to/file.dart | 2 | PASSED |

**Manual fixes:** {list if any}
**Final status:** PASSED / BLOCKED
```

---

## Rules

- Always run autofix before analyze
- Try autofix again after manual changes
- Do not skip files or ignore warnings in files you changed
- Do not proceed with unresolved errors
- Review what autofix changed: `git diff <path>` must contain only lines related to your change
