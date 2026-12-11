# Project State

> **Size limit: <100 lines.** This is a digest, not an archive.

## Identity
- **Project:** NetworkQuality
- **One-liner:** Native macOS app for comprehensive network performance testing and diagnostics
- **Started:** 2025-12-01

## Current Position
- **Phase:** polish
- **Focus:** v1.1.1 (1110) **published 2026-12-11** (owner: "publish now"): GitHub release v1.1.1, appcast on main, portal page/download updated. Operator checks REL-04/07/09/10 deferred unrun by that instruction — run them post-release.
- **Status:** in progress
- **Current handoff:** [v1.1.1 packaged; update passed](sessions/2026-12-11.md#resume--v111-packaged-update-passed).
- **Last updated:** 2026-12-11
- **Latest validation:** v1.1.1 universal app/DMG Accepted, stapled/Gatekeeper/EdDSA verified; actual Sparkle 1100→1110 install/relaunch and preference/history retention passed in Atlas. Export/log/IPv6 headless checks passed.

## Now
- **Next:** Run the deferred [operator checks](RELEASE_ACCEPTANCE.md#remaining-operator-checks-on-v111) against the published build; fix forward in 1.1.2 if any fail. Then v1.2 backlog.
- **Execution:** [Release fixes](IMPLEMENTATION_PLAN.md): 9/11 complete; SHIP-09/10 passed. SHIP-07/11 blocked on manual acceptance and publication disposition. Branch backup pushed; no main-feed/release publication authorized.

## Recent
- v1.1.1 source committed/pushed on the release branch; app/DMG notarized, real update passed, candidate running.
- Manual v1.0.2 → v1.1.0 upgrade clarified; website note captured for publication, installation acceptance pending.
- Wave 3 package accepted by Apple; app and DMG stapled, local appcast signed, fresh screenshots saved.
- Final packaged app passed real-provider diagnostics and history checks; remaining acceptance is explicit.
- Distribution-signing fix independently reviewed and committed; prior dirty source/docs preserved.

## Progress
```
[################----] 9/11 release tasks complete; operator/environment acceptance remains
```

| Phase | Status | Notes |
|-------|--------|-------|
| Discovery | done | — |
| Planning | done | — |
| Implementation | done | All features shipped |
| Polish | **active** | Shell migration to Penumbra standard — Phase 4–6 pending |
| Shipping | **done** | v1.1.1 published 2026-12-11; post-release operator checks pending |

## Tech Stack
- Swift 5.0, SwiftUI
- macOS 14.0+ native
- Apple `networkQuality` CLI integration
- Cloudflare/M-Lab APIs for multi-server testing

## Active Decisions
- 2026-12-11: Next release is **v1.1.1 (1110)**; retain signed v1.1.0 (1100) as verified update baseline. Public IPs hidden each launch, click to reveal. Historical v1.0.3 artifacts must not ship (see [decisions.md](decisions.md)).
- 2026-05-29: Connection Info diagnostics — capture local IPv4+IPv6 (skip loopback/link-local/`::`), independent public v4/v6 + dual-stack badge, gateway/subnet/MTU/DNS (native getifaddrs + SCDynamicStore, no subprocess), VPN/proxy detection. Gateway/DNS/MTU/VPN persisted in `NetworkMetadata`; public IP + badge are live-only.
- 2026-05-29: Bufferbloat letter grade (A+…F) keyed on **absolute added latency (ms)** (Waveform/DSLReports scale), not the loaded/idle multiplier. Coexists with the older severity label.
- 2026-05-29: Export privacy at the **Codable/model level** — `NetworkMetadata` CodingKeys omit IP/DNS/gateway/SSID/BSSID/proxy fields, so they never serialize to JSON export or on-disk history (decode as nil). Trade-off: historical results lose these after relaunch; live/current display unaffected.
- 2026-04-15: Adopt App Shell Standard (Penumbra/CropBatch) — dark mode, HSplitView with autosave, FCPToolbarButtonStyle, `UIDesignRequiresCompatibility` in Info.plist. Default accent kept as Apple blue (not brand orange) to preserve legacy visual identity. Segmented pickers replaced with FCP-button HStacks across 4 sites (dark-mode white-on-white fix).
- 2026-04-14: Lazy interface loading via SwiftUI `.task` on SettingsView — fixes 5s launch stall caused by DispatchSemaphore.wait on MainActor (see [decisions.md](decisions.md))
- 2025-12-03: Multi-server testing (Apple, Cloudflare, M-Lab) for comprehensive results
- 2025-12-02: Built-in network diagnostics (ping, traceroute, DNS) for all-in-one tool
- 2025-12-01: Native macOS app using SwiftUI for modern UI
- Export formats: PNG, CSV, JSON, PDF for flexibility
- Privacy-first: no accounts, no telemetry, data stays local

## Release gates (v1.1.1 target; prior v1.1.0 evidence retained)
- [ ] v1.1.1 (1110) built/notarized/stapled; clean-system DMG acceptance still pending
- [ ] Core flows crash-free: single test, multi-server test, network tools, LAN test, history, all four exports
- [x] README updated with the v1.1.0 features
- [ ] v1.1.1 appcast signature/length prepared locally; GitHub release/upload and feed push remain unapproved
- [x] Fresh screenshots in `03_Screenshots/`

## Blockers
- Final acceptance incomplete: offline recovery, second-device LAN, native exports/error retry and clean installation pending. v1.1.1 app/DMG ready in `APP/ReleaseCandidates/2026-12-11-v1.1.1/`; real helper update passed. Old v1.1.0 DMG remains missing but is not needed for this new release; baseline app preserved.
- SourceKit indexer shows stale "Cannot find X in scope" diagnostics — xcodebuild builds clean, cosmetic only. Xcode reindex clears it.
- This folder is a **Syncthing copy where `.git` doesn't survive sync**; if the local repo vanishes, re-attach with init → add origin → fetch → `reset --mixed origin/main` (see Claude memory `git-repo-recovery`).

---
*Source of truth for project position.*
