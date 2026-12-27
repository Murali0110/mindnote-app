import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<NoteModel> _favNotes = [];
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
      _favNotes = all
          .where((n) => n.isFavorite && !n.isDeleted && !n.isArchived)
          .toList();
      _loading = false;
    });
  }

  Future<void> _unfavorite(NoteModel note) async {
    final List<NoteModel> all = await StorageService.loadNotes();
    final int index = all.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      all[index] = note.copyWith(isFavorite: false);
      await StorageService.saveNotes(all);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _favNotes.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 60,
                    color: AppColors.lightGrey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Innum Favorites illa',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text('Note open panni heart click panna inga varum'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _favNotes.length,
              itemBuilder: (context, index) {
                final note = _favNotes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: note.color,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                  child: ListTile(
                    leading: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFE85D75),
                    ),
                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      note.desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      onPressed: () => _unfavorite(note),
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: Color(0xFFE85D75),
                      ),
                      tooltip: 'Remove from Favorites',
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
