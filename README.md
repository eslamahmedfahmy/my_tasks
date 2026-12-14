# my_tasks

A small to-do app: a horizontal date strip, the tasks saved for the selected day, a light and dark toggle, and
an add-task screen with start and end times.

![Home](docs/screenshots/home.png)

Tasks are stored on the device with Hive. No account, no network, no key.

## Run it

```bash
flutter pub get
flutter run            # or: flutter run -d chrome
```

## Project layout

```
lib/main.dart                 app entry point, the theme switch and the Hive access
lib/Screens/home_screen.dart  the date strip, the task list, the empty state
lib/Screens/add_task_screen.dart  the add-task form
lib/constances/colors.dart    the shared colours
test/                         tests for the task query the home screen uses
web/                          web target, used for the screenshot above
```

## Verification

| Check | Command | Result |
| --- | --- | --- |
| Static analysis | `flutter analyze` | No issues found (26 before) |
| Tests | `flutter test` | 2 tests passed |
| Web build | `flutter build web --release` | Built `build/web` |
| Screenshot | headless Chrome at 390x844 against that build | `docs/screenshots/home.png` |
| Android APK | `flutter build apk --debug` | Run by GitHub Actions on every push and pull request |

What the branch changed to get there:

- The Material import moved to `material_ui` in every file, `withOpacity` became `withValues(alpha:)`,
  `print` became `debugPrint`, and the snake_case renames are done with their usages (`Home_Screen.dart` to
  `home_screen.dart`). Two `BuildContext` uses after an `await` are now guarded with `context.mounted`, and the
  private `_ThemingAppState` is public so `ThemingApp.of` no longer returns a private type.
- The `horizontalcalender` dependency is gone. It pins `intl ^0.17.0`, which cannot resolve next to
  `material_ui`'s `intl ^0.20.2`, and its only use in the code was inside a commented-out block.
- A real bug fixed: the calendar strip's day cells are `InkWell`s with no `Material` ancestor, so they were
  built without one. A `Material` now wraps the screen body.
- `flutter test` cannot build the home screen on this Flutter version: `date_picker_timeline`'s day cells are
  `InkWell`s inside a sliver, and the test binding's lookup boundary refuses to find the `Material` above them,
  so the build throws "No Material widget found". The app renders fine, as the screenshot shows, so the tests
  cover the task query the screen relies on (`getTask` for a date, and that a saved task keeps its Hive key so
  the screen can delete it) rather than the widget tree.
- `win32` is pinned to 5.15.0 in `dependency_overrides`: the 4.1.4 that `path_provider_windows` pulls in
  uses `UnmodifiableUint8ListView`, which this Dart SDK removed, and the Android build compiles the Dart code, so
  the APK step failed on a Windows-only package.
- Android was on the 2022 Gradle setup, which current Flutter refuses to build, so the APK step would have
  failed. Moved to Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with the same applicationId and namespace.
- MIT LICENSE, the CI workflow and a `.gitignore`.

## Known issues

- The date header is now set to today on first build (it used to show a hard-coded "January 1, 2023" until a
  date was picked), and it wraps to two lines on a 390dp screen rather than pushing the "+ Add Task" button off
  the edge.
- The add-task screen does not check that the end time is after the start time.

Not verified: the Android APK beyond what CI runs, and nothing was tested on a physical device.
