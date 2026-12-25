# Gito Phase 2 — Overlay package

This ZIP is an **overlay**, not a complete project and not a replacement for
Phase 1. It contains only Phase 2 additions/replacements.

## Merge procedure

1. Extract `Gito-Phase1-Foundation.zip` first.
2. Extract this ZIP into the same parent folder.
3. Allow files to merge; when prompted, overwrite the listed replacement files.
4. From the `Git-main/` directory run `flutter pub get`, then `dart format lib test`,
   `flutter analyze`, and `flutter test`.

## Files in this overlay

- `lib/core/localization/app_language.dart` — persisted System/Bengali/English choice.
- `lib/core/localization/app_strings.dart` — localization delegate and shared labels.
- `lib/app/app.dart` — connects selected locale to MaterialApp.
- `lib/features/help/help_center_screen.dart` — searchable categorized Help Center.
- `lib/features/settings/settings_screen.dart` — language selector and Help Center entry.
- `test/core/help_center_content_test.dart` — basic language-string tests.

## Important scope note

The language foundation and Settings/Help Center content are localized. This
does **not** yet translate every existing feature screen; remaining hard-coded
screen labels require a dedicated pass. Help articles are practical in-app
guidance and do not replace GitHub's official documentation.

No backend, analytics SDK, or additional package dependency is introduced.
GitHub credentials remain under the existing secure-storage implementation.
