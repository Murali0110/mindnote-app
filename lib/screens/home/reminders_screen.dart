import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<NoteModel> _reminders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final List<NoteModel> notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _reminders = notes.where((n) => n.reminderAt != null).toList()
        ..sort((a, b) => a.reminderAt!.compareTo(b.reminderAt!));
      _loading = false;
    });
  }

  Future<void> _cancelReminder(NoteModel note) async {
    final List<NoteModel> notes = await StorageService.loadNotes();
    final int index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      notes[index] = notes[index].copyWith(clearReminder: true);
      await StorageService.saveNotes(notes);
    }
    await NotificationService.cancelReminder(note.id.hashCode.abs() % 100000);
    if (!mounted) return;
    await _loadData();
  }

  Future<void> _openNote(NoteModel note) async {
    await Navigator.pushNamed(context, '/note_detail', arguments: note);
    if (!mounted) return;
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reminders.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No reminders yet.\nOpen a note and tap the alarm icon to add one.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _reminders.length,
                itemBuilder: (context, index) {
                  final NoteModel note = _reminders[index];
                  final DateTime time = note.reminderAt!;
                  final bool isPast = time.isBefore(DateTime.now());
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isPast
                            ? Colors.grey.shade200
                            : const Color(0xFFE7E0FF),
                        child: Icon(
                          isPast
                              ? Icons.alarm_off_outlined
                              : Icons.notifications_outlined,
                          color: isPast ? Colors.grey : const Color(0xFF6C4DFF),
                        ),
                      ),
                      title: Text(
                        note.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${isPast ? 'Done · ' : ''}'
                        '${time.day}/${time.month}/${time.year} · '
                        '${time.hour.toString().padLeft(2, '0')}:'
                        '${time.minute.toString().padLeft(2, '0')}',
                      ),
                      trailing: IconButton(
                        onPressed: () => _cancelReminder(note),
                        icon: const Icon(
                          Icons.alarm_off_outlined,
                          color: Colors.red,
                        ),
                      ),
                      onTap: () => _openNote(note),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/create_note');
          if (!mounted) return;
          await _loadData();
        },
        child: const Icon(Icons.add_alarm),
      ),
    );
  }
}
