# Release Fixes — v1.1.0 Baseline / v1.1.1 Candidate

**Authorization:** 2026-12-11 user approved capturing ship findings and doing the fixes. No publication/push authorized.
**Progress:** 9/11 tasks complete; external gates: remaining signed-artifact acceptance (offline, exports, clean install/update), second LAN device, publication.

## Goal and acceptance
Resolve the captured ship findings without broad redesign. Exports must preserve privacy, report failures and remain retryable; release descriptions must match actual behavior; baseline Help/About, safe diagnostic logging and icon packaging must be verified. Release remains open until the existing PROJECT_STATE ship line passes.

## Execution schedule and ownership
Coordinator owns Xcode project wiring, diagnostic log, icon, all builds, Atlas, plan/state and Git. Fresh-context agents own disjoint task files. No user desktop control; helper-only visual checks. Preserve prior dirty entry points/docs and approved APP-01 padding. Historical IMPLEMENTATION-PLAN-V2.md is unrelated legacy material, unchanged.

### Wave 1 — independent fixes
- [x] **SHIP-01 — Export failure feedback and privacy** (complete)
  - Dependencies/external gates: none for implementation; Atlas native Save/Open panel limitations may gate full interaction acceptance.
  - Owner: export_fixes agent. ContentView, ShareableResultCardView, MultiServerShareCardView, PDFReportService, NetworkQualityViewModel, new export presenter and focused harness.
  - Success: safe actionable native errors for rendering/encoding/writing; silent cancellation; CSV/JSON privacy and valid column counts.
  - Validation: focused headless regressions, integrated build, Atlas error display.
- [x] **SHIP-02 — Accurate release documentation** (complete)
  - Dependencies: none; final review reconciles SHIP-01 behavior.
  - Owner: release_docs agent. README, CHANGELOG, appcast description only.
  - Success: v1.1.0 features and precise privacy/requests documented; public v1.0.2 download retained; signature/size placeholders remain pending real DMG.
  - Validation: source cross-check, XML parse, diff check.
- [x] **SHIP-03 — Help and citizenship baseline** (complete)
  - Dependencies: none. External gate: NetworkQuality feedback and donation registration must be verified before exposing those actions.
  - Owner: baseline agent. App entry, vendored shared packages and Help resources; coordinator integrates project.
  - Success: useful Help, shortcuts, version/build About; feedback/support enabled only with verified service configuration.
  - Validation: integrated build and Atlas menus/Help/About. Leave registration-dependent portion blocked if unavailable.
- [x] **SHIP-04 — Bounded privacy-safe diagnostic file and icon packaging** (complete)
  - Dependencies/external gates: none for source; older macOS fallback acceptance remains separate.
  - Owner: coordinator. New diagnostic logger, icon resource and project integration.
  - Success: bounded diagnostic file excludes network identifiers; existing icon artwork compiled as Icon Composer asset without redesign.
  - Validation: headless log checks; build icon assets; Atlas app icon/log inspection.

### Wave 2 — serial integration
- [x] **SHIP-05 — Integrate and verify fixes** (complete; Wave 2 verified 2026-12-11)
  - Dependencies: implemented SHIP-01 through SHIP-04; unfinished external registration does not block verifying independent parts.
  - Owner: coordinator; Xcode project, test/build output, screenshots.
  - Success: Debug/Release builds and affected focused checks pass; new UI verified in Atlas; fresh artifact preserved. Full release acceptance is separate.
  - Validation: xcodebuild with isolated /private/tmp/NetworkQuality-ship-fixes-build, headless harness, Atlas screenshots, git diff --check.

### Wave 3 — distribution and acceptance
- [x] **SHIP-06 — Final package and appcast** (complete: app/DMG notarized and stapled, local appcast signed; unpublished)
  - Owner: coordinator; release artifact/signature evidence. Read canonical release/security procedures before credentials/signing.
  - Success: final Developer ID signed/notarized/stapled DMG; exact length/EdDSA signature; fresh release screenshots. No publication until authorized.
  - Validation: signing/notary/staple receipts and final artifact identity.
