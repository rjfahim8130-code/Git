# Gito

A mobile-first GitHub client for Android. **No backend.** Every action goes
directly from your device to the GitHub REST API using your Personal Access
Token. All data is stored locally on the device.

**Version:** 2.0.0

## Features

- **Repositories** — browse, search, favorites, create, rename, delete
- **Branches** — list, switch, create, delete (protected guard)
- **Push** — ZIP / files / folder upload, pre-push review, dedupe, concurrent upload, single commit
- **Explorer** — file tree, search, bulk delete, editor with draft auto-save, Markdown preview
- **Commits** — history, details, diff viewer
- **Pull Requests** — list, details, create, review, comment, merge
- **Issues** — list, create, edit, close, comments, labels
- **Tags & Releases** — list and create
- **Compare** — diff two refs
- **Build Center** — workflow runs, jobs, steps, cancel, re-run, dispatch, logs, artifacts
- **Security** — tokens in Secure Storage only; redaction; safe metadata export

## Requirements

- Flutter 3.29.x
- Android SDK + NDK 27.0.12077973

## Build

```bash
flutter pub get
dart run flutter_launcher_icons
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## GitHub Token

Create a Personal Access Token with the scopes your features need:

| Feature | Classic PAT | Fine-grained PAT |
|---------|-------------|------------------|
| Repos, contents, branches | `repo` | Contents: R/W, Metadata: R |
| Actions | `workflow` | Actions: R |
| Delete repository | `delete_repo` | Administration: R/W |
| Issues / PRs | `repo` | Issues: R/W, Pull requests: R/W |

Add it in the app: Settings → Manage Accounts → Add Account.

## Storage

- Secure Storage — tokens
- SQLite — repos, branches, tree, files, commits, uploads, downloads, activity, drafts
- SharedPreferences — settings, favorites, last session
- Documents — workflow logs
- Downloads — artifacts (APK etc.)

## Limits

- No offline writes — push/delete/edit require network.
- Background upload — session-bound; keep the app open during push.
- Max ZIP — 50 MB compressed, 150 MB uncompressed, 5,000 entries, 20 MB per file.
- Contents API — 1 MB per file in the editor.
- Compare API — 300 files max.
- Artifact/log — expires per GitHub retention.

## Testing

```bash
# Unit + widget tests
flutter test

# Live integration (read-only, real GitHub)
GITO_LIVE_TOKEN=ghp_xxx \
GITO_LIVE_REPO=owner/repo \
flutter test test/integration/github_live_test.dart
```

## Security

- Tokens never leave the device.
- No telemetry, analytics, or crash reports.
- No export includes tokens (see SecureExport).

## Documentation

- `docs/ARCHITECTURE.md` — layers, storage, cache, rate limits
- `docs/API_USAGE.md` — endpoints, scopes, rate budget
- `CHANGELOG.md` — version history

## License

Personal project. No license declared.
