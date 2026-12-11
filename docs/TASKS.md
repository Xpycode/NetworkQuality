# Tasks

> **Persistent task tracker.** Lives in `docs/`. Progress syncs to PROJECT_STATE.md.

## Active plan

[Release fixes](IMPLEMENTATION_PLAN.md) — SHIP-01 through SHIP-11 own accepted fixes, v1.1.1 packaging/update evidence and remaining release gates. 9/11 complete; SHIP-07/11 await manual acceptance/publication disposition.

## Backlog

- [ ] **v1.1.0 website/release copy — manual upgrade from v1.0.2:** At publication, explain: “Using NetworkQuality 1.0.2 or earlier? Download the DMG and replace the app in Applications. Version 1.1.0 introduces automatic updates for future releases.” User requested this website note on December 11, 2026. Coordinate with publication; do not imply the old app has a Check for Updates menu. Website not changed yet.

- [ ] **v1.2 — Settings behavior:** defaultInterface, defaultProtocol and autoRunOnLaunch are stored but never consumed. Confirm intended behavior and wire or remove them; Help does not advertise these preferences. Confirmed during ship fixes (2026-12-11).

- [x] **APP-01 — Appearance: toolbar trailing spacing.** Added 8 pt outer trailing inset. Fresh Debug build and Atlas screenshots verified Speed Test, Results and History at 900/860 pt widths, plus both unit buttons (2026-12-11). See session evidence.
<!-- Ideas and future work. Added by /interview, user input, or discovered during development. -->
<!-- Priority: top = highest, bottom = lowest -->

- [ ] **v1.2 — Optional refinement:** further cosmetic changes and broad structural refactors deferred beyond release requirements.

## Inbox

- v1.1.1 intake resolved: toolbar/scrolling fixes and default-hidden public IPs implemented and user-accepted; release package and real Sparkle update passed. Remaining gates belong to the active plan.


## Current Sprint
<!-- Active work. Populated by /plan or /execute. Keep focused (3-7 tasks). -->
<!-- When done: /log moves to tasks-archive.md -->

- [ ] [Task description]

---

## Progress Calculation

```
Sprint Progress = checked in Current Sprint / total in Current Sprint
Overall Progress = (archived count + checked) / (backlog + current + archived)
```

Archived task count is read from `tasks-archive.md` header.

## Workflow Integration

| Command | Action |
|---------|--------|
| `/interview` | Adds tasks to Backlog |
| `/plan` | Moves Backlog → Current Sprint |
| `/execute` | Checks off tasks as waves complete |
| `/log` | Archives checked tasks, updates PROJECT_STATE.md progress bar |
| `/status` | Reports progress from checkbox counts |

---
*Location: `docs/TASKS.md`. Parsed by Directions app.*
