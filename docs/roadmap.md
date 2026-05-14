# Roadmap

Ordered by impact-per-hour, not chronology.

## Now (next 1–2 sessions)

- [ ] **Image upload pipeline.** Add `PhotosPicker` → presigned-URL upload to S3 → attach `imageUrl` on Post. Unblocks the `PostCardView` image renderer (already shipped, just no images to render).
- [ ] **Profile detail screen.** Tap a `MatchCard` → push a `ProfileDetailView` that shows full bio, mutual interests, and follow/message CTAs. Currently the card is end-of-line.
- [ ] **Tests target.** `HuskyMingleTests/` with `URLProtocol`-mocked `APIService`. Decode happy/error paths for every wrapper.

## Next

- [ ] **WebSocket-backed chat.** Replace `loadMessages` poll-on-appear with a `URLSessionWebSocketTask` to the existing Socket.io gateway. Live typing indicators come for free.
- [ ] **Sign in with Apple.** Bundle ID `com.huskymingle.app` already supports it; just needs `ASAuthorizationController` wiring + a `/auth/apple` route on the backend.
- [ ] **Promote long-tail screens to ViewModels.** Polls, Q&A, Communities, Bookmarks, Marketplace. Pure mechanical lift; deferred until they grow real logic.
- [ ] **Push notifications.** APNs cert, `UNUserNotificationCenter` registration, `/devices` endpoint to store tokens.

## Later

- [ ] **Offline cache.** SwiftData persistence for Feed + Conversations so the app opens warm.
- [ ] **Image caching.** Replace `AsyncImage` with an `NSCache`-backed loader.
- [ ] **Analytics + crash reporting.** Stub `Analytics.track(event:)` calls behind a protocol so the host app can swap in Mixpanel/Amplitude.
- [ ] **Localization.** All user-facing strings → `Localizable.strings`. Pull from existing `interestOptions` / `languageOptions` arrays first.
- [ ] **iPad layout.** `NavigationSplitView` for the master-detail surfaces (Feed + Post, Conversations + Chat).

## Won't do (yet)

- ❌ **Video upload.** Reels/Live screens are list-only MVPs. Adding video upload doubles backend storage + bandwidth and isn't on the demo path.
- ❌ **In-app purchase.** No monetization story today.
- ❌ **Cross-platform Catalyst build.** SwiftUI on macOS still has too many `.onChange` / `.toolbar` quirks for the cost.
