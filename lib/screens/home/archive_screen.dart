import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  List<NoteModel> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<NoteModel> all = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes = all.where((n) => n.isArchived && !n.isDeleted).toList();
      _loading = false;
    });
  }

  Future<void> _unarchive(NoteModel note) async {
    final List<NoteModel> all = await StorageService.loadNotes();
    final int index = all.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      all[index] = note.copyWith(isArchived: false);
      await StorageService.saveNotes(all);
    }
    _load();
  }

  Future<void> _moveToTrash(NoteModel note) async {
    final List<NoteModel> all = await StorageService.loadNotes();
    final int index = all.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      all[index] = note.copyWith(
        isArchived: false,
        isDeleted: true,
        deletedAt: DateTime.now(),
      );
      await StorageService.saveNotes(all);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.archive_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No archived notes'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final NoteModel note = _notes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.archive, color: Colors.grey),
                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      note.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _unarchive(note),
                          icon: const Icon(
                            Icons.unarchive,
                            color: Colors.green,
                          ),
                          tooltip: 'Unarchive',
                        ),
                        IconButton(
                          onPressed: () => _moveToTrash(note),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          tooltip: 'Move to Trash',
                        ),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/note_detail',
                        arguments: note,
                      );
                      _load();
                    },
                  ),
                );
              },
            ),
    );
  }
}
