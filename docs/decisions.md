# Architecture Decision Records

Short, dated decisions that capture *why* something was built the way it was. ADRs are append-only — supersede, don't rewrite.

## ADR-001 · Native SwiftUI over Flutter

**Date:** 2026-05
**Status:** Accepted

The parent `HuskyMingle/` monorepo already has a Flutter `mobile/` app. We chose to build a *native* iOS surface alongside it.

**Why:** the Flutter app's first-paint p95 was uncomfortable on older devices (≥ 1.2s) and its Cupertino styling drifted from the platform on iOS 17+ (no `ContentUnavailableView`, no native `.refreshable`, no SF Symbols animation). Native SwiftUI gets us platform-correct UX, free dark mode, and SwiftUI Previews for design iteration.

**Cost:** we now maintain two clients. Mitigated by sharing the same NestJS API surface — the iOS app does not require any backend changes.

---

## ADR-002 · Zero third-party dependencies

**Date:** 2026-05
**Status:** Accepted

No SPM packages. No CocoaPods. No Carthage. Everything is Apple frameworks + Swift stdlib.

**Why:**
- The demo loop is small enough that Alamofire / Kingfisher / SwiftLog give us nothing we couldn't write in <50 lines.
- A clean dependency graph is an interview talking point ("here's how I think about coupling").
- No CVE surface area, no `Package.resolved` churn, no `pod install` step in onboarding.

**When this stops being true:** image upload (we'll need a multipart helper) or WebSocket realtime (we'll probably reach for `Starscream` or roll our own `URLSessionWebSocketTask`).

---

## ADR-003 · Keychain for tokens, not UserDefaults

**Date:** 2026-05
**Status:** Accepted, replaces prototype behavior

The initial prototype stored access tokens in `UserDefaults` (plaintext, backed up to iCloud by default). We migrated to Keychain with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`.

**Why:** baseline security expectation for any app that holds auth credentials. `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` means tokens are inaccessible while the device is locked AND don't migrate to a new device on restore — even if the user is breached on one device, the credentials don't follow them.

**Migration:** `TokenStore.init()` runs a one-time pull from `UserDefaults` → Keychain, marked complete by `hm_keychain_migration_v1`. Users upgrading from the prototype do not get logged out.

---

## ADR-004 · Light MVVM (selective ViewModels)

**Date:** 2026-05
**Status:** Accepted

The framework's "no business logic in UI" rule pushes toward MVVM, but doing it on all 26 views was 2× the work for diminishing returns on the long-tail screens. We extracted ViewModels for:

- `FeedViewModel` — non-trivial load + create flow
- `ExploreViewModel` — optimistic follow/unfollow with revert-on-failure
- `ChatViewModel` — draft state + send + auto-scroll

Long-tail screens (Polls, Q&A, Bookmarks, …) keep inline `@State` because their load logic is a one-liner. They're tracked in [roadmap.md](roadmap.md) for promotion when they grow real logic.

**Why this is okay:** the View → Service direct call in a long-tail screen is still testable (mock the `APIService` singleton), still uses async/await, still routes through the same 401 handler. The lift to add a VM later is mechanical, not architectural.

---

## ADR-005 · Defensive multi-key response wrappers

**Date:** 2026-05
**Status:** Accepted

The NestJS backend was built incrementally and different endpoints return slightly different list shapes (`{ posts: [...] }`, `{ items: [...] }`, `{ data: [...] }`, or a bare array). Instead of fixing the backend, we defended on the client.

Each wrapper:

```swift
struct PostsResponse: ListResponse {
    let posts: [Post]?
    let data:  [Post]?
    let items: [Post]?
    var resolved: [Post] { posts ?? data ?? items ?? [] }
}
```

Plus a single `APIService.getList(_:path:)` helper that falls back to a bare array if the wrapper decode fails.

**Why client-side, not server-side:** the backend is shared with the Next.js web app and the Flutter app — schema normalization would mean a coordinated three-way change. A one-line `ListResponse` conformance per model is cheaper.

**Future:** normalize when we add OpenAPI codegen for client SDKs.

---

## ADR-006 · ATS scoped to localhost only

**Date:** 2026-05
**Status:** Accepted, replaces prototype behavior

The prototype had `NSAllowsArbitraryLoads = true` — App Store reviewer red flag and unnecessary attack surface.

Replaced with:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>localhost</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key><true/>
            <key>NSIncludesSubdomains</key><true/>
        </dict>
    </dict>
</dict>
```

Production hosts are required to be HTTPS. Localhost is exempted so the Debug scheme can talk to the local NestJS API without TLS setup.
