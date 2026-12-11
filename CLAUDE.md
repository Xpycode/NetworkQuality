# NetworkQuality

Native macOS app for comprehensive network performance testing and diagnostics —
speed tests across Apple/Cloudflare/M-Lab, bufferbloat grading, connection info,
ping/traceroute/DNS tools. Privacy-first: no accounts, no telemetry, local data only.

**Repo/git:** https://github.com/Xpycode/NetworkQuality.git (HTTPS via `gh`, account Xpycode)
> `.git` does not survive Syncthing — on a fresh Mac run the `git-bootstrap` skill
> (init → fetch → `reset --mixed origin/main` → verify) before any edit or commit.

## Tech Stack
- Swift 5.0, SwiftUI, macOS 14.0+
- Apple `networkQuality` CLI integration; Cloudflare + M-Lab NDT7 APIs
- Xcode project at `01_Project/NetworkQuality.xcodeproj` (tracked in git, no xcodegen)
- Version lives only in the pbxproj (`GENERATE_INFOPLIST_FILE = YES`); build number
  convention: `1.1.0 → 1100`

## Key Decisions (full log: docs/decisions.md)
- App Shell Standard (dark theme, HSplitView, FCP toolbar buttons); accent stays Apple blue
- Export privacy at the Codable level — identifying network fields never serialize
- Bufferbloat grade keyed on absolute added latency (ms), Waveform/DSLReports scale
- Network info read natively (`getifaddrs` + `SCDynamicStore`), no subprocesses

## State
Current position, blockers, and progress: `docs/PROJECT_STATE.md`
(Directions Index for house docs: `~/.claude/CLAUDE.md`)


<!-- DIRECTIONS-PROJECT:START -->
## Shared Directions workflow

- **Local master:** `/Users/sim/ProgrammingProjects/0-DIRECTIONS/__DIRECTIONS`.
- For Directions commands, use the installed Directions skill in Codex or read the master's
  `commands/<name>.md` completely. Slashless forms work too. Approved-plan continuation uses
  `commands/execute.md`; status alone does not authorize execution.
- Resolve shared `reference/...` from that master. Read universal guidance there on demand;
  use the relevant host global template's routing section if global guidance is unavailable.
  Report a missing master instead of using copied universal guides.
- This section supersedes older generic Directions workflow, copied-guide loading, automatic
  app-control and PR-ceremony instructions in this file. Preserve project-specific architecture,
  build commands, security constraints and product requirements above.
- Retained numbered guides in `docs/` are legacy references, not workflow authority. Preserve
  their project-specific additions; consult them only for relevant historical/project evidence.
- Preserve existing state, selected plans, open gates and session history. Legacy task/state
  reconciliation is separate work; never mark a manual gate complete from an old checkbox.
- Before builds/tests, read the master's `34_testing.md` and inspect startup effects. Desktop/app
  control requires explicit user permission; older automatic quit/launch instructions do not grant it.
  Give full absolute paths for user-operated file/app steps. Preserve dirty work and user limits.
<!-- DIRECTIONS-PROJECT:END -->
