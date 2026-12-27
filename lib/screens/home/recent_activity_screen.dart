import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class RecentActivityScreen extends StatefulWidget {
  const RecentActivityScreen({super.key});
  @override
  State<RecentActivityScreen> createState() => _RecentActivityScreenState();
}

class _RecentActivityScreenState extends State<RecentActivityScreen> {
  List<NoteModel> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await StorageService.loadNotes();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${time.day}/${time.month}/${time.year}';
  }

  ({IconData icon, String label, Color color}) _status(NoteModel note) {
    if (note.isDeleted) {
      return (icon: Icons.delete, label: 'Deleted', color: Colors.red);
    }
    if (note.isArchived) {
      return (icon: Icons.archive, label: 'Archived', color: Colors.blueGrey);
    }
    if (note.isLocked) {
      return (icon: Icons.lock, label: 'Locked', color: Colors.deepPurple);
    }
    if (note.createdAt == note.updatedAt) {
      return (icon: Icons.add_circle, label: 'Created', color: Colors.green);
    }
    return (icon: Icons.edit, label: 'Edited', color: const Color(0xFF6C4DFF));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recent Activity')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? const Center(child: Text('No activity yet'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notes.length,
                itemBuilder: (context, index) {
                  final note = _notes[index];
                  final status = _status(note);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: status.color.withValues(alpha: 0.1),
                        child: Icon(status.icon, color: status.color),
                      ),
                      title: Text(
                        note.title.isEmpty ? 'Untitled' : note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${status.label} • ${_timeAgo(note.updatedAt)}',
                      ),
                      trailing: note.isFavorite
                          ? const Icon(Icons.favorite, color: Colors.red)
                          : null,
                      onTap: note.isDeleted
                          ? null
                          : () async {
                              await Navigator.pushNamed(
                                context,
                                '/note_detail',
                                arguments: note,
                              );
                              await _load();
                            },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
