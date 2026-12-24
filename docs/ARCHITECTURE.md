# Gito Architecture

## Core Principle

**No backend.** Every operation goes directly from device → GitHub REST API.
All storage is local (Secure Storage + SQLite + files).

## Layered Architecture

```
┌─────────────────────────────────────────────┐
│  Screens (features/*/xxx_screen.dart)       │
├─────────────────────────────────────────────┤
│  Providers (Riverpod)                       │
├─────────────────────────────────────────────┤
│  Repositories (features/*/data/*_repository)│
├─────────────────────────────────────────────┤
│  GitHubApi + Extensions   │   DAOs          │
├───────────────────────────┴─────────────────┤
│  Dio + Interceptor (retry, rate) │ SQLite   │
└─────────────────────────────────────────────┘
```

## Request Flow (example: push files)

1. `UploadScreen` collects `List<PushFile>` (from ZIP/files/folder).
2. `UploadRepository.buildPlan()` calls API:
   - `getBranchCommitSha` → `getCommitTreeSha` → `getRecursiveTree`
   - Caches tree in `tree_items`
3. `UploadClassifier.classify()` computes local git-blob SHAs and compares:
   - New / Modified / Unchanged / Conflict
4. Pre-push review shown to user.
5. On confirm, `UploadRepository.push()`:
   - Dedupes blobs by content hash
   - Uploads unique blobs concurrently (4–6 via `runWithConcurrency`)
   - Builds tree entries → creates tree → creates commit → updates ref
   - Records upload in SQLite + activity log
   - Invalidates tree cache

## Storage Layers

### 1. Secure Storage
Tokens only (`flutter_secure_storage`, EncryptedSharedPreferences on Android).
No SQLite/prefs/files ever touch tokens.

### 2. SharedPreferences
Settings, theme, favorites (mirrored in SQLite for querying), last repo/branch, active account id.

### 3. SQLite (12 tables, 10 indexes)
- **Cache tables**: `repos`, `branches`, `tree_items`, `file_cache`, `commits`, `commit_files`, `kv_cache`
- **History tables**: `uploads`, `downloads`, `activity`
- **User data**: `accounts` (metadata only — no token), `editor_drafts`

### 4. Files
- `Documents/gito/logs/` — downloaded workflow logs
- `Downloads/gito/` — user-facing artifacts (APK etc.)

## Cache Strategy

**Stale-while-revalidate**: UI shows cached data instantly, refreshes in background.
- Repos: TTL 5 min
- Branches: TTL 5 min
- Tree: TTL 2 min (invalidated on push/edit/delete)
- Files: TTL 5 min
- Commits: TTL 2 min

## Rate Limit Handling

`RateLimiter` tracks `X-RateLimit-Remaining`, `-Limit`, `-Reset` from every response.
- `isLow` (<1000), `isCritical` (<100), `isExhausted` (==0)
- `canAfford(n, margin)` — used by bulk operations (push) before starting
- `RateBanner` widget shows warning when low
- Dashboard shows remaining budget

`RetryPolicy`:
- 429 / 403-rate: retry up to 2 with backoff
- 5xx / connection errors: retry once for GET/HEAD
- 401/403-scope/404/409/422: no retry, mapped to friendly message

## Error Handling

`GitHubErrors.friendly()` maps DioException + status codes to Bengali/English
user-readable messages.

## Security Model

- **Token isolation**: only `SecureStorage` access is in `AccountStore`. No other code touches tokens.
- **Redaction**: `TokenGuard.redact()` sanitizes any string before logging/export.
- **Safe export**: `SecureExport.accountsMetadata()` refuses to export if any token pattern is detected.
- **No telemetry**: no analytics, crash reporting, or network calls except GitHub.
- **No backend**: nothing to compromise server-side.

## Feature Modules

| Module | Purpose |
|--------|---------|
| `accounts` | GitHub PAT management (secure storage) |
| `dashboard` | Home — active repo, rate limit, greeting |
| `repositories` | Repo list, branches, repo/branch CRUD |
| `upload` | ZIP/files/folder push with pre-push review |
| `explorer` | Recursive tree browser, search, bulk delete |
| `editor` | File editor with draft auto-save |
| `commits` | Commit history + detail with diff |
| `git_tools` | PR, Issues, Tags, Releases, Compare |
| `actions` | Build Center — runs, jobs, artifacts, dispatch |
| `settings` | Theme, storage, downloads history |

## Navigation

- **Bottom nav (5 tabs)**: Home, Repos, Push, Explore, Builds
- **Explore tab**: two-tab shell → Files | More (Git tools)
- **Settings**: accessed via app bar icon
- **Accounts**: accessed from Settings and Dashboard