- [ ] **SHIP-07 — Final acceptance** (in progress: 6/10 groups passed; operator/environment cases remain)
  - Owner: coordinator and external device/operator where required.
  - Success: clean installation, single/multi-server tests, cancellation/offline error recovery, ping/traceroute/DNS, two-device LAN test, history/relaunch, all four exports including privacy and failed-save feedback, update path. Keep real-provider/device checks unperformed until evidence exists.
  - Validation: finite case evidence from actual signed artifact. Debug evidence does not close these gates.

## Captured dispositions
- Bucket 1: packaging/update feed; export errors/privacy; documentation/screenshots; required baseline gaps.
- Required checks: final core-flow/device/install/update acceptance not run.
- Bucket 3: further visual refinement and structural refactors deferred to v1.2.

## Execution log
| Tasks | Assignment | Evidence | Commit/exception | Next |
|---|---|---|---|---|
| SHIP-01/02/03 | Fresh-context agents export_fixes/release_docs/baseline; coordinator integration | Inspection underway | No commit yet | Independent fixes |

## User pause — 2026-12-11
User requested opening the current build to investigate a suspected bug before release checks. Opened exact durable signed candidate on user desktop by explicit request; verified PID 97934, UID 501, executable under APP/ReleaseCandidates/2026-12-11-v1.1.0/NetworkQuality.app, version 1.1.0 (1100). Leave it running for user inspection. No other desktop interaction.

Source fixes, Debug/Release and universal Developer ID builds completed; focused export/log regressions passed, independent source review found no blockers. Atlas verified Help/About/icon, run/cancel commands, and exact production export alert via isolated harness; task-owned helper apps closed and cleanup empty. Detailed task completion recording is pending this user-directed bug review. Notarization submission was rejected by automatic approval review because explicit authorization for external disclosure to Apple is required; no submission occurred. Pending approval is deferred while user checks bug. No commits/push/publication performed.

Additional review finding before pause: getting-started Help still mentions interface/protocol/active options not reachable in current sidebar. Correct that copy before rebuilding the final candidate; current candidate preserved unchanged. SHIP-06 and SHIP-07 remain open.

## Active correction — SHIP-08 navigation state
- [x] **SHIP-08 — Preserve sidebar width and Route Map session across navigation** (complete)
  - User confirmed chronological screenshots show these two bugs (2026-12-11).
  - Owners: sidebar_fix fresh-context agent owns ContentView layout + split autosave helper; coordinator owns GeoTracerouteView session model and verification.
  - Success: after resizing sidebar and tracing, switching Diagnostics/Route Map/LAN and back preserves chosen sidebar width, target, hops, map camera/selection. Route remains in-memory only. User desktop app remains untouched until fresh-build handoff requested.
  - Validation: reproduce old build in Atlas, fresh Debug build, replay navigation/resize/trace sequence in Atlas with screenshots; final release candidate must be rebuilt afterward.
  - Blocks: SHIP-06 notarization and SHIP-07 acceptance. Existing signed candidate is superseded for release once fixed.

## Verified progress — navigation fix close
- SHIP-01 complete: export/log harnesses passed; actual production save-error presenter shown in isolated Atlas fixture. Full end-to-end export acceptance remains SHIP-07.
- SHIP-02 complete: README/CHANGELOG/appcast description cross-checked against source; public download and unsigned appcast placeholders preserved.
- SHIP-04 complete: bounded private diagnostic log tests passed; Icon Composer resource built; icon visible in Atlas About.
- SHIP-03 remains open only for correcting getting-started Help's unreachable interface/protocol instructions and checking revised content. Help/About/citizenship menus and service registration already verified; no feedback sent or payment initiated.
- SHIP-05: Debug, Release and universal Developer ID builds passed before navigation correction; latest navigation Debug build passed. Final distribution rebuild must include navigation fix and corrected Help.
- SHIP-08 complete: stable ZStack detail pane and sidebar-attached split autosave preserve width; window-owned RouteMapSession retains target, services, selected hop and map position. Atlas verified 180 pt and 261 pt widths across Speed Test/Diagnostics/Route Map/LAN; 261 pt survived relaunch. Completed apple.com trace (6 rows, 4 located hops) and selected hop/map region survived LAN and other navigation. Route data remains memory-only across section navigation, not relaunch.
- Evidence: durable tested Debug app/build log/screenshots in `APP/SessionBuilds/2026-12-11-navigation/`; screenshots route-retained.png and sidebar-relaunch.png. Strict signature verification and diff check passed. All task-owned helper apps closed; cleanup empty.
- Completed tasks: 4/8 (01,02,04,08). Open: 03 Help copy; 05 final integration; 06 packaging/explicit Apple submission approval; 07 signed-artifact/manual/device acceptance. No commits or publication.

