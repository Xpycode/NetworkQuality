# v1.1.0 final release acceptance

Selected plan: [SHIP-06 / SHIP-07](IMPLEMENTATION_PLAN.md). Wave 3 began December 11, 2026.

## Artifact and scope

Wave 2 universal Developer ID candidate: `/Users/sim/ProgrammingProjects/1-macOS/_Published/NetworkQuality/APP/ReleaseCandidates/2026-12-11-wave2/NetworkQuality.app`, version 1.1.0 (1100). Executable SHA-256 `ca9c1a303f5105d59b847b1d10233ea116fd7efb90ee1be5140c9b83c0fd9fc4`.

Final artifact folder: `/Users/sim/ProgrammingProjects/1-macOS/_Published/NetworkQuality/APP/ReleaseCandidates/2026-12-11-wave3`. App and DMG are notarized, stapled and Gatekeeper-accepted. Final app executable SHA-256 `f223d2802c9f423d771382826eb6a42067ed186d7529fcc68e4a92aa358e34c2`; changed from Wave 2 solely by distribution re-signing. DMG SHA-256 `47591db4c9f8769556af4013b75cd1f3a7635c30df82bf0ab9890e25f46e857b`, 13,036,390 bytes. Receipt/logs/screenshots are alongside the artifacts. Local appcast signature verified against the embedded public key; not published.

Final artifact checks are required because prior user passes covered Debug navigation/sidebar/Help, and Wave 2 only covered signed-build integration. Reuse those passes without claiming they prove provider, device, save-panel, installation or update behavior.

## Finite acceptance batch

Use the final packaged app in the Atlas helper for available cases. Do not change the user's network settings or desktop state. Use example.com for diagnostic targets. Retain screenshots and export files locally; do not publish network-identifying evidence. Native Save/Open panels are unqualified in the current helper, so end-to-end file-save cases require an operator when the helper cannot exercise them. No production app data deletion to simulate a clean install.

| ID | Action and expected result | Status / evidence |
|---|---|---|
| REL-01 | Verify final app and DMG Developer ID signatures, Apple acceptance and stapled tickets; Gatekeeper accepts both. Verify the app extracted from the DMG matches the candidate. | Passed: accepted app 9d1faf0b-4bc6-4872-86e9-c0aa0f4e96e6 and DMG 7d576a6b-78e3-495d-a8eb-02ab298c47f0; both staples/Gatekeeper; mounted executable hash matches |
| REL-02 | Open DMG in isolated helper; confirm app and Applications link. Launch exact packaged app; About shows 1.1.0 (1100), icon and Help render. | Passed: read-only DMG mount and Applications link verified; exact mounted app launched, About 1.1.0 (1100), icon and Help screenshots |
| REL-03 | Speed Test: select Parallel and run with round play button. Progress completes with valid download/upload/responsiveness results and no crash. | Passed: Apple single test completed; 1.3 MB/s down, 4.1 MB/s up, latency 101 ms, RPM 9; single-result.png |
| REL-04 | Start a new test, cancel via Test > Cancel Test, verify idle/retry state. Offline recovery requires an isolated disconnected test environment; restore connectivity and retry successfully. | Partial: Command-Period cancelled to idle, next multi-provider run succeeded. Offline case not run: no isolated disconnected environment |
| REL-05 | Multi-Server: Run All Tests. Apple, Cloudflare and M-Lab complete with results; any provider error is visible and retryable. Record each provider's outcome separately. | Passed: Apple 9.2/4.7 MB/s, Cloudflare 5.1/2.6, M-Lab 7.8/3.8; all returned idle; multi-results.png |
| REL-06 | Diagnostics: Ping example.com and stop; Traceroute example.com; DNS Lookup example.com. Results appear and controls return idle; record network-dependent failures separately. | Passed: ping 47.0 ms average/0% loss; traceroute reached in 5 hops; DNS returned 2 A records; ping/traceroute/dns.png |
| REL-07 | On two Macs on the same LAN, enable Server Mode on the second Mac; select it on the first and Run Test. Download/upload/latency complete; result appears in LAN history. Stop Server Mode afterward. | Blocked: second device/operator needed; no loopback substitution |
| REL-08 | After real test results, open History, quit/relaunch exact packaged app, and verify expected persisted results. Session-only Route Map hops need not survive relaunch. | Passed for Multi-Server and Diagnostics; entries persisted after quit/relaunch, screenshots retained. Apple single-test history is session-only as documented in Help; LAN persistence stays with REL-07 |
| REL-09 | Export PNG, CSV, JSON and PDF from real results; reopen files and verify readable content. Identifying connection fields must be absent from speed-test exports. Cancel a save silently; provoke an unwritable destination, verify actionable error and successful retry to a writable folder. | Operator required: native Save/Open unqualified in Atlas. No final-artifact end-to-end file saves claimed; Wave 2 headless privacy/write checks retained |
| REL-10 | Install on a clean supported system without bypassing Gatekeeper. Verify actual upgrade/update behavior from the previous release, preserving expected history/preferences. Do not publish a feed simply to make this test pass. | Blocked: clean environment and prior-version update fixture/operator needed |

Completion requires all required rows to pass with evidence, or explicit scoped deferral recorded by the user. Missing evidence is not a pass. SHIP-07 remains open until then; publication/push is separate authorization.

## Ship review disposition — December 11, 2026

