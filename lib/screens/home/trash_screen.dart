import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  List<NoteModel> _allNotes = [];
  bool _loading = true;

  List<NoteModel> get _trashNotes =>
      _allNotes.where((n) => n.isDeleted).toList()..sort(
        (a, b) =>
            (b.deletedAt ?? b.updatedAt).compareTo(a.deletedAt ?? a.updatedAt),
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _allNotes = notes;
      _loading = false;
    });
  }

  Future<void> _restore(NoteModel note) async {
    final index = _allNotes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    setState(() {
      _allNotes[index] = note.copyWith(isDeleted: false, clearDeletedAt: true);
    });
    await StorageService.saveNotes(_allNotes);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('"${note.title}" restored')));
  }

  Future<void> _deleteForever(NoteModel note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete forever?'),
        content: Text(
          '"${note.title}" will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _allNotes.removeWhere((n) => n.id == note.id));
    await StorageService.saveNotes(_allNotes);
  }

  Future<void> _emptyTrash() async {
    if (_trashNotes.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Empty Trash?'),
        content: Text(
          'All ${_trashNotes.length} notes in Trash will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Empty', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _allNotes.removeWhere((n) => n.isDeleted));
    await StorageService.saveNotes(_allNotes);
  }

  @override
  Widget build(BuildContext context) {
    final trash = _trashNotes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash'),
        actions: [
          if (trash.isNotEmpty)
            TextButton(
              onPressed: _emptyTrash,
              child: const Text('Empty Trash'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : trash.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Trash is empty',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text('Deleted notes will appear here.'),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: trash.length,
                itemBuilder: (context, index) {
                  final note = trash[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: note.color.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(note.icon, color: note.color),
                      ),
                      title: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        note.deletedAt == null
                            ? note.desc
                            : 'Deleted ${note.deletedAt!.day}/${note.deletedAt!.month}/${note.deletedAt!.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _restore(note),
                            icon: const Icon(
                              Icons.restore,
                              color: Colors.green,
                            ),
                            tooltip: 'Restore',
                          ),
                          IconButton(
                            onPressed: () => _deleteForever(note),
                            icon: const Icon(
                              Icons.delete_forever,
                              color: Colors.red,
                            ),
                            tooltip: 'Delete forever',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
