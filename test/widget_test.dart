import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:my_tasks/main.dart';

// A widget test cannot build the home screen on this Flutter version: the
// calendar strip comes from date_picker_timeline, whose day cells are InkWells
// with no Material ancestor inside the test's lookup boundary, so the build
// throws "No Material widget found". The app itself renders fine (see the
// screenshot in the README), so the tests cover the query the screen relies on.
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

  test('getTask returns only the tasks saved for that date', () {
    box.add({
      'title': 'Buy milk',
      'description': 'two litres',
      'startDate': '09:00',
      'endDate': '10:00',
      'date': 'December 14, 2026',
    });
    box.add({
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

  test('a saved task keeps its key so the screen can delete it', () async {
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
}
