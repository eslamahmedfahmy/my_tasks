import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_tasks/main.dart';

class AddTask extends StatefulWidget {
  const AddTask({super.key, required this.initialDate});

  final DateTime initialDate;

  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date = widget.initialDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _saving = false;

  String get _dateLabel => DateFormat.yMMMMd().format(_date);

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2023),
      lastDate: DateTime(2090, 12, 31),
    );
    if (!mounted || selected == null) return;
    setState(() => _date = selected);
  }

  Future<void> _pickTime({required bool start}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: (start ? _startTime : _endTime) ?? TimeOfDay.now(),
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (start) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  static int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final start = _startTime;
    final end = _endTime;
    final messenger = ScaffoldMessenger.of(context);
    if (start != null && end != null && _minutes(end) <= _minutes(start)) {
      messenger.showSnackBar(const SnackBar(
        content: Text('End time must be after start time.'),
      ));
      return;
    }
    setState(() => _saving = true);
    try {
      await ThemingApp.of(context).addTask(
        title: _title.text.trim(),
        description: _note.text.trim(),
        startData: start?.format(context) ?? '',
        endData: end?.format(context) ?? '',
        date: _dateLabel,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(const SnackBar(
        content: Text('Could not save the task. Try again.'),
      ));
      return;
    }
    if (mounted) Navigator.of(context).pop(_date);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_saving,
        child: Scaffold(
          appBar: AppBar(title: const Text('Add Task')),
          body: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a task title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _note,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Date'),
                  subtitle: Text(_dateLabel),
                  onTap: _saving ? null : _pickDate,
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Start time'),
                  subtitle: Text(_startTime?.format(context) ?? 'Optional'),
                  onTap: _saving ? null : () => _pickTime(start: true),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('End time'),
                  subtitle: Text(_endTime?.format(context) ?? 'Optional'),
                  onTap: _saving ? null : () => _pickTime(start: false),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Saving…' : 'Create Task'),
                ),
              ],
            ),
          ),
        ),
      );
}
