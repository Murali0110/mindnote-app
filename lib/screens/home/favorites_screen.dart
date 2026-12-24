import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/note_model.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Home la favorite panna notes inga varanum - ippo demo notes
    // Home oda connect panna aprom real favorites varum
    final List<NoteModel> favNotes = [
      NoteModel(
        id: 'fav1',
        title: 'Important Idea',
        desc: 'Idhu romba mukkiyam...',
        colorValue: 0xFFFFF3CD,
        iconCode: Icons.lightbulb_rounded.codePoint,
        createdAt: DateTime.now(),
        category: 'Ideas',
        isFavorite: true,
        updatedAt: DateTime.now(),
      ),
      NoteModel(
        id: 'fav2',
        title: 'Shopping List',
        desc: 'Paal, Bread, Muttai...',
        colorValue: 0xFFD1F2EB,
        iconCode: Icons.shopping_cart_rounded.codePoint,
        createdAt: DateTime.now(),
        category: 'Personal',
        isFavorite: true,
        updatedAt: DateTime.now(),
      ),
    ];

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
      body: favNotes.isEmpty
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
                  Text('Home la ❤️ click panna inga varum'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favNotes.length,
              itemBuilder: (context, index) {
                final note = favNotes[index];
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
                    subtitle: Text(note.desc),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                    ),
                    onTap: () {
                      // ✅ FIX: '/detail' illa, '/note_detail' + arguments
                      Navigator.pushNamed(
                        context,
                        '/note_detail',
                        arguments: note,
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
