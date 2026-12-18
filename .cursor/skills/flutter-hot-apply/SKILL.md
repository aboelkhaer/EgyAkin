---
name: flutter-hot-apply
description: >-
  After finishing Flutter/Dart code changes, hot reload or hot restart the
  running EgyAkin web app so the user sees updates without asking. Use at the
  end of every edit task that touches lib/, web/, assets, or pubspec — and
  whenever the user expects to see UI or logic updates in Chrome on port 7357.
---

# Flutter hot reload / hot restart after changes

Run this **after** you finish editing for the turn (or after a coherent batch of edits), before telling the user the work is done. Do not wait for the user to ask.

## 1. Classify the changes

| Need | When (any match → use that level) |
|------|-----------------------------------|
| **Hot reload** | Widget/build UI tweaks, styling, layout, copy, most method-body logic in existing classes |
| **Hot restart** | `main.dart` / `runApp`, `initState` wiring, global/static fields, enums, adding/removing fields used in const constructors, route table / `AppRoutes`, DI/`injection_container`, `MaterialApp` config |
| **Full relaunch** | `pubspec.yaml` deps, `web/index.html`, new assets not yet registered, platform/plugin changes, app not running or port dead |

If mixed, use the **stronger** action (relaunch > restart > reload).

## 2. Apply it

From the project root:

```bash
bash .cursor/skills/flutter-hot-apply/scripts/refresh.sh reload    # or restart | relaunch
```

- Default web port: **7357** (override with `FLUTTER_WEB_PORT`).
- Script kills/restarts with the project’s usual Chrome flags when needed.
- Prefer `reload` when unsure between reload and restart **only** if changes are clearly UI/build-only; otherwise `restart`.

## 3. Confirm

- Wait until `http://localhost:7357/` returns **200**.
- In the user reply, one short line is enough (e.g. “Hot reloaded on 7357” / “Hot restarted on 7357”).

## 4. Do not

- Skip this after Flutter UI/logic edits.
- Ask the user to press `r` / `R` themselves when the script can do it.
- Leave port 7357 down after a failed refresh — run `relaunch` once more or report the error.