| Bucket | Finding | Disposition |
|---|---|---|
| 1 — Required acceptance | Offline recovery, two-device LAN, native PNG/CSV/JSON/PDF saves + failed-save retry, clean install and actual update flow lack final evidence. | SHIP-07 remains open; operator/environment batch below. |
| 1 — Packaging, resolved | Build-only signatures passed integrity verification but Apple rejected missing timestamps, debugging entitlement and ad-hoc nested Sparkle helpers. | Corrected with independently reviewed scripts/sign-release.sh; app/DMG accepted and stapled. |
| 2 — Documentation, resolved | README still described a resizable sidebar after the accepted fixed-width change. | Corrected to fixed compact sidebar; no app behavior changed. |
| 3 — Existing deferrals | Unused Settings preferences, optional visual/refactoring work. | Existing v1.2 backlog retained; no scope expansion. |

6/10 acceptance groups passed; 4 partial/blocked/not-run groups. No new unresolved source defect established in this finite pass. Release remains gated; this is not blanket acceptance of unperformed checks.

## Remaining operator batch

Use `NetworkQuality.app` from `/Users/sim/ProgrammingProjects/1-macOS/_Published/NetworkQuality/APP/ReleaseCandidates/2026-12-11-wave3`, or install from `NetworkQuality-1.1.0.dmg` in the same folder. Agent did not replace the user's desktop app.

1. REL-04: in a separate test environment, disconnect networking, attempt a Speed Test, confirm a visible recoverable failure, reconnect and complete a test. Do not interrupt unrelated work on the user's current network.
2. REL-07: two Macs on the same LAN; second Mac enables Server Mode, first selects it and runs LAN test. Confirm transfer/latency result and saved history, then disable Server Mode.
3. REL-09: complete one Apple test, use Results' share button, save PNG, CSV, JSON and PDF to a disposable writable folder; reopen all four. Confirm connection identifiers absent. Cancel one save without error; use an unwritable destination and confirm actionable error/retry succeeds. Keep files/screenshots local and report PASS/FAIL per format.
4. REL-10: clean supported Mac/account, install DMG without Gatekeeper bypass and launch. For the installed v1.0.2, quit it and manually replace it from the DMG; verify 1.1.0 (1100) launches and documented persistent histories/preferences remain. v1.0.2 has no Sparkle updater. Test Sparkle separately with an explicitly lower-numbered Sparkle-enabled test build and a separate test feed; do not expect build 1100 to update to 1100. Public-feed verification remains pending publication authorization; do not claim it from signature verification alone.

Return case IDs with PASS/FAIL and brief evidence; all required cases passing (or explicit scoped deferral) closes SHIP-07. Publication/push remains separate.

## Upgrade clarification — December 11, 2026

User has v1.0.2 installed with no update menu and will install from the DMG. This is the intended first manual upgrade to the Sparkle-enabled release, not evidence that installation has already passed. Website/release wording is captured in TASKS.md for publication. Live appcast checked this session still has signature/length placeholders and v1.1.0 DMG is not published; corrected feed is local. No publication or test-build work authorized by this clarification alone.


## v1.1.1 continuation — current acceptance target

The current candidate is `/Users/sim/ProgrammingProjects/1-macOS/_Published/NetworkQuality/APP/ReleaseCandidates/2026-12-11-v1.1.1/NetworkQuality.app`, version **1.1.1 (1110)**, with `NetworkQuality-1.1.1.dmg` in the same folder. Earlier v1.1.0 evidence above is historical; the following supersedes its artifact/upgrade instructions for new testing.

- **REL-01 passed again:** universal Developer ID app and DMG Accepted by Apple, stapled/validated, Gatekeeper accepted; mounted app executable matches candidate. See release receipt, hashes and logs alongside candidate.
- **REL-02 partial current-artifact refresh:** About shows 1.1.1 (1110); icon and privacy/scrolling UI verified in actual updated app. DMG structure/signatures verified headlessly. No clean-install claim.
- **REL-10 real Sparkle portion passed:** exact unchanged signed v1.1.0 baseline updated through the actual Sparkle UI using a helper-only localhost feed to final v1.1.1. Version/hash/signature match; existing preferences, Multi-Server and Diagnostics history retained. Test feed/server/install cleaned; no production defaults/feed changed. See `APP/ReleaseCandidates/2026-12-11-v1.1.1/UPDATE_TEST.md`. Clean supported-system install and public-feed availability remain unverified.
- **User response:** offline recovery, two-device LAN and PNG/CSV/JSON/PDF saves remain **pending**, not waived. Earlier provider/diagnostic/cancellation evidence is retained; no broader repeat claimed.

### Remaining operator checks on v1.1.1
1. **REL-04 offline:** in a separate test environment, attempt Speed Test offline, confirm visible recoverable failure, reconnect and complete a test. Do not disconnect unrelated work on this Mac.
2. **REL-07 LAN:** second Mac enables Server Mode; first runs a LAN test against it, confirms transfer/latency result/history, then second disables Server Mode.
3. **REL-09 exports:** run a test, save PNG, CSV, JSON and PDF from Results; reopen each and check readability/privacy. Cancel one save; test unwritable destination and successful retry. Native Save/Open remains unqualified in Atlas, so no UI workaround was substituted for this acceptance.
4. **REL-10 clean install:** on a clean supported test system/account, install the final DMG without Gatekeeper bypass and verify launch. A helper update with existing preferences does not prove a clean install.

Report PASS/FAIL per case (exports per format). Required cases must pass or receive an explicit scoped deferral before SHIP-07/11 close. Publication approval remains separate; the prepared local appcast points at the future v1.1.1 release asset and has not been pushed.
