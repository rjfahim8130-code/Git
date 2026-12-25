# Gito — GitHub Developer Toolkit (Final)

Mobile-first GitHub client for Android. **No backend.** Device talks directly to the GitHub REST API using your Personal Access Token. All data is local (Secure Storage + SQLite + files).

**Version:** 2.1.0 (Phase 1 + 2 + 3 merged)

## What is included

| Layer | Status |
|-------|--------|
| GitHub API (repos, branches, push, explorer, editor, commits, PR, issues, tags, releases, compare, Actions) | ✅ |
| Smart Sync (app start, resume, tab change, 45s throttle, profile/repos/rate-limit) | ✅ |
| Localization foundation (BN / EN / System) + Settings + Help Center | ✅ |
| Expanded BN/EN strings for navigation & common UI | ✅ |
| Cache policy (account-scoped keys, TTL, no cache for writes) | ✅ |
| TokenGuard (redact tokens from logs/exports) | ✅ |
| Local SQLite cache (12 tables) + Secure Storage for tokens | ✅ |
| Unit tests (localization, cache policy, token guard, rate limiter, widget) | ✅ |
| CI workflow (analyze + test + release APK) | ✅ |

## Build

```bash
flutter pub get
dart run flutter_launcher_icons   # needs assets/icon/gito_icon.png
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

## Token scopes

| Feature | Classic PAT | Fine-grained |
|---------|-------------|--------------|
| Repos / contents / branches | `repo` | Contents R/W, Metadata R |
| Actions | `workflow` | Actions R |
| Delete repository | `delete_repo` | Administration R/W |
| Issues / PRs | `repo` | Issues R/W, PRs R/W |

## Architecture

Local-first + cloud-freshness:

1. App opens → load SQLite / prefs / secure tokens  
2. Automatic initial sync (profile, repos, rate limit)  
3. Screen entry / tab change → light sync with 45s throttle  
4. Cache-first UI where available; force refresh on pull-to-refresh  
5. Offline reads use cached data; **writes always need network**

## Language

Settings → Appearance & language → System / বাংলা / English.

Help Center and Settings are fully localized. Navigation and common labels use `AppStrings`. Remaining feature screens still contain some hard-coded English and will continue to migrate to `context.strings.*`.

## Merge history

This package already merges:

1. **Phase 1 Foundation** — full app + SyncCoordinator  
2. **Phase 2 Overlay** — localization + Help Center + Settings  
3. **Phase 3 Overlay** — CachePolicy + TokenGuard + tests  

No extra overlay steps are required.

## Limits

- Contents API ~1 MB per file in editor  
- Compare API ≤ 300 files  
- ZIP upload: 50 MB compressed / 150 MB uncompressed / 5,000 entries  
- Background push is session-bound (keep app open)  
- No GitHub webhooks → no instant remote push notifications  

## License

Personal project. No license declared.
