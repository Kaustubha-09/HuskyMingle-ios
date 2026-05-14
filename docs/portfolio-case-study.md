# HuskyMingle iOS — Portfolio Case Study

| | |
|---|---|
| **Project** | HuskyMingle iOS |
| **Category** | Native mobile (iOS) · Consumer social |
| **Timeline** | 2026-05 (active) |
| **Role** | Sole engineer — iOS client of a polyglot stack |
| **Repo** | [`HuskyMingle-iOS`](https://github.com/kaustubha/HuskyMingle-iOS) (this repo) |
| **Parent stack** | [`HuskyMingle`](https://github.com/kaustubha/HuskyMingle) (NestJS + Next.js + Postgres) |

## Problem

Northeastern students juggle Instagram, Discord, Marketplace, Handshake, Bumble BFF, and assorted club Slacks. Each one knows nothing about the others; none of them verify the user is actually a student. HuskyMingle is a single, brand-native app tied to a verified `.edu` identity — feed, Stories, smart matching, threaded discussions, marketplace, NEU course catalog, private Circles, DMs, and 13 secondary surfaces in one place.

## Solution

A native SwiftUI client that consumes the same NestJS REST API as the existing Next.js web app, sharing 100% of the backend contract for the surfaces it covers. Built for iOS 17+ to take advantage of `NavigationStack`, `ContentUnavailableView`, `.refreshable`, `PhotosPicker`, and the new `.onChange` API.

Three surfaces (Stories, Circles, NEU Courses) ship as fully functional client-side implementations, with the view layer designed to swap to backend wiring without view changes — a deliberate "ship-now-replace-later" tactic to demonstrate end-to-end UX before the API catches up.

## Architecture

```
SwiftUI Views  ──▶  @MainActor ViewModels  ──▶  Services  ──▶  Codable Models
   (presentation)        (state machine)      (HTTP, Keychain,      (DTOs)
                                               Biometrics, Cache,
                                               Stories, Circles)
```

Three rules every PR must satisfy:
1. Views contain presentation logic only — no `URLSession`, no `Codable`.
2. `APIService` is the single source of HTTP, with `onUnauthorized` as the single 401 router.
3. Brand decisions live in `Utils/AppTheme.swift` — `Colors`, `Fonts`, `Spacing`, `Radius`, `Shadow` namespaces + shared view modifiers.

ADR-backed decisions documented in [`docs/decisions.md`](decisions.md): native SwiftUI over Flutter, zero third-party deps, Keychain over UserDefaults, light selective MVVM, ATS scoped to localhost only, defensive multi-key response wrappers.

## Tech Stack

**iOS 17 · Swift 5.9 · SwiftUI · async/await · URLSession · Keychain · LocalAuthentication · PhotosUI · MVVM-light**

No SPM packages, no CocoaPods. Everything is Apple frameworks + Swift stdlib.

## Key Features

### Identity & Security
- **Verified onboarding** — `.edu` email → 6-digit code → interests/skills/languages → match-ready profile.
- **Keychain-backed tokens** — `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, with a one-time silent migration from any legacy `UserDefaults` install.
- **Biometric app-lock** — Face ID / Touch ID gate on cold launch, toggleable in Settings; cancel → hard logout.
- **401 handler** — single `APIService.onUnauthorized` callback wired in `AuthService.init` clears the Keychain and bounces the user to Login.

### Social Surface
- **Stories ring** — 24-hour ephemeral photo Stories; `PhotosPicker` composer, JPEG persisted to `Documents/stories/`, metadata in `UserDefaults`, automatic reap-on-launch.
- **Threaded comments** — Reddit-style nested replies on every post, optimistic reply-splicing into the parent thread, expandable nodes.
- **Followers / Following lists** — tap any profile stat to navigate into a paginated user list (decodes `FollowEdge` with optional `follower?` / `following?`).
- **Tap-through profiles** — every avatar in Feed / Explore / Marketplace routes to the user's public profile.
- **Bumble-style mode switcher** — `Study buddy · Project partner · Friend · Network` with a persistent badge on every profile, stored via `@AppStorage`.

### Discovery & Commerce
- **Smart matching** — server-computed match score, clamped client-side to `0–100` regardless of whether the backend returns a `0..1` fraction or a `0..100` percentage (defensive against schema drift across backend versions).
- **NEU course catalog** — 50 real NEU courses (CS 1200 through PT 6360) bundled as `neu_courses.json`, searchable + department-filtered, with client-side enrollment toggle.
- **Circles** — Discord-style private groups with emoji avatars; created entirely client-side until the backend supports many-participant conversations.
- **Marketplace** — peer-to-peer listings tied to verified users, hero image with `NSCache`-backed `ImageLoader`, seller card, contact CTA.

### Generic Plumbing
- **`ListResponse` associated-type protocol** — 14 duplicate response-wrapper fallback blocks collapsed into one `getList<Wrapper: ListResponse>` method.
- **`HapticService`** — centralized `UIImpactFeedbackGenerator` with selection/success/error/soft/rigid styles.
- **`ImageCacheService`** — `NSCache`-backed `ImageLoader` `@MainActor ObservableObject`, no Kingfisher.

## Impact (engineering, before vs after)

| Dimension | Before (single-commit prototype) | After |
|---|---|---|
| Brand colors decls | 26 files × `Color(red:green:blue:)` | 1 namespace (`AppTheme.Colors`) |
| Duplicate response fallbacks in views | 14 nested do/catch blocks | 1 `getList` helper |
| Token storage | `UserDefaults` (plaintext) | Keychain (`AfterFirstUnlockThisDeviceOnly`) + one-time migration |
| ATS posture | `NSAllowsArbitraryLoads = true` | `NSExceptionDomains` scoped to `localhost` |
| Biometric protection | None | Face ID / Touch ID app-lock |
| Device support | `armv7` declared (invalid for iOS 17) | arm64-only, portrait-only iPhone |
| `AuthService` instances | 2 (field-init + init-reassign) | 1 (shared from `init`) |
| Match percentage on Explore | Showed "4000%" when backend returned 0..1 | Clamped to `[0, 100]` with magnitude detection |
| Demo-grade surfaces | 0 | 3 (Stories, Circles, NEU Courses) |
| Files in project | 26 flat | ~70 organized into Models / Services / ViewModels / Utils / Views / Resources |
| Documentation | 0 markdown files | README with embedded screenshots + 5 docs + ADRs + roadmap + case study |
| Logic-in-View violations on demo loop | 4 screens with inline networking | 0 (Feed/Explore/Chat/UserProfile/PostDetail extracted to VMs) |

## Challenges

- **Defending against a multi-shape API.** The NestJS backend was built incrementally — different list endpoints return `{ posts }`, `{ items }`, `{ data }`, or a bare array. Rather than coordinate a schema change across three clients, I built a `ListResponse` protocol and a single fallback helper. One-line conformance per model file ([ADR-005](decisions.md#adr-005--defensive-multi-key-response-wrappers)).
- **Match score double-shape.** The backend has shipped both `0..1` fractions and `0..100` percentages in different versions, surfacing as "4000% match" on Explore. The fix is magnitude-detection plus clamping rather than guessing the backend version.
- **Light MVVM, not religious MVVM.** Promoting all 30+ views to ViewModels was 2× the work for diminishing returns on the long-tail screens. Justified the selective approach in [ADR-004](decisions.md#adr-004--light-mvvm-selective-viewmodels).
- **Token migration without logging users out.** The prototype shipped with `UserDefaults`-backed tokens. The Keychain rewrite includes a one-time migration in `TokenStore.init` keyed by `hm_keychain_migration_v1` so existing installs upgrade silently.
- **`pbxproj` surgery for a feature-folder restructure.** Mirroring the sibling Voya project's structure meant ~70 files moving into Models / Services / ViewModels / Utils / Views with per-feature subfolders — each move requires `PBXBuildFile` + `PBXFileReference` + `PBXGroup` + `PBXSourcesBuildPhase` entries to be edited in lockstep.
- **Dual `AuthService` instances.** A field default + `init()` reassignment created two `AuthService`s sharing the same Keychain but not the same `@Published` state — login appeared to work, then immediately reverted on the next view refresh. Fixed by removing the field default and constructing both `StateObject`s in `init` sharing the same instance.
- **Stories without a backend.** Backend doesn't store photo blobs yet. Shipped Stories as a fully working client-side surface: `PhotosPicker` → JPEG in `Documents/stories/` → metadata in `UserDefaults` → 24h `reapExpired()` on launch. The view layer doesn't change when the backend catches up — only `StoriesStore`'s internals do.

## Tradeoffs

- **Zero deps trades a bit of polish.** No Kingfisher means I rebuild image caching when I ship image upload. Worth it for the demo loop today; revisit when bandwidth matters.
- **Some screens still have inline `@State` for networking.** Pragmatic ceiling on refactor scope. Documented; not hidden.
- **Defensive response wrappers are boilerplate.** Centralized via protocol so the boilerplate is "one line per model file" rather than "one nested do/catch per view."
- **Stories / Circles / Courses are device-local.** They demo end-to-end UX without waiting on backend work — but they don't sync across installs. Listed in [limitations.md](limitations.md) so reviewers aren't surprised.

## What I Learned

- Where to draw the line on MVVM. Religious MVVM on every view is a tax with no payoff on simple list screens.
- `pbxproj` surgery is mechanical but trips you up if you don't add to the *four* required sections (`PBXBuildFile`, `PBXFileReference`, `PBXGroup`, `PBXSourcesBuildPhase`).
- The `ListResponse` associated-type pattern is a Swift idiom that's easy to get wrong: the compiler can't infer `Wrapper` from the return type alone, so the helper has to take `Wrapper.Type` as a parameter.
- `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` is the right default for an auth app — it lets background fetches work while the device is locked, but tokens don't migrate to a new device on restore.
- Swift's snake-case decoding strategy doesn't handle a leading underscore — `_count` requires an explicit `CodingKeys` mapping, not the automatic conversion.
- iOS launch screens linger 1–2s even when the app is "ready." A custom splash with a deliberate bootstrap delay (1400ms) is cleaner than fighting the launch screen.

## Future Improvements

See [roadmap.md](roadmap.md). Top three: backend wire-up for Stories/Circles (swap the `Store` internals), WebSocket-backed chat, Sign in with Apple.

## GitHub Description (160 chars)

> Native SwiftUI iOS client for HuskyMingle — campus super-app with smart matching, Stories, threaded posts, Circles, NEU courses, marketplace. iOS 17 · zero deps.

## Resume Bullets

- **Architected and shipped a native iOS client (Swift, SwiftUI, MVVM, async/await)** for a campus social platform consuming a shared NestJS REST API — 5,000+ LOC, 30+ screens, zero third-party dependencies.
- **Hardened the auth path** by migrating tokens from `UserDefaults` to the iOS Keychain with `AccessibleAfterFirstUnlockThisDeviceOnly`, scoping ATS to localhost only, adding a Face ID / Touch ID app-lock via `LocalAuthentication`, and centralizing 401 handling.
- **Eliminated cross-cutting duplication** by introducing a `ListResponse` associated-type protocol and a generic `getList<Wrapper: ListResponse>` helper — collapsed 14 duplicate response-wrapper fallback blocks into one and removed 26 hardcoded brand-color declarations via a single `AppTheme` namespace.
- **Shipped Stories, NEU course catalog, and private Circles end-to-end** with `PhotosPicker`, `Documents/`-backed JPEG persistence, `@AppStorage`, and a 24-hour automatic reap — designed as a client-side seam so backend wire-up requires zero view changes.
- **Documented the engineering story** with ADRs, an architecture diagram, a roadmap, a portfolio case study, and an honest limitations doc — making the project legible to recruiters and reviewers.
