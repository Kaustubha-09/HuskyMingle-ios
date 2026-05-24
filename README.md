# HuskyMingle iOS

> Native SwiftUI client for HuskyMingle — a campus "super-app" that consolidates the social feed, peer matching, threaded discussions, marketplace, Stories, NEU course catalog, and private Circles into a single brand-native iOS surface against a shared NestJS backend.

[![CI](https://github.com/Kaustubha-09/HuskyMingle-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/Kaustubha-09/HuskyMingle-ios/actions)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17.0%2B-blue)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blueviolet)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

<p align="center">
  <img src="assets/branding/icon-v2-monogram.png" width="160" alt="HuskyMingle app icon" />
</p>

Northeastern students juggle 6+ apps to handle campus life — Instagram for posts, Discord for clubs, Facebook Marketplace for textbooks, Handshake for jobs, Bumble BFF for connections, separate apps for events and study groups. HuskyMingle consolidates those touchpoints into a single, brand-native iOS app tied to a verified `.edu` identity, so students can post, match with peers, browse courses, run private Circles, sell textbooks, and DM classmates without leaving the app. This repository is the **native iOS client** in a polyglot stack — the NestJS backend, Next.js web app, and Postgres database live in the sibling [`HuskyMingle-web`](https://github.com/Kaustubha-09/HuskyMingle-web) repo.

---

## Screenshots

| Splash | Login | Feed + Stories |
|:-:|:-:|:-:|
| <img src="Screenshots/01_splash.png" width="220" /> | <img src="Screenshots/02_login.png" width="220" /> | <img src="Screenshots/03_feed_stories.png" width="220" /> |

| Explore (smart match) | User Profile (with mode badge) | Marketplace |
|:-:|:-:|:-:|
| <img src="Screenshots/04_explore.png" width="220" /> | <img src="Screenshots/05_user_profile.png" width="220" /> | <img src="Screenshots/06_marketplace.png" width="220" /> |

| Marketplace Detail |
|:-:|
| <img src="Screenshots/07_marketplace_detail.png" width="220" /> |

---

## Features

### Identity & Security
- **Verified onboarding** — `.edu` email → 6-digit code → interests/skills/languages personalization.
- **Keychain-backed tokens** — `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, with a one-time migration from any legacy `UserDefaults` install.
- **Biometric app-lock** — Face ID / Touch ID gate on cold launch, toggleable in Settings, hard fallback to logout if the user cancels.
- **ATS scoped to localhost only** — no `NSAllowsArbitraryLoads` blanket bypass.

### Social Surface
- **Stories ring** — 24-hour ephemeral photo Stories on top of the feed; `PhotosPicker` composer, JPEG persisted to `Documents/stories/`, metadata in `UserDefaults`, automatic reap-on-launch.
- **Threaded comments** — Reddit-style nested replies on every post, optimistic reply-splicing into the parent thread, expandable nodes.
- **Followers / Following lists** — tap any stat on a profile to navigate into a paginated user list.
- **Tap-through profiles** — every avatar in Feed / Explore / Marketplace routes to the user's public profile.
- **Bumble-style mode switcher** — `Study buddy · Project partner · Friend · Network` with a persistent badge on every profile.

### Discovery
- **Smart matching** — server-computed match score, clamped client-side to `0–100` regardless of whether the backend returns a `0..1` fraction or a `0..100` percentage (defensive against schema drift).
- **NEU course catalog** — 50 real NEU courses (CS 1200 through PT 6360) bundled as `neu_courses.json`, searchable + department-filtered, with client-side enrollment toggle via `@AppStorage`.
- **Circles** — Discord-style private groups with emoji avatars; created entirely client-side until the backend supports many-participant conversations.

### Commerce
- **Marketplace** — peer-to-peer listings tied to verified users, hero image with disk-backed image cache, seller card, contact CTA.

### Reach
- **One-tap navigation to 13 secondary surfaces** — Events, Jobs, Communities, Polls, Q&A, Audio Rooms, Reels, Live, Gaming, Bookmarks, Notifications, Circles, Courses.

### Accessibility & Polish
- `ContentUnavailableView` for every empty/error state.
- `accessibilityLabel` on every action button (follow, send, like).
- Haptic feedback on follow toggle, story post, comment send, mode switch, circle create.

---

## Architecture

```
┌──────────────────────────────────────────┐
│            SwiftUI Views                 │  ← presentation only
│  Feed · Explore · Profile · Stories …    │
└──────────────────────────────────────────┘
                  ▲ @StateObject
                  │
┌──────────────────────────────────────────┐
│      @MainActor ViewModels               │  ← state + orchestration
│  FeedVM · ExploreVM · ChatVM · AuthSvc   │
│  UserProfileVM · PostDetailVM            │
└──────────────────────────────────────────┘
                  ▲
                  │
┌──────────────────────────────────────────┐
│            Services                      │  ← side effects
│  APIService · TokenStore · KeychainStore │
│  BiometricService · ImageCacheService    │
│  StoriesStore · CirclesStore             │
│  CourseCatalogService · HapticService    │
└──────────────────────────────────────────┘
                  ▲
                  │
┌──────────────────────────────────────────┐
│           Models (all Codable)           │
│  User · Post · MatchUser · Message ·     │
│  HMStory · HMCircle · NEUCourse ·        │
│  Comment · PublicProfile · FollowEdge    │
└──────────────────────────────────────────┘
```

Three rules every file obeys:
1. **Views contain presentation logic only** — no `URLSession`, no `Codable`, no business decisions.
2. **`APIService` is the single source of HTTP** — request building, auth header, 401 routing via `onUnauthorized` callback.
3. **Brand decisions live in `Utils/AppTheme.swift`** — `Colors`, `Fonts`, `Spacing`, `Radius`, `Shadow` namespaces + shared view modifiers.

See [docs/architecture.md](docs/architecture.md) for the detailed diagram and [docs/decisions.md](docs/decisions.md) for the ADRs.

### Folder Structure

```
HuskyMingle/
├── HuskyMingleApp.swift          # @main, single AuthService instance
├── Info.plist                    # ATS scoped to localhost only
├── Models/                       # User, Post, MatchUser, Comment,
│   │                             # PublicProfile, Follow, HMStory,
│   │                             # HMCircle, NEUCourse, HMMode, …
├── Services/
│   ├── APIService.swift          # URLSession + generic getList<T>
│   ├── AuthService.swift         # @MainActor, ObservableObject
│   ├── TokenStore.swift          # Keychain-backed
│   ├── KeychainStore.swift       # Thin Security.framework wrapper
│   ├── BiometricService.swift    # LAContext wrapper
│   ├── ImageCacheService.swift   # NSCache + ImageLoader
│   ├── StoriesStore.swift        # 24h ephemeral Stories
│   ├── CirclesStore.swift        # Client-side private groups
│   ├── CourseCatalogService.swift# Bundled NEU course catalog
│   └── HapticService.swift       # Centralized UIImpactFeedback
├── ViewModels/
│   ├── AppStateManager.swift     # Route enum: splash/auth/onboarding/
│   │                             # biometricLock/main
│   ├── FeedViewModel.swift
│   ├── ExploreViewModel.swift
│   ├── ChatViewModel.swift
│   ├── UserProfileViewModel.swift
│   └── PostDetailViewModel.swift # Threaded comments
├── Utils/
│   ├── AppTheme.swift            # Colors/Fonts/Spacing/Radius/Shadow
│   ├── Extensions.swift          # Date, String, View helpers
│   └── HuskyMingleLogoView.swift
├── Resources/
│   └── neu_courses.json          # 50 real NEU courses
└── Views/
    ├── Auth/         (Splash, Login, Register, Verify, Onboarding,
    │                 BiometricLock)
    ├── Components/   (AvatarView, HMChip, HMPrimaryButton,
    │                 ModeSwitcher, AsyncCachedImage)
    ├── Main/         (MainTabView, RootView)
    ├── Feed/         (FeedView, PostDetailView w/ threaded replies)
    ├── Stories/      (StoriesRingView, CreateStoryView, StoryViewer)
    ├── Explore/      (ExploreView, MatchCard)
    ├── Messages/     (ConversationsView, ChatView)
    ├── Marketplace/  (MarketplaceView, MarketplaceItemView)
    ├── Profile/      (ProfileView, UserProfileView, UserListView,
    │                 SettingsView)
    ├── Circles/      (CirclesView, CreateCircleView, CircleDetailView)
    ├── Courses/      (CoursesView, CourseDetailView)
    └── …             (13 secondary surfaces)
```

This structure mirrors the sibling [Voya](https://github.com/kaustubha/voya) iOS project — Models / Services / ViewModels / Utils / Views with per-feature folders — for consistent navigation between the two codebases.

---

## Design System

Single source of truth: [`HuskyMingle/Utils/AppTheme.swift`](HuskyMingle/Utils/AppTheme.swift). Every color, type ramp, spacing token, radius, and shadow flows from here — no hex literals are allowed in views.

### Brand Palette

| Token | Hex | Role |
|---|---|---|
| `Colors.primary` | `#8B0000` | Husky red — primary CTAs, brand mark |
| `Colors.primaryDark` | `#4A0000` | Brand gradient bottom, deep accents |
| `Colors.gold` | `#FFD700` | Accent dot on logo, highlights |
| `Colors.coral` | `#C81E1E` | Gold-gradient pair, warm secondary |
| `Colors.primarySoft` | `primary @ 10%` | Chips, tags, subtle washes |

Semantic: `success`, `warning`, `info`. Surfaces and text colors bind to iOS system semantic colors (`systemBackground`, `label`, …) for free dark-mode support.

### Type Scale

System rounded face. Sizes: `largeTitle 34 · title 28 · title2 22 · title3 20 · headline 17 · body 17 · callout 16 · subheadline 15 · footnote 13 · caption 12 · caption2 11`.

### Spacing — 4-point grid

`xxs 4 · xs 8 · sm 12 · md 16 · lg 20 · xl 24 · xxl 32 · xxxl 48`

### Radius

`sm 8 · md 12 · lg 16 · xl 20 · pill 999`

### Shadow Presets

- `card` — `black @ 8%`, radius 8, y 4 — list cards
- `float` — `black @ 14%`, radius 16, y 8 — modals, lifted CTAs
- `brand` — `primary @ 30%`, radius 12, y 6 — primary buttons

### Reusable Modifiers

`.themeCard()` · `.primaryButton()` · `.secondaryButton()` · `.chipStyle(isSelected:)` — every view consumes these instead of hand-rolling chrome.

### Brand Mark

`HuskyMingleLogoView(size:showWordmark:)` — husky-red disc with white "HM" monogram and a gold accent dot at bottom-right. Used on splash, login, and any surface that needs to assert the brand.

---

## Tech Stack

| Layer | Choice | Why |
|---|---|---|
| UI | SwiftUI + `NavigationStack` | Declarative, iOS 17 native, no UIKit bridges |
| State | `@MainActor` `ObservableObject` ViewModels | MVVM, testable, no logic in `View` |
| Async | `async/await` + structured concurrency | No Combine pipelines, no callback chains |
| Networking | `URLSession` + generic `Decodable` helper | Zero third-party deps |
| Auth storage | **Keychain** (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`) | Tokens never touch `UserDefaults` |
| Biometrics | `LocalAuthentication` (`LAContext`) | Native Face ID / Touch ID |
| Images | `NSCache` + `PhotosPicker` | No Kingfisher, no SDWebImage |
| Client persistence | `@AppStorage`, JSON files in `Documents/` | Demo-grade Stories + Circles |
| Backend | NestJS REST API at `:3001` | Sibling `HuskyMingle/backend` |
| Min target | iOS 17.0 | `ContentUnavailableView`, `.refreshable`, new `.onChange` API |

**Zero external dependencies** — no SPM packages, no CocoaPods, no Carthage. The whole binary is Swift stdlib + Apple frameworks.

---

## Getting Started

### Prerequisites

- macOS 14+, Xcode 15+
- iOS 17 Simulator (Xcode bundles this)
- The companion NestJS backend running locally on port 3001 — see [`HuskyMingle-web/backend`](https://github.com/Kaustubha-09/HuskyMingle-web/tree/main/backend)

### Run

```bash
# 1. Start the backend (in the sibling repo)
git clone https://github.com/Kaustubha-09/HuskyMingle-web && cd HuskyMingle-web && docker-compose up -d

# 2. Open + run iOS
open HuskyMingle.xcodeproj
# Cmd-R in Xcode
```

The Debug scheme talks to `http://localhost:3001/api/v1` by default. ATS is **scoped to localhost only** via `NSExceptionDomains` — no `NSAllowsArbitraryLoads` blanket bypass.

### Build from the command line

```bash
xcodebuild \
  -project HuskyMingle.xcodeproj \
  -scheme HuskyMingle \
  -destination 'generic/platform=iOS Simulator' \
  build
```

### Environment / configuration

There is no `.env` — runtime config lives in `Services/APIService.swift > AppConfig`:

| Build config | `AppConfig.baseURL` source |
|---|---|
| Debug | Hardcoded `http://localhost:3001/api/v1` |
| Release | `Info.plist` key `HMAPIBaseURL` if set, otherwise `https://api.huskymingle.app/v1` |

To point Release builds at a real host, add `HMAPIBaseURL` to `Info.plist` via an `.xcconfig` — no source change required.

---

## Demo Credentials

```
Email:    alex@northeastern.edu
Password: Password123!
```

(Seeded by the backend's Prisma seed script.)

---

## What Works Today

| Surface | Status |
|---|---|
| Auth (login, register, verify, onboarding) | Live |
| Session restore on launch | Keychain-backed |
| Biometric app-lock | Face ID / Touch ID |
| Feed (list, refresh, create post) | Live |
| **Stories ring + composer + viewer** | Client-side (24h ephemeral) |
| **Threaded comments** | Live (1-level via API, UI ready for deeper) |
| Explore / smart matching (match %, follow toggle) | Live |
| Tap-through user profiles from Explore / Feed | Live |
| Followers / Following lists | Live |
| **Mode switcher (Study/Project/Friend/Network)** | Persisted via `@AppStorage` |
| Conversations + chat (list, send) | Live |
| Marketplace (list, detail, image cache) | Live |
| **NEU course catalog + enrollment** | Client-side (50 real courses) |
| **Circles (Discord-style private groups)** | Client-side |
| Events, Jobs, Communities, Polls, Q&A, Bookmarks, Notifications, Search | List-and-detail MVP |
| Gaming, Audio Rooms, Reels, Live | List-only — see [Limitations](docs/limitations.md) |

Items in **bold** are demo-grade client-side implementations — see [docs/limitations.md](docs/limitations.md) for the "needs backend" boundary.

---

## Tradeoffs

- **No third-party dependencies.** Faster cold-start, smaller binary, no transitive CVEs — but I rebuild things like image caching that Kingfisher would give for free. Justified because the demo loop has no high-traffic image surfaces yet.
- **One ViewModel per high-logic screen, inline `@State` for low-logic screens.** Going full MVVM on all 30+ views was 2x the work for diminishing returns on the long-tail surfaces. Documented as a follow-up in [roadmap.md](docs/roadmap.md).
- **Defensive multi-key response wrappers** (`{ items, data, posts }`) — defends against backend schema drift but adds boilerplate. Centralized via `ListResponse` protocol so each model declares it in one line.
- **Stories / Circles / Courses are client-side.** Ship-now-replace-later: real backend wiring is a swap of the `StoriesStore` / `CirclesStore` / `CourseCatalogService` internals — the view layer doesn't change.
- **Match score double-decoding.** The backend has shipped both `0..1` and `0..100` shapes in different versions, so the client detects magnitude and clamps to `[0, 100]` rather than guessing.

---

## Limitations

See [docs/limitations.md](docs/limitations.md). Highlights:
- No push notifications (no APNs cert yet).
- Stories / Circles / Courses are device-local, not synced across installs.
- No WebSocket realtime — chat uses pull-on-load.
- No offline cache for backend-fetched data — every list view fetches fresh on appear.

---

## Roadmap

See [docs/roadmap.md](docs/roadmap.md). Top three: backend wire-up for Stories/Circles, WebSocket-backed chat, Sign in with Apple.

---

## Quality Gates

- `xcodebuild build` passes clean against iOS 17 simulator SDK.
- No `Color(red:green:blue:)` literals outside `Utils/AppTheme.swift`.
- No `UserDefaults` token storage (Keychain-backed, with one-time migration).
- ATS scoped to `localhost` only — no `NSAllowsArbitraryLoads`.
- Portrait-only on iPhone (no accidental landscape rotation).
- Every async path uses `async/await` — no `Combine`, no completion-handler bridges.
- Every list view handles loading / empty / error states via `ContentUnavailableView`.
- Single `AuthService` instance app-wide — no field/init double-construction.
- Match percentage clamped to `[0, 100]` regardless of backend shape.

---

## Resume Bullets

- Built a native iOS client in **Swift + SwiftUI** (iOS 17+) for a campus social platform with 20+ authenticated surfaces, using zero external dependencies — URLSession, Security framework, LocalAuthentication only
- Implemented **Keychain-backed JWT storage** (`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`) with a one-time migration from `UserDefaults`, eliminating token exposure to iCloud sync and device backups
- Architected a **`@MainActor` MVVM layer** where `ObservableObject` ViewModels own all async `URLSession` calls via `async/await` structured concurrency — no `Combine` pipelines, no completion-handler bridges, no logic in `View`
- Shipped a **brand design system** in `AppTheme.swift` (Colors, Fonts, Spacing, Radius, Shadow namespaces + `.themeCard()` / `.primaryButton()` modifiers) enforced as a zero-hex-literal policy across 40+ view files

---

## Interview Talking Points

**Keychain vs. UserDefaults** — JWTs in `UserDefaults` travel in device backups and iCloud Key-Value Store by default. Keychain with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` restricts access to this device, this install, after first unlock — the tightest security class that still allows background refresh. The one-time migration on launch moves any legacy `UserDefaults` token into Keychain transparently, then deletes the original.

**`@MainActor` ViewModels** — All state mutations and `URLSession` completions are dispatched on the main actor. This eliminates the `DispatchQueue.main.async {}` boilerplate that plagues completion-handler code and makes the threading contract explicit at the type boundary — the Swift compiler enforces it, not runtime assertions.

**Zero third-party dependencies** — No SPM, no CocoaPods, no Carthage. The image cache is a thin `NSCache<NSURL, UIImage>` wrapper with a background `URLSession` loader. The tradeoff: I rebuild image caching that Kingfisher gives for free, but the binary is ~4 MB smaller, the cold-start has no framework initialization path, and there are no transitive CVEs to audit.

**Defensive match score decoding** — The backend has returned both `0..1` fractional and `0..100` percentage shapes across API versions. Rather than trust the current shape, `ExploreViewModel` detects magnitude: if `score <= 1.0`, multiply by 100; otherwise clamp to `[0, 100]`. This is documented in the model as a schema-drift guard, not a magic number.

---

## License

[MIT](LICENSE)

---

*Part of the [HuskyMingle](https://github.com/Kaustubha-09/HuskyMingle) cross-platform project · Built by Kaustubha Eluri*
