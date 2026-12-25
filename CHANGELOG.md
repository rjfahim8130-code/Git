# Changelog

## v2.0.0 (2025-01-01)

Complete rebuild of Gito as a no-backend, direct-API mobile GitHub toolkit.

### Added

**Architecture**
- Feature-based folder structure
- Riverpod state management
- SQLite (12 tables, 10 indexes) + Secure Storage + SharedPreferences
- Direct GitHub REST API (no backend)

**Networking**
- Dio with custom interceptor (auth, rate-limit tracking, retry policy)
- RateLimiter, RetryPolicy, friendly error mapping

**Features**
- Dashboard, Repositories, Branches, Upload Engine, Explorer, Editor
- Commits, Pull Requests, Issues, Tags, Releases, Compare
- Build Center (Actions): runs, jobs, artifacts, dispatch, cancel, re-run
- Settings: theme, storage stats, download history

**Security**
- TokenGuard: redact tokens from logs/exports
- SecureExport: metadata-only export

**Tests**
- Widget, DB, path utils, upload classifier, model parsing, live integration

### Known Limitations
- Contents API 1 MB per-file limit
- Background upload does not survive app kill
- Compare API limited to 300 files
- Workflow dispatch inputs must be filled manually

## v1.0.0 (original)

Initial prototype: multi-account PAT, ZIP push, browse & delete, editor, actions.

## 2.1.0
- Added lifecycle-aware Smart Sync foundation.
- Added account-level profile, repository and rate-limit refresh.
- Persisted synchronized repository metadata and rate-limit snapshots in SQLite.
- Added TTL-aware local JSON cache helper.