## Accepted navigation fixes and compact sidebar
- User passed SHIP-08 with three screenshots, then requested clamping the sidebar to the demonstrated width. Fixed the sidebar at 180 pt using HStack + Divider, replacing only the outer resizable split. Route Map internal split remains resizable; window-owned route state retained. This supersedes the resizable-sidebar requirement above.
- Fresh Debug build succeeded; Atlas verified all labels fit on Speed Test and Route Map, outer splitter absent and Route Map inner splitter present. Strict signature verification and diff check passed. Preserved artifact in `APP/SessionBuilds/2026-12-11-sidebar-compact/`; no change to remaining release gates.

## Help correction complete
- User passed compact sidebar. Corrected Getting Started to describe reachable Parallel/Sequential, round play/elapsed-time cancel button, Test menu/keyboard commands, exact Mbit/s label and connection disclosure. Removed unavailable interface/protocol/one-direction instructions.
- SHIP-03 complete: fresh Debug build and Atlas rendered-page verification passed; Help screenshot refreshed. Strict signature verification and diff check passed. 5/8 tasks complete; SHIP-05 final signed integration rebuild, SHIP-06 packaging/Apple approval and SHIP-07 final acceptance remain open.

## Pre-clear acceptance
- User passed corrected Help after earlier navigation/sidebar passes. SHIP-03 and SHIP-08 user acceptance recorded. 5/8 complete; SHIP-05 final signed rebuild is next. Earlier historical pending-Help notes are superseded. No release submission/publication, commit or push during log close.

## Wave 2 complete — 2026-12-11
- SHIP-05 completed serially by coordinator: one coupled integration task; no independent implementation work to delegate. No source changes needed. Reused accepted Debug evidence and reverified its exact hash/signature.
- Fresh universal arm64/x86_64 Developer ID Release 1.1.0 (1100) built successfully; strict deep signature verification passed with hardened runtime. Export and diagnostic-log headless harnesses passed again; source manifest unchanged during build; git diff --check passed.
- Atlas checked exact copied candidate: compact sidebar, Route Map target retained through Results navigation, corrected Getting Started Help. Screenshots retained with candidate. Prior full route/hop acceptance remains valid; no new provider speed tests or end-to-end export/device/install/update acceptance claimed. Helper app closed; cleanup empty; user desktop untouched.
- Candidate and raw evidence: `APP/ReleaseCandidates/2026-12-11-wave2/`. Executable SHA-256 `ca9c1a303f5105d59b847b1d10233ea116fd7efb90ee1be5140c9b83c0fd9fc4`. See current session handoff for full path and command.
- Commit exception: verification-only wave; existing source/resources and overlapping plan/session edits were already uncommitted on entry and remain preserved together. No staging, commit or push; no new application code authored.
- Selected scope complete; plan continues at 6/8. Wave 3 not executed: package/notarize/appcast and final signed-artifact acceptance remain open. No Apple upload or publication.

| Tasks | Assignment | Evidence | Commit/exception | Next |
|---|---|---|---|---|
| SHIP-05 | Coordinator, serial integration | Fresh universal Release, strict signing, headless harnesses, Atlas screenshots; session Wave 2 handoff | Verification-only; prior dirty source and overlapping records preserved, no commit | SHIP-06 local packaging, explicit Apple submission approval; SHIP-07 acceptance |

