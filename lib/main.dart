import 'package:material_ui/material_ui.dart';
import 'package:my_tasks/Screens/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('Tasks');
  runApp(const ThemingApp());
}

class ThemingApp extends StatefulWidget {
  const ThemingApp({super.key});

  static ThemingAppState of(BuildContext context) =>
      context.findAncestorStateOfType<ThemingAppState>()!;
  @override
  State<ThemingApp> createState() => ThemingAppState();
}

class ThemingAppState extends State<ThemingApp> {
  bool isMode = true;

  void changeMode() => setState(() => isMode = !isMode);

  final tasksRef = Hive.box('Tasks');

  Future<void> addTask({
    required String title,
    required String description,
    required String startData,
    required String endData,
    required String date,
  }) async {
    await tasksRef.add({
      'title': title,
      'description': description,
      'startDate': startData,
      'endDate': endData,
      'date': date,
    });
  }

  List<Map<String, dynamic>> getTask({required String date}) {
    final tasks = <Map<String, dynamic>>[];
    for (final key in tasksRef.keys) {
      final task = tasksRef.get(key);
      if (task is Map && task['date'] == date) {
        tasks.add({
          'key': key,
          'title': task['title'],
          'startDate': task['startDate'],
          'endDate': task['endDate'],
          'description': task['description'],
        });
      }
    }
    return tasks;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: isMode ? ThemeMode.light : ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
