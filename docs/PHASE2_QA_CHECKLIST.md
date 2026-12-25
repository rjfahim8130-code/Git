# Phase 2 QA checklist

Run these checks after merging Phase 1 and Phase 2:

- [ ] `flutter pub get`
- [ ] `dart format lib test`
- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] Launch with device language Bengali; confirm System resolves to Bengali.
- [ ] Change language to English, close/reopen app, confirm preference persists.
- [ ] Change language to Bengali, close/reopen app, confirm preference persists.
- [ ] Open Settings → Help Center; search for `token`, `upload`, and `rate`.
- [ ] Test category chips and empty search results.
- [ ] Confirm theme selection still works.
- [ ] Confirm account management and download history navigation still work.
- [ ] Clear cache; verify accounts/tokens remain intact.
- [ ] Reset local database only after confirming the warning dialog.
- [ ] Verify no token is printed in logs or stored in SQLite/preferences.

The Flutter SDK is not bundled in this archive. A successful ZIP integrity
check is not a substitute for compiling or running the Flutter tests.
