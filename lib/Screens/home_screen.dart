import 'package:date_picker_timeline/date_picker_widget.dart';
// date_picker_timeline's legacy InkWell needs the matching Material ancestor.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Material;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_tasks/Screens/add_task_screen.dart';
import 'package:my_tasks/constances/colors.dart';
import 'package:my_tasks/main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  late DateTime _stripStart = _selectedDate;

  Future<void> _addTask() async {
    final savedDate = await Navigator.of(context).push<DateTime>(
      MaterialPageRoute(builder: (_) => AddTask(initialDate: _selectedDate)),
    );
    if (!mounted || savedDate == null || savedDate == _selectedDate) return;
    setState(() {
      _selectedDate = savedDate;
      _stripStart = savedDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = ThemingApp.of(context);
    final dateLabel = DateFormat.yMMMMd().format(_selectedDate);
    final isToday = DateUtils.isSameDay(_selectedDate, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Switch theme',
          onPressed: app.changeMode,
          icon: Icon(app.isMode ? Icons.nightlight_round : Icons.sunny),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dateLabel,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (isToday)
                        Text('Today',
                            style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: _addTask,
                  style: FilledButton.styleFrom(backgroundColor: myBlue),
                  child: const Text('+ Add Task'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          legacy.Material(
            color: Colors.transparent,
            child: DatePicker(
              _stripStart,
              key: ValueKey(_stripStart),
              width: 72,
              height: 92,
              initialSelectedDate: _selectedDate,
              selectionColor: myBlue,
              selectedTextColor: Colors.white,
              onDateChange: (date) => setState(() => _selectedDate = date),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Box<dynamic>>(
              valueListenable: app.tasksRef.listenable(),
              builder: (context, box, child) {
                final tasks = app.getTask(date: dateLabel);
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/—Pngtree—blue mobile phone layout free_4404519.png',
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        const Text('No tasks for this date.'),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final description = task['description'] as String?;
                    return Card(
                      child: ListTile(
                        title: Text(task['title'] as String? ?? ''),
                        subtitle: description == null || description.isEmpty
                            ? null
                            : Text(description),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
