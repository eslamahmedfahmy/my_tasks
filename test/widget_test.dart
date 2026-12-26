import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_tasks/Screens/home_screen.dart';
import 'package:my_tasks/main.dart';

void main() {
  late Directory dir;
  late Box<dynamic> box;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('my_tasks_test');
    Hive.init(dir.path);
    box = await Hive.openBox('Tasks');
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() async {
    await box.clear();
  });

  test('getTask returns only the tasks saved for that date', () async {
    await box.add({
      'title': 'Buy milk',
      'description': 'two litres',
      'startDate': '09:00',
      'endDate': '10:00',
      'date': 'December 14, 2026',
    });
    await box.add({
      'title': 'Call the dentist',
      'description': '',
      'startDate': '11:00',
      'endDate': '11:30',
      'date': 'December 15, 2026',
    });

    final state = ThemingAppState();
    final today = state.getTask(date: 'December 14, 2026');

    expect(today, hasLength(1));
    expect(today.first['title'], 'Buy milk');
    expect(today.first['description'], 'two litres');
    expect(state.getTask(date: 'December 16, 2026'), isEmpty);
  });

  test('a stored task retains its Hive key', () async {
    final key = await box.add({
      'title': 'Water the plants',
      'description': '',
      'startDate': '08:00',
      'endDate': '08:15',
      'date': 'December 14, 2026',
    });

    final state = ThemingAppState();
    final found = state.getTask(date: 'December 14, 2026');

    expect(found, hasLength(1));
    expect(found.first['key'], key);
  });

  testWidgets('saved tasks for today show without tapping the calendar',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => box.add({
          'title': 'Already saved',
          'description': 'First screen',
          'date': DateFormat.yMMMMd().format(DateTime.now()),
        }));
    await tester.pumpWidget(const ThemingApp());
    await tester.pumpAndSettle();
    expect(find.text('Already saved'), findsOneWidget);
  });

  testWidgets('create waits for storage, then returns to the same home screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ThemingApp());
    await tester.pumpAndSettle();
    final original = tester.state(find.byType(HomeScreen));
    await tester.tap(find.text('+ Add Task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Task'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a task title'), findsOneWidget);
    expect(box.isEmpty, isTrue);
    await tester.enterText(find.byType(TextFormField).first, 'New task');
    await tester.runAsync(() async {
      final saved = box.watch().first;
      await tester.tap(find.text('Create Task'));
      await saved;
      await box.flush();
    });
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(HomeScreen)), same(original));
    expect(find.text('New task'), findsOneWidget);
    expect(box.length, 1);
  });
}
