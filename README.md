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
test/                         tests for storage, first load, and creation
web/                          web target, used for the screenshot above
```

## Verification

```sh
flutter analyze
flutter test
```

Tests check that today's saved tasks appear at launch and that creating a task saves it before returning to the same calendar. CI also checks the Android debug build. Start and end times are optional; reminders and recurring tasks are not implemented.
