import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/note_model.dart';
import 'create_note_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late NoteModel note;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is NoteModel) {
        note = args;
      } else {
        note = NoteModel(
          title: 'First Note',
          desc: 'Idhu enoda first note.',
          color: const Color(0xFFFFF3CD),
          icon: Icons.lightbulb_rounded,
          date: 'Today',
          category: 'Ideas',
        );
      }
      _loaded = true;
    }
  }

  void _toggleFav() {
    setState(() => note.isFavorite = !note.isFavorite);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          note.isFavorite ? 'Added to Favorites ❤️' : 'Removed from Favorites',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _share() async {
    final text = '${note.title}\n\n${note.desc}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Note copied! Ippo WhatsApp la paste panni share pannalam 📤',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Note?'),
        content: Text('"${note.title}" ah delete pannava?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      Navigator.pop(context, 'deleted');
    }
  }

  void _edit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateNoteScreen(existingNote: note)),
    );
    if (result is NoteModel && mounted) {
      setState(() => note = result);
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkText,
          ),
        ),
        title: Text(
          note.category,
          style: const TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _toggleFav,
            icon: Icon(
              note.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: note.isFavorite
                  ? const Color(0xFFE85D75)
                  : AppColors.darkText,
            ),
          ),
          IconButton(
            onPressed: _share,
            icon: const Icon(Icons.share_outlined, color: AppColors.darkText),
          ),
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: note.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                note.category,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${note.date} • ${note.category}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  note.desc,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.edit_rounded),
                label: const Text(
                  'Edit Note',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
