# Architecture

## Layers

```
View  ──▶  ViewModel  ──▶  Service  ──▶  Model
            (state)        (HTTP, Keychain)   (Codable)
```

The boundaries are strict — break the rule, fail code review:

- **View** owns no business logic, no networking, no `Codable`. It owns layout, `@State` for transient UI (sheets, toggles, drafts), and `@StateObject` for its ViewModel.
- **ViewModel** is `@MainActor`, an `ObservableObject` with `@Published` state. It orchestrates `APIService` calls and exposes async methods (`load()`, `submit()`, etc.).
- **Service** is the only layer that touches `URLSession`, `Keychain`, `UserDefaults`, or any side-effect API.
- **Model** is `Codable` value types — never reach back into a service.

## Why MVVM (lightly applied)

The framework instruction is "no business logic in UI." A heavyweight VIPER/Clean-Arch stack would be overkill for a 4-tab demo loop. Light-touch MVVM gives me:

- Testable load/error logic without spinning up a `UIWindow`.
- A single place to add 401 handling, retry, optimistic updates (see `ExploreViewModel.toggleFollow`).
- A natural place to compose multiple endpoints later (e.g., Feed = posts + suggested users).

Long-tail screens (Polls, Q&A, Bookmarks, etc.) still use inline `@State` because their load logic is a one-liner. Promoting them to ViewModels is on the roadmap; doing it up-front would be speculative.

## Networking

`APIService.shared` exposes 4 verbs (`get`, `post`, `patch`, `delete`) and one list helper:

```swift
func getList<Wrapper: ListResponse>(_ wrapper: Wrapper.Type, path: String)
    async throws -> [Wrapper.Item]
```

Why a wrapper protocol? The NestJS API was built incrementally and different endpoints return slightly different shapes:

- `/posts/feed` returns `{ posts: [...] }`
- `/messages/:id` returns `{ messages: [...] }`
- Some endpoints return a bare array

Before this refactor, every list view repeated:

```swift
do {
    let wrapped: PostsResponse = try await api.get(path)
    posts = wrapped.resolved
} catch {
    let direct: [Post] = try await api.get(path)
    posts = direct
}
```

After: every response wrapper conforms to `ListResponse` (a one-line declaration in each model file), and the View calls

```swift
posts = try await api.getList(PostsResponse.self, path: "/posts/feed")
```

The 14 duplicate fallback blocks collapse to one.

## Auth + Session

`AuthService` (`@MainActor`, `ObservableObject`) is the single source of truth for `isLoggedIn`, `needsOnboarding`, `currentUser`. Views observe it via `@EnvironmentObject`. **No view mutates these `@Published` properties directly** — they call typed methods (`completeOnboarding`, `skipOnboarding`, `beginOnboardingAfterVerification`) so all state transitions stay in one file.

### Token storage

Tokens live in the iOS Keychain (`kSecClassGenericPassword`, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`). A one-time migration on `TokenStore.init()` lifts any pre-existing `UserDefaults` value into the Keychain so users upgrading from the prototype don't get logged out.

### 401 handling

`APIService.onUnauthorized` is wired by `AuthService.init`. Any 401 response clears the Keychain and bounces the user back to `LoginView` with the message *"Your session expired. Please sign in again."* This avoids the original prototype's behavior of surfacing a raw `HTTP 401: ...` error on every screen.

## Design System

Single file: `DesignSystem.swift`. Exports:

- `Color.huskyRed`, `Color.huskyGold`, `Color.huskyRedSoft` — Northeastern brand.
- `Spacing` enum (`xs/s/sm/m/ml/l/xl/xxl` mapped to the 4/8/12/16/20/24/32/48 scale required by the framework).
- `Radius` enum (`chip/button/card/pill`).
- `AvatarView`, `RemoteAvatarView`, `HMChip`, `HMPrimaryButton` — reusable components.
- `.hmCard()` view modifier for the standard card chrome.

Before the refactor, 26 files each redeclared `private let huskyRed = Color(red: 139/255, green: 0, blue: 0)`. Now those decls point to the extension (`Color.huskyRed`) — single source of truth, one-line change to rebrand the whole app.

## Build configurations

`AppConfig.baseURL` selects per build:

| Build | Source |
|---|---|
| Debug | Hardcoded `http://localhost:3001/api/v1` |
| Release | `Info.plist > HMAPIBaseURL` (set via `.xcconfig`), falling back to `https://api.huskymingle.app/v1` |

ATS is **scoped to localhost only** via `NSExceptionDomains` — no `NSAllowsArbitraryLoads` global bypass.
