import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class EditNoteScreen extends StatefulWidget {
  const EditNoteScreen({super.key});
  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  NoteModel? _note;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is NoteModel) {
      _note = args;
      _titleController.text = args.title;
      _descController.text = args.desc;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_note == null) {
      Navigator.pop(context);
      return;
    }
    final notes = await StorageService.loadNotes();
    final index = notes.indexWhere((n) => n.id == _note!.id);
    if (index != -1) {
      notes[index] = notes[index].copyWith(
        title: _titleController.text.trim(),
        desc: _descController.text.trim(),
      );
      await StorageService.saveNotes(notes);
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note'),
        actions: [TextButton(onPressed: _save, child: const Text('Update'))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _descController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(fontSize: 16),
                decoration: const InputDecoration(
                  hintText: 'Inga type pannu...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
