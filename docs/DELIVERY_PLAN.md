# Gito delivery plan

This source tree is the original `Git-main.zip` project. Work is intentionally delivered in two substantial phases.

## Phase 1 — foundation and data reliability

Implemented in this delivery:
- App lifecycle-aware synchronization: first launch after account metadata is ready, app resume, and navigation tab changes.
- A single-flight sync coordinator prevents concurrent duplicate sync jobs.
- A 45-second minimum interval prevents excessive account-level refreshes unless explicitly forced.
- Initial account-level refresh requests GitHub profile, repositories, and rate-limit data in parallel.
- Repository metadata and rate-limit snapshots are persisted to the existing SQLite database.
- Repository refresh preserves the local `favorite` field.
- Namespaced JSON `LocalCache` helper supports optional TTL and expired-entry pruning.
- Sync status model provides UI-ready states for idle, syncing, success, offline/error handling.

## Phase 2 — complete product experience

The second delivery is reserved for:
- Full screen-by-screen premium UI redesign and duplicate-flow cleanup.
- Complete Bangla/English localization, including settings and persisted language choice.
- Contextual Help Center with a detailed guide for every feature.
- Screen-level cache-first repositories and targeted revalidation for branches, trees, file contents, commits, PRs, issues, Actions, releases, and artifacts.
- Offline states, sync status surfaces, manual sync controls, and cache/storage management UI.
- Feature completeness audit, accessibility, responsive layouts, tests, and release validation.

## Sync behavior and constraints

Gito has no application backend. GitHub remains the source of truth. Local SQLite is a cache, not a second source of truth. The app can refresh when opened, resumed, or when a top-level section is entered. Without a backend or GitHub webhook subscription service, the app cannot receive an instantaneous push notification for every remote change while it is idle. Freshness is achieved through foreground revalidation and explicit refresh.

The current coordinator intentionally performs account-level profile/repository/rate-limit synchronization. It does not yet claim to refresh every feature's detail data on every screen; that is part of Phase 2. The 45-second throttle is process-local. Tokens remain in the existing secure storage and are never written to SQLite or the JSON cache.

## Validation

The project archive is structurally checked. A Flutter/Dart SDK is required to run `flutter pub get`, `dart format`, `flutter analyze`, tests, and Android release builds; those commands are not available in this execution environment.
