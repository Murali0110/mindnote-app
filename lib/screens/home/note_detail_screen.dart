import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/note_model.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';
import 'create_note_screen.dart';
import '../../../widgets/rich_text_view.dart';
import '../../constants/app_fonts.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key});
  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  NoteModel? _note;
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_note == null) {
      final Object? args = ModalRoute.of(context)?.settings.arguments;
      if (args is NoteModel) _note = args;
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _updateNote(NoteModel updated) async {
    setState(() => _note = updated);
    final List<NoteModel> notes = await StorageService.loadNotes();
    final int index = notes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      notes[index] = updated;
      await StorageService.saveNotes(notes);
    }
  }

  Future<void> _openEditor(String route) async {
    await Navigator.pushNamed(context, route, arguments: _note);
    final notes = await StorageService.loadNotes();
    final index = notes.indexWhere((n) => n.id == _note!.id);
    if (!mounted || index == -1) return;
    setState(() => _note = notes[index]);
  }

  Future<void> _share() async {
    final NoteModel note = _note!;
    final String todoText = note.todos.isEmpty
        ? ''
        : '\n\nChecklist:\n${note.todos.map((t) => '${t.isDone ? '[x]' : '[ ]'} ${t.text}').join('\n')}';
    await SharePlus.instance.share(
      ShareParams(
        text: '${note.title}\n\n${note.desc}$todoText\n\nShared from Mindnote',
      ),
    );
  }

  Future<void> _archive() async {
    final NoteModel note = _note!;
    final List<NoteModel> notes = await StorageService.loadNotes();
    final int index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      notes[index] = note.copyWith(isArchived: !note.isArchived);
      await StorageService.saveNotes(notes);
    }
    if (!mounted) return;
    Navigator.pop(context, note.isArchived ? 'unarchived' : 'archived');
  }

  Future<void> _delete() async {
    final NoteModel note = _note!;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move to Trash?'),
        content: Text(
          'Move "${note.title}" to Trash? You can restore it later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Move to Trash',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final List<NoteModel> notes = await StorageService.loadNotes();
    final int index = notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      notes[index] = note.copyWith(isDeleted: true, deletedAt: DateTime.now());
      await StorageService.saveNotes(notes);
    }
    await NotificationService.cancelReminder(note.id.hashCode.abs() % 100000);
    if (!mounted) return;
    Navigator.pop(context, 'deleted');
  }

  Future<void> _toggleAudio() async {
    final String? path = _note?.audioPath;
    if (path == null) return;
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _player.play(DeviceFileSource(path));
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final NoteModel? note = _note;
    if (note == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Note')),
        body: const Center(child: Text('Note not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(note.category),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () =>
                _updateNote(note.copyWith(isFavorite: !note.isFavorite)),
            icon: Icon(
              note.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: note.isFavorite ? Colors.red : null,
            ),
          ),
          IconButton(
            onPressed: _archive,
            icon: Icon(
              note.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
          ),
          IconButton(onPressed: _share, icon: const Icon(Icons.share_outlined)),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') _openEditor('/edit_note');
              if (value == 'rich') _openEditor('/rich_text_editor');
              if (value == 'lock') {
                _updateNote(note.copyWith(isLocked: !note.isLocked));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Quick Edit'),
                ),
              ),
              const PopupMenuItem(
                value: 'rich',
                child: ListTile(
                  leading: Icon(Icons.text_format),
                  title: Text('Rich Text Editor'),
                ),
              ),
              PopupMenuItem(
                value: 'lock',
                child: ListTile(
                  leading: Icon(
                    note.isLocked ? Icons.lock_open : Icons.lock_outline,
                  ),
                  title: Text(note.isLocked ? 'Unlock Note' : 'Lock Note'),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Chip(
                label: Text(note.category),
                avatar: Icon(note.icon, size: 18, color: note.color),
              ),
              if (note.isLocked) ...[
                const SizedBox(width: 8),
                const Chip(
                  label: Text('Locked'),
                  avatar: Icon(Icons.lock, size: 18),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            note.title,
            style: AppFonts.style(
              note.fontFamily,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text('${note.date} · ${note.category}'),
          if (note.reminderAt != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.alarm, size: 18),
                const SizedBox(width: 6),
                Text(
                  'Reminder: ${note.reminderAt!.day}/${note.reminderAt!.month}/${note.reminderAt!.year} '
                  '${note.reminderAt!.hour.toString().padLeft(2, '0')}:${note.reminderAt!.minute.toString().padLeft(2, '0')}',
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          if (note.desc.isNotEmpty)
            RichTextView(text: note.desc, fontFamily: note.fontFamily),
          if (note.todos.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Checklist ${note.doneTodoCount}/${note.todos.length}'
              '${note.isTodoFinished ? ' - Finished' : ''}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            ...note.todos.asMap().entries.map((entry) {
              final int index = entry.key;
              final TodoItem todo = entry.value;
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: todo.isDone,
                title: Text(
                  todo.text,
                  style: TextStyle(
                    decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: todo.isDone ? const Text('Finished') : null,
                onChanged: (value) {
                  final List<TodoItem> todos = List<TodoItem>.from(note.todos);
                  todos[index] = todo.copyWith(isDone: value ?? false);
                  _updateNote(note.copyWith(todos: todos));
                },
              );
            }),
          ],
          if (note.imagePath != null && File(note.imagePath!).existsSync()) ...[
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(File(note.imagePath!), fit: BoxFit.cover),
            ),
          ],
          if (note.audioPath != null) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _toggleAudio,
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(_isPlaying ? 'Pause Voice Note' : 'Play Voice Note'),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: () async {
                final Object? result = await Navigator.push(
                  context,
                  MaterialPageRoute<NoteModel>(
                    builder: (context) => CreateNoteScreen(existingNote: note),
                  ),
                );
                if (result is NoteModel && mounted) {
                  setState(() => _note = result);
                }
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Note'),
            ),
          ),
        ],
      ),
    );
  }
}
