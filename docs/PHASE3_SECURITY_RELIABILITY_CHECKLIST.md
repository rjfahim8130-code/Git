# Security & reliability release checklist

## Credentials
- [ ] GitHub tokens exist only in platform secure storage.
- [ ] No token, Authorization header, private key, or secret appears in SQLite,
      SharedPreferences, cache payloads, crash reports, or exported diagnostics.
- [ ] Verify redaction for classic tokens, fine-grained tokens, Bearer, Basic,
      access_token, refresh_token, token, and client_secret values.
- [ ] Revoke and replace any credential that was ever committed or shared.

## Offline and cache correctness
- [ ] Every cache key includes the active account identity.
- [ ] Switching accounts immediately invalidates visible account-specific state.
- [ ] Show cached content as stale/offline, not as freshly synchronized.
- [ ] Expired entries are pruned without deleting user-authored drafts.
- [ ] Cached content is never used to authorize a write or workflow dispatch.
- [ ] Pull-to-refresh bypasses TTL where the user explicitly requests refresh.

## GitHub API and resilience
- [ ] Respect X-RateLimit-Remaining and X-RateLimit-Reset.
- [ ] Avoid retrying non-idempotent writes automatically.
- [ ] Use bounded backoff for safe GET retries and honor Retry-After.
- [ ] Handle 401, 403/rate-limit, 404, 409, 422, and network timeout distinctly.
- [ ] Prevent duplicate in-flight requests for the same account/resource.

## Release gate
- [ ] `dart format lib test` has no diff.
- [ ] `flutter analyze` has no errors; review all warnings.
- [ ] `flutter test` passes on supported CI.
- [ ] Build and install a release APK on a real Android device.
- [ ] Test dark/light theme, Bengali/English, small screens, and large text.
- [ ] Test account switch, offline mode, cache clear, export, upload, and PR flows.
