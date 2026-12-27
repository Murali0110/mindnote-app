import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../models/note_model.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';

class CreateNoteScreen extends StatefulWidget {
  final NoteModel? existingNote;
  const CreateNoteScreen({super.key, this.existingNote});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  final TextEditingController _todoController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final AudioRecorder _recorder = AudioRecorder();

  String _category = 'Ideas';
  bool _isFavorite = false;
  bool _isRecording = false;
  String? _imagePath;
  String? _audioPath;
  DateTime? _reminderAt;
  List<TodoItem> _todos = [];

  final List<String> _categories = [
    'Ideas',
    'Personal',
    'Work',
    'Travel',
    'Todo',
  ];

  @override
  void initState() {
    super.initState();
    final note = widget.existingNote;
    _titleController = TextEditingController(text: note?.title ?? '');
    _descController = TextEditingController(text: note?.desc ?? '');
    _category = note?.category ?? 'Ideas';
    _isFavorite = note?.isFavorite ?? false;
    _imagePath = note?.imagePath;
    _audioPath = note?.audioPath;
    _reminderAt = note?.reminderAt;
    _todos = List<TodoItem>.from(note?.todos ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _todoController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  String get _folderId {
    switch (_category) {
      case 'Personal':
        return 'personal';
      case 'Work':
        return 'work';
      case 'Travel':
        return 'travel';
      default:
        return 'ideas';
    }
  }

  IconData get _icon {
    switch (_category) {
      case 'Personal':
        return Icons.person_rounded;
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Travel':
        return Icons.flight_takeoff_rounded;
      case 'Todo':
        return Icons.checklist_rounded;
      default:
        return Icons.lightbulb_rounded;
    }
  }

  int get _colorValue {
    switch (_category) {
      case 'Personal':
        return 0xFFFF8FAB;
      case 'Work':
        return 0xFF8ECDF6;
      case 'Travel':
        return 0xFFB5E48C;
      case 'Todo':
        return 0xFFFFC94D;
      default:
        return 0xFF6C4DFF;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _imagePath = file.path);
  }

  void _showImageOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final String? path = await _recorder.stop();
      setState(() {
        _isRecording = false;
        _audioPath = path;
      });
      return;
    }

    final bool hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission is required')),
      );
      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final String path =
        '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
    setState(() => _isRecording = true);
  }

  Future<void> _pickReminder() async {
    final DateTime now = DateTime.now();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _reminderAt ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _reminderAt ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (time == null) return;

    setState(() {
      _reminderAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _addTodo() {
    final String text = _todoController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _todos.add(
        TodoItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
        ),
      );
      _todoController.clear();
    });
  }

  Future<void> _save() async {
    final String title = _titleController.text.trim();
    final String desc = _descController.text.trim();

    if (title.isEmpty && desc.isEmpty && _todos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title or content')),
      );
      return;
    }

    final DateTime now = DateTime.now();
    final NoteModel note = NoteModel(
      id: widget.existingNote?.id ?? now.millisecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Untitled Note' : title,
      desc: desc,
      category: _category,
      folderId: _folderId,
      createdAt: widget.existingNote?.createdAt ?? now,
      updatedAt: now,
      reminderAt: _reminderAt,
      colorValue: _colorValue,
      iconCode: _icon.codePoint,
      isFavorite: _isFavorite,
      imagePath: _imagePath,
      audioPath: _audioPath,
      todos: _todos,
      isPinned: widget.existingNote?.isPinned ?? false,
    );

    final List<NoteModel> notes = await StorageService.loadNotes();
    final int index = notes.indexWhere((n) => n.id == note.id);
    if (index == -1) {
      notes.insert(0, note);
    } else {
      notes[index] = note;
    }
    await StorageService.saveNotes(notes);

    final int notificationId = note.id.hashCode.abs() % 100000;
    await NotificationService.cancelReminder(notificationId);
    if (_reminderAt != null && _reminderAt!.isAfter(DateTime.now())) {
      await NotificationService.scheduleReminder(
        id: notificationId,
        title: note.title,
        body: note.desc.isEmpty ? 'Reminder from Mindnote' : note.desc,
        scheduledTime: _reminderAt!,
      );
    }

    if (!mounted) return;
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingNote != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: _categories.map((cat) {
              return ChoiceChip(
                label: Text(cat),
                selected: _category == cat,
                showCheckmark: false,
                onSelected: (selected) => setState(() => _category = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: 'Title...',
              border: InputBorder.none,
            ),
          ),
          const Divider(),
          TextField(
            controller: _descController,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Write your note...',
              border: InputBorder.none,
            ),
          ),
          const Divider(),
          const Text(
            'Checklist',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _todoController,
                  onSubmitted: (value) => _addTodo(),
                  decoration: const InputDecoration(
                    hintText: 'Add a task...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              IconButton(
                onPressed: _addTodo,
                icon: const Icon(Icons.add_circle, color: Color(0xFF6C4DFF)),
              ),
            ],
          ),
          ..._todos.asMap().entries.map((entry) {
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
                setState(() {
                  _todos[index] = todo.copyWith(isDone: value ?? false);
                });
              },
              secondary: IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => setState(() => _todos.removeAt(index)),
              ),
            );
          }),
          if (_imagePath != null && File(_imagePath!).existsSync()) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(_imagePath!),
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (_audioPath != null) ...[
            const SizedBox(height: 12),
            Chip(
              label: const Text('Voice note saved'),
              onDeleted: () => setState(() => _audioPath = null),
            ),
          ],
          if (_reminderAt != null) ...[
            const SizedBox(height: 12),
            Chip(
              avatar: const Icon(Icons.alarm, size: 18),
              label: Text(
                'Reminder: ${_reminderAt!.day}/${_reminderAt!.month} '
                '${_reminderAt!.hour.toString().padLeft(2, '0')}:'
                '${_reminderAt!.minute.toString().padLeft(2, '0')}',
              ),
              onDeleted: () => setState(() => _reminderAt = null),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              IconButton(
                onPressed: _showImageOptions,
                icon: const Icon(Icons.image_outlined),
                tooltip: 'Add Image',
              ),
              IconButton(
                onPressed: _toggleRecording,
                icon: Icon(
                  _isRecording ? Icons.stop_circle : Icons.mic_none,
                  color: _isRecording ? Colors.red : null,
                ),
                tooltip: 'Voice Note',
              ),
              IconButton(
                onPressed: _pickReminder,
                icon: const Icon(Icons.alarm_add_outlined),
                tooltip: 'Add Reminder',
              ),
              const Spacer(),
              IconButton(
                onPressed: () => setState(() => _isFavorite = !_isFavorite),
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
