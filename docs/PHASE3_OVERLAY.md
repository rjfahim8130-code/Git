# Gito Phase 3 — Reliability & Security Overlay

This is a patch ZIP. Apply Phase 1, then Phase 2, then this overlay to the same
`Git-main/` directory. When asked, overwrite the listed replacement file.

## Included

- `lib/core/storage/cache_policy.dart`: centralized, account-scoped cache key
  convention and resource-specific TTL guidance. It explicitly prevents cached
  data from authorizing write operations.
- `lib/core/security/token_guard.dart`: expands diagnostic redaction to common
  `access_token`, `refresh_token`, `token`, and `client_secret` fields.
- Tests for credential redaction, cache key isolation/TTL policy, and GitHub
  rate-limit header parsing/safety margin.

## Integration notes

`CachePolicy` is a policy/helper foundation; existing repositories are not
silently rewritten to use it. Migrate each repository cache key and TTL in a
separate reviewed change, preserving current DAO schema and invalidation rules.
Never cache OAuth credentials, request authorization headers, or private keys.
Never use stale cached data to execute create/update/delete/dispatch operations.
All write actions must make a fresh authenticated API request and surface
GitHub's response to the user.

## Merge & verification

1. Extract Phase 1 into a clean folder.
2. Extract Phase 2 over it.
3. Extract this ZIP over the same folder and overwrite `token_guard.dart`.
4. Run `dart format lib test`, `flutter pub get`, `flutter analyze`, and
   `flutter test` from `Git-main/`.
5. Review the analyzer output and manually test account switching, offline
   browsing, token export, and write actions before release.

No new package dependency, server, analytics SDK, or permission is added.
This package has been ZIP-integrity checked only; Flutter compilation and tests
must be run in a Flutter SDK environment before release.
