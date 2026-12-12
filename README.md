# Notice Board

A single-screen Flutter notice board for students, with bilingual notices, unread
counts, in-place expansion, and persistent read state.

## Run

```sh
flutter pub get
dart run build_runner build
flutter run
```

The UI was captured on a 720×1280 Android emulator. Screenshots are in
[`screenshots/`](screenshots/), with an about-30-second walkthrough at
[`screenshots/notice-board-demo.mp4`](screenshots/notice-board-demo.mp4).
Captures include the English list, expanded notice, failed-save rollback,
loading skeleton, empty response, load error and retry recovery, the unread
filter's caught-up view, and Bangla rendering.

On an Android emulator with the app installed, rerun the capture using
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File screenshots\record-demo.ps1`.
The script clears the app's local demo data before recording.

## Verify

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The tests cover the mock API contract, the five-second GET delay, persistence,
one-shot failures, optimistic rollback, and retry behavior.

## Design and implementation

- The notice feature follows `features/notices/{data,domain,presentation}`.
  Presentation depends on the domain repository contract; the repository owns
  the Dio-backed fake API and SharedPreferences.
- `MockNoticeApi` serves the local bilingual JSON fixture through Dio. It
  implements `GET /notices`, `GET /notices?filter=unread`,
  `POST /notices/{id}/read`, and `POST /notices/read-all`.
- GET deliberately waits five seconds so the skeleton state can be checked.
  This follows the state-verification requirement; the brief's later "about
  half a second" sentence conflicts with that explicit five-second requirement.
- The API keeps read flags in memory. Successful saves also persist read IDs
  in SharedPreferences, which are overlaid on the initial fixture after restart.
- The debug-only bug menu can fail the next load or save once. A failed read
  rolls the optimistic UI state back and presents a localized Retry snackbar.
- `riverpod_annotation` and Freezed generate providers and JSON model code.
  `easy_localization` translates interface text and notice content in English
  and Bangla. The current Flutter SDK's `material_ui` package supplies the
  Material widgets and Bengali-capable localization delegates. Light and dark
  themes use the palette and spacing tokens in `lib/app/theme/`.
- Debug builds include a demo control for returning an empty response, so the
  empty state can be verified without editing the fixture.

## Included states

- Loading skeleton (visible during the five-second fetch)
- Empty notice list
- Friendly load error with Retry
- Unread-filter empty view ("You're all caught up")
- Expanded notice and save-failure rollback

Use the debug menu to trigger load/save failures. Because this mock API reads a
local asset rather than making a network request, use "Fail next load" to
demonstrate the error and Retry flow instead of disabling internet. To show a
save rollback, arm "Fail next save" and open an unread notice or choose "Mark
all read".

## Cut / future work

Swipe gestures with undo, a production backend, real attachments, and push
notifications are not included. With more time, I would add a production API
contract test suite, stronger localization/accessibility review with students,
and integration tests on physical Android and iOS devices.

## AI usage log

The project prompts used for this implementation are recorded individually in
[`AI_PROMPTS.md`](AI_PROMPTS.md).
