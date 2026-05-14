# Limitations

Honest accounting of what doesn't work yet. Roadmap items in [roadmap.md](roadmap.md).

## Surfaces

| Surface | What's there | What's missing |
|---|---|---|
| **Gaming** | List of sessions, host, player count | No "join" flow, no match state, no leaderboard |
| **Audio Rooms** | List of live rooms, host, topic, listener count | No WebRTC session, no mic toggle, no participant grid |
| **Reels** | List with caption/likes/comments | No video player (no `AVPlayer`), no scrubber, no preload |
| **Live** | List of active streams + viewer count | No video player, no live chat |

These surfaces are wired to the backend's list endpoints and render with proper empty/error states. They were kept to demonstrate the scaffolding pattern and to honor the parent product spec — but they are explicitly **MVP list-only**, not finished features.

## Client-side demo features

These ship fully functional in the iOS app but don't have backend persistence yet. They demo the end-to-end UX so the view layer is finished before the API catches up.

| Feature | Where state lives | What's needed for prod |
|---|---|---|
| **Stories** | JPEGs in `Documents/stories/`, metadata in `UserDefaults`, 24h reap via `StoriesStore.reapExpired()` | Backend endpoint for upload + signed-URL fetch; `StoriesStore` internals swap, views unchanged |
| **Circles** (private groups) | JSON-encoded `[HMCircle]` in `UserDefaults` via `CirclesStore` | Backend many-participant conversation model; group chat with read receipts |
| **NEU Courses** | Bundled `neu_courses.json` (50 real courses); enrollment toggle via `@AppStorage` | Backend course API; cross-device enrollment state; instructor-side controls |
| **Mode switcher** (`Study/Project/Friend/Network`) | `@AppStorage("hm_current_mode")` | Mode-aware match scoring and feed filtering server-side |

These features are explicitly device-local — they don't sync across installs.

## Cross-cutting

- **No image upload to backend.** `Post` and `MarketplaceItem` have an `imageUrl` field that the renderer respects, but there's no client-side picker / upload flow yet for those surfaces. Stories use a local `Documents/` JPEG path that isn't shared with the backend. Avatars fall back to initials.
- **No realtime.** Chat is pull-on-appear. The backend has a Socket.io gateway but the iOS client does not subscribe to it. Typing indicators / live message arrival not implemented.
- **No push notifications.** No APNs cert, no `UNUserNotificationCenter` registration. The Notifications tab shows a pull-fetched list, not push deliveries.
- **No offline cache for backend data.** Every screen fetches fresh on `.task`. Cold launch without network shows the error state on every backend-backed tab. (Stories / Circles / Courses still render because they're device-local.)
- **No pagination.** Lists return 20 items max (`?limit=20`). No infinite scroll, no cursor pagination.
- **Threaded comments are one-level via API.** The UI is built for arbitrary depth (Reddit-style expandable nodes) — when the backend supports deeper threading, the view doesn't change, only the recursive splice in `PostDetailViewModel` does.
- **No analytics or crash reporting.** No Mixpanel/Amplitude/Sentry hookup.
- **No localization.** UI strings are inline English.
- **No automated tests.** Quality is gated by `xcodebuild build` + manual smoke testing. Tests target is the next deliverable on the roadmap.

## Backend dependencies

The iOS client assumes the companion NestJS backend is running and seeded. The Debug scheme talks to `http://localhost:3001` — if the backend isn't up, every screen renders its error state (which is correct behavior but obvious to a demo viewer).

Demo-grade features (Stories, Circles, NEU Courses, Mode switcher) work without the backend — they're a deliberate client-side seam.