## Wave 3 preparation — 2026-12-11
- User requested Wave 3. Source manifest and executable identity rechecked against Wave 2; exact app copied to a new wave3 directory. Prepared `NetworkQuality-notarization.zip`, SHA-256 `34d052dfe4e5fb7e21e10c9d3c38ed550763aa2cb255417f9bfc1651c2908216`.
- Explicit Apple submission authorization requested for this archive and subsequent signed DMG, following the earlier automatic approval rejection. No answer yet; no upload attempted. Notarization/stapling must precede final DMG/Sparkle signing. GitHub publication/push remains unauthorized.
- Prepared [finite release acceptance](RELEASE_ACCEPTANCE.md), with actual inspected controls and explicit external/environment gates. SHIP-07 remains blocked pending SHIP-06, plus second-device/clean-install/update/save-panel evidence.
- Serial release chain owned by coordinator; no independent implementation tasks to delegate. No application changes, staging/commits/pushes or app control in this wave. Existing dirty work preserved.
- Outcome: Wave 3 blocked/incomplete pending explicit Apple upload authorization; still 6/8 complete.

## Wave 3 packaging complete; acceptance partial — 2026-12-11
- User's “continue” answered explicit Apple upload authorization. Uploaded app and DMG only; no GitHub publication/push.
- Initial app notarization Invalid: secure timestamps absent, get-task-allow injected by build, nested Sparkle helpers ad-hoc. Fixed distribution signatures inside-out with production entitlements in `scripts/sign-release.sh`, independently reviewed by fresh-context signing_review. Corrected app and final DMG Accepted; stapled/validated; Gatekeeper accepts both.
- SHIP-06 complete. Exact final DMG length/signature/date in local appcast.xml; CryptoKit verified signature against app-embedded public key. Fresh Help/Multi-Server screenshots preserved. README sidebar wording corrected. Receipt: `APP/ReleaseCandidates/2026-12-11-wave3/RELEASE_RECEIPT.md`.
- SHIP-07: [acceptance batch](RELEASE_ACCEPTANCE.md), 6/10 groups passed; cancellation passed, offline remains. Actual mounted app passed Apple/multi-provider tests, ping/traceroute/DNS, About/Help and persistent Multi-Server/Diagnostics history after relaunch. Two-device LAN, native file exports/error-retry, clean install/update remain operator/environment-dependent.
- Task-owned Atlas app closed, DMG detached, fixture rolled back; retained copied DMG hash matched final artifact and was explicitly removed; cleanup empty. User desktop untouched.
- Signing script committed as `4e9fa68`; inherited source/docs and overlapping appcast/README/screenshot changes remain uncommitted. No application behavior changes or broad staging. Source regression checks from Wave 2 reused; distribution identity and final-app checks rerun because signing changed.
- Outcome: Wave 3 blocked/incomplete only on remaining acceptance. Plan stays active at 7/8; no release publication.

| Tasks | Assignment | Evidence | Commit/exception | Next |
|---|---|---|---|---|
| SHIP-06 | Coordinator serial packaging; signing_review independent review | Apple Accepted receipts, staples, Gatekeeper, Sparkle public-key verification, mounted app identity and screenshots | 4e9fa68 signing script; overlapping inherited records preserved unstaged | SHIP-07 remaining operator batch |
| SHIP-07 | Coordinator Atlas finite batch | 6/10 groups passed; see RELEASE_ACCEPTANCE.md | Evidence/docs remain uncommitted with prior state | Offline/LAN/export/install-update evidence or explicit scoped deferral |

## Next-session steering — v1.1.1
- User requested log-to-clear and reports bugs for v1.1.1, intending to test automatic updating from v1.1.0 to that patch release. Bug details not supplied yet; next action is intake/reproduction and scoped planning, not automatic publication or version bump.
- Preserve verified v1.1.0 app as intended update starting version. Existing plan stays active at 7/8; SHIP-07 is not passed/waived. New bug intake tracked in TASKS Inbox. No implementation during close.
- Artifact availability changed: v1.1.0 app version/executable hash reverified, but final DMG is missing from its recorded path and no v1.1.0 DMG found under project APP. Prior notarization receipts remain valid historical evidence; current DMG location unknown. Locate matching original hash or regenerate/notarize/sign/verify as needed before publication; do not reuse old enclosure signature for changed bytes.


