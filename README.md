# HuskyMingle iOS

> Native SwiftUI client for HuskyMingle — a campus "super-app" that consolidates the social feed, peer matching, threaded discussions, marketplace, Stories, NEU course catalog, and private Circles into a single brand-native iOS surface against a shared NestJS backend.

[![Swift](https://img.shields.io/badge/Swift-5.9-orange)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17.0%2B-blue)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blueviolet)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

<p align="center">
  <img src="assets/branding/icon-v2-monogram.png" width="160" alt="HuskyMingle app icon" />
</p>

---

## Problem

Northeastern students juggle 6+ apps to handle campus life — Instagram for posts, Discord for clubs, Facebook Marketplace for textbooks, Handshake for jobs, Bumble BFF for connections, separate apps for events and study groups. HuskyMingle consolidates those touchpoints into a single, brand-native iOS app tied to a verified `.edu` identity, so students can post, match with peers, browse courses, run private Circles, sell textbooks, and DM classmates without leaving the app.

This repository is the **native iOS client** in a polyglot stack — the NestJS backend, Next.js web app, and Postgres database live in the sibling [`HuskyMingle`](../HuskyMingle) repo.

## Screenshots

| Splash | Login | Feed + Stories |
|:-:|:-:|:-:|
| <img src="assets/screenshots/01-splash.png" width="220" /> | <img src="assets/screenshots/02-login.png" width="220" /> | <img src="assets/screenshots/03-feed-stories.png" width="220" /> |

| Explore (smart match) | User Profile (with mode badge) | Marketplace |
|:-:|:-:|:-:|
| <img src="assets/screenshots/04-explore.png" width="220" /> | <img src="assets/screenshots/05-user-profile.png" width="220" /> | <img src="assets/screenshots/06-marketplace.png" width="220" /> |

| Marketplace Detail |
|:-:|
| <img src="assets/screenshots/07-marketplace-detail.png" width="220" /> |

## Key Features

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

## Folder Structure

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

## Getting Started

### Prerequisites

- macOS 14+, Xcode 15+
- iOS 17 Simulator (Xcode bundles this)
- The companion NestJS backend running locally on port 3001 — see [`../HuskyMingle/backend/README`](../HuskyMingle)

### Run

```bash
# 1. Start the backend (in the sibling repo)
cd ../HuskyMingle && docker-compose up -d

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

### Demo credentials

```
Email:    alex@northeastern.edu
Password: Password123!
```

(Seeded by the backend's Prisma seed script.)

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

## Tradeoffs

- **No third-party dependencies.** Faster cold-start, smaller binary, no transitive CVEs — but I rebuild things like image caching that Kingfisher would give for free. Justified because the demo loop has no high-traffic image surfaces yet.
- **One ViewModel per high-logic screen, inline `@State` for low-logic screens.** Going full MVVM on all 30+ views was 2x the work for diminishing returns on the long-tail surfaces. Documented as a follow-up in [roadmap.md](docs/roadmap.md).
- **Defensive multi-key response wrappers** (`{ items, data, posts }`) — defends against backend schema drift but adds boilerplate. Centralized via `ListResponse` protocol so each model declares it in one line.
- **Stories / Circles / Courses are client-side.** Ship-now-replace-later: real backend wiring is a swap of the `StoriesStore` / `CirclesStore` / `CourseCatalogService` internals — the view layer doesn't change.
- **Match score double-decoding.** The backend has shipped both `0..1` and `0..100` shapes in different versions, so the client detects magnitude and clamps to `[0, 100]` rather than guessing.

## Limitations

See [docs/limitations.md](docs/limitations.md). Highlights:
- No push notifications (no APNs cert yet).
- Stories / Circles / Courses are device-local, not synced across installs.
- No WebSocket realtime — chat uses pull-on-load.
- No offline cache for backend-fetched data — every list view fetches fresh on appear.

## Roadmap

See [docs/roadmap.md](docs/roadmap.md). Top three: backend wire-up for Stories/Circles, WebSocket-backed chat, Sign in with Apple.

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

## License

[MIT](LICENSE)

---

*Built by Kaustubha Eluri as the iOS surface of a multi-platform campus social platform. See the [portfolio case study](docs/portfolio-case-study.md) for the engineering story.*
