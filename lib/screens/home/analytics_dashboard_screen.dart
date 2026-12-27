import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});
  @override
  State<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  List<NoteModel> _notes = [];
  List<Foldermodels> _folders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await StorageService.loadNotes();
    final folders = await StorageService.loadFolders();
    if (!mounted) return;
    setState(() {
      _notes = notes.where((n) => !n.isDeleted).toList();
      _folders = folders;
      _loading = false;
    });
  }

  Widget _card(String value, String label, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _notes.where((n) => !n.isArchived).toList();
    final favorites = active.where((n) => n.isFavorite).length;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final thisWeek = active.where((n) => n.createdAt.isAfter(weekAgo)).length;
    final archived = _notes.where((n) => n.isArchived).length;
    final locked = active.where((n) => n.isLocked).length;
    final reminders = active.where((n) => n.reminderAt != null).length;
    final todos = active.expand((n) => n.todos).toList();
    final doneTodos = todos.where((t) => t.isDone).length;

    String topFolder = 'No notes yet';
    double topRatio = 0;
    if (active.isNotEmpty && _folders.isNotEmpty) {
      Foldermodels? best;
      int bestCount = -1;
      for (final f in _folders) {
        final c = active.where((n) => n.folderId == f.id).length;
        if (c > bestCount) {
          bestCount = c;
          best = f;
        }
      }
      if (best != null) {
        topFolder = best.name;
        topRatio = bestCount / active.length;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      _card(
                        '${active.length}',
                        'Total Notes',
                        const Color(0xFF6C4DFF),
                      ),
                      const SizedBox(width: 12),
                      _card('$favorites', 'Favorites', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _card('${_folders.length}', 'Folders', Colors.green),
                      const SizedBox(width: 12),
                      _card('$thisWeek', 'This Week', Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _card('$reminders', 'Reminders', Colors.teal),
                      const SizedBox(width: 12),
                      _card('$locked', 'Locked', Colors.red),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _card('$archived', 'Archived', Colors.blueGrey),
                      const SizedBox(width: 12),
                      _card(
                        '$doneTodos/${todos.length}',
                        'Todos Done',
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Most Used Folder',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: topRatio,
                            color: const Color(0xFF6C4DFF),
                          ),
                          const SizedBox(height: 8),
                          Text('$topFolder - ${(topRatio * 100).round()}%'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