## v1.1.1 release continuation — December 11, 2026
User accepted the layout and public-IP privacy builds, then authorized preparing v1.1.1, signing/notarizing and a real 1.1.0→1.1.1 Sparkle test. Public publication/push remains separately gated. Preserve original v1.1.0 app and historical SHIP-06 evidence; SHIP-07 missing acceptance is not waived.

- [x] **SHIP-09 — Build/package v1.1.1 (1110)** — coordinator owns version/release notes, build, distribution signing, notarization, final DMG and local appcast. Dependencies: user-accepted layout/privacy changes (passed). Verify universal build, headless harnesses, notarization/staples/Gatekeeper, matching Sparkle key and exact final package signature. Preserve source manifest and durable artifacts.
- [x] **SHIP-10 — Real isolated Sparkle upgrade** — depends on SHIP-09. Coordinator owns Atlas/helper fixture; fresh-context `update_review` independently reviews supported feed override, identity/cleanup and privacy integration. Use unchanged signed v1.1.0 app to update to exact final v1.1.1 via private/local test feed where supported. Verify installed version/hash and retained helper preferences/history; restore feed configuration. No public-feed claim.
- [ ] **SHIP-11 — Release disposition** — depends on SHIP-09/10 plus SHIP-07 gates or explicit scoped deferral. Prepare concrete publication materials and remaining operator evidence; publication requires approval. Do not mark offline/two-device LAN/export/clean installation passed without evidence.

Execution: serial release chain (shared package identity and signing order); independent read-only update/privacy review delegated with fresh context. Existing overlapping source/vendor/docs work preserved; no broad staging.

- SHIP-09 complete: final universal 1.1.1/1110, three focused headless suites, independent review including global IPv6 fix, inside-out distribution signing, both Apple Accepted receipts, staples/Gatekeeper and final EdDSA verification. Evidence: `APP/ReleaseCandidates/2026-12-11-v1.1.1/RELEASE_RECEIPT.md`. No source changes after manifest/final build. SHIP-10 in progress; SHIP-07 manual cases explicitly pending per user.


### v1.1.1 execution outcome
| Tasks | Assignment | Evidence | Commit/exception | Next |
|---|---|---|---|---|
| SHIP-09 | Coordinator serial build/sign/notarize; update_review fresh-context privacy/security review | Accepted app/DMG, final matching mounted hash, Sparkle signature, three focused headless suites; release receipt | No commit: current version/privacy/layout changes overlap inherited uncommitted source/project/vendor/docs needed by the release. Preserve together; resolve coherent source checkpoint before publication, no broad staging | Complete |
| SHIP-10 | Coordinator Atlas, independent supported-workflow/key review by update_review | Actual 1100→1110 offer/download/install/relaunch; exact final binary hash and retained preferences/history; UPDATE_TEST.md | Same inherited-work exception; no push | Complete; test feed restored/removed |
| SHIP-07/11 | Operator/environment gates; coordinator prepared local appcast/notes/package | User explicitly says offline/LAN/exports pending; clean install still open; public publication unapproved | No commit/push/publication | Blocked/incomplete, 9/11 complete |

Final artifact folder: `APP/ReleaseCandidates/2026-12-11-v1.1.1/`. User desktop handoff verified 1.1.1/1110, exact candidate executable; left running. No helper recovery remains. Final instructions/evidence in current session Resume and updated RELEASE_ACCEPTANCE.md.

### Source checkpoint follow-up
User authorized commit/push after log close. `56b7f6f9981c17929c893cdca1f6d25aa9adc6f6` captures the previously overlapping release source/assets/vendor/tests/docs and was pushed on `fix/v1.1.0-ship-readiness`, including signing prerequisite `4e9fa68`. This resolves the earlier commit exception for SHIP-09/10 and inherited implemented tasks. No main-feed/release publication; SHIP-07/11 gates unchanged.
