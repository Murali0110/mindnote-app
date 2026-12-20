import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/note_model.dart';

class CreateNoteScreen extends StatefulWidget {
  final NoteModel? existingNote;
  const CreateNoteScreen({super.key, this.existingNote});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  String _category = 'Ideas';
  bool _isTodoMode = false;
  final List<Map<String, dynamic>> _todos = [];
  final TextEditingController _todoController = TextEditingController();
  bool _isFavorite = false;
  int _imageCount = 0;
  bool _hasVoice = false;

  final List<String> _categories = ['Ideas', 'Personal', 'Work', 'Todo'];

  @override
  void initState() {
    super.initState();
    final n = widget.existingNote;
    _titleController = TextEditingController(text: n?.title ?? '');
    _descController = TextEditingController(text: n?.desc ?? '');
    _category = n?.category ?? 'Ideas';
    _isFavorite = n?.isFavorite ?? false;
    if (_category == 'Todo') _isTodoMode = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _todoController.dispose();
    super.dispose();
  }

  IconData _iconFor(String cat) {
    switch (cat) {
      case 'Personal':
        return Icons.person_rounded;
      case 'Work':
        return Icons.work_outline_rounded;
      case 'Todo':
        return Icons.checklist_rounded;
      default:
        return Icons.lightbulb_rounded;
    }
  }

  Color _colorFor(String cat) {
    switch (cat) {
      case 'Personal':
        return const Color(0xFFD1F2EB);
      case 'Work':
        return const Color(0xFFE9DDFD);
      case 'Todo':
        return const Color(0xFFFFE8CC);
      default:
        return const Color(0xFFFFF3CD);
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty && desc.isEmpty && _todos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Title or Content edhavadhu type pannu da!'),
        ),
      );
      return;
    }
    String finalDesc = desc;
    if (_isTodoMode && _todos.isNotEmpty) {
      final todoText = _todos
          .map((t) => '${(t['done'] as bool) ? '✅' : '⬜'} ${t['text']}')
          .join('\n');
      finalDesc = desc.isEmpty ? todoText : '$desc\n\n$todoText';
    }
    final note = NoteModel(
      title: title.isEmpty ? 'Untitled Note' : title,
      desc: finalDesc.isEmpty ? 'No content' : finalDesc,
      color: _colorFor(_category),
      icon: _iconFor(_category),
      date: 'Today',
      category: _category,
      isFavorite: _isFavorite,
    );
    Navigator.pop(context, note);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingNote == null ? 'Note Saved ✅' : 'Note Updated ✅',
        ),
      ),
    );
  }

  void _addTodo() {
    final text = _todoController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _todos.add({'text': text, 'done': false});
      _todoController.clear();
    });
  }

  void _pickImage() {
    // image_picker add pannina real picker varum. Ippo demo ku count mattum
    setState(() => _imageCount++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Image $_imageCount added (Demo) 🖼️ - image_picker add pannina real image varum',
        ),
      ),
    );
  }

  void _recordVoice() {
    setState(() => _hasVoice = !_hasVoice);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _hasVoice
              ? 'Voice Note Recording... 🎙️ (Demo)'
              : 'Voice Note Saved 🎙️',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingNote != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'New Note'),
        backgroundColor: AppColors.purple,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ CATEGORY CHOOSING - Ideas / Personal / Work / Todo
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: _categories.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _category = cat;
                      _isTodoMode = cat == 'Todo';
                    });
                  },
                  selectedColor: AppColors.purple,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.greyText,
                    fontWeight: FontWeight.w600,
                  ),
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
            if (_isTodoMode) ...[
              // ✅ Todo List Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _todoController,
                      onSubmitted: (_) => _addTodo(),
                      decoration: const InputDecoration(
                        hintText: 'Todo add pannu... (Eg: Paal vaangu)',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _addTodo,
                    icon: const Icon(
                      Icons.add_circle,
                      color: AppColors.purple,
                      size: 30,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_todos.isEmpty)
                const Text(
                  'Innum Todo illa. Mela type panni + adhu.',
                  style: TextStyle(color: Colors.grey),
                ),
              ..._todos.asMap().entries.map((e) {
                final i = e.key;
                final todo = e.value;
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    todo['text'],
                    style: TextStyle(
                      decoration: todo['done']
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  value: todo['done'],
                  activeColor: AppColors.purple,
                  onChanged: (v) =>
                      setState(() => _todos[i]['done'] = v ?? false),
                  secondary: IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _todos.removeAt(i)),
                  ),
                );
              }),
              const Divider(),
            ],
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
            if (_imageCount > 0 || _hasVoice)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    if (_imageCount > 0)
                      Chip(
                        label: Text('🖼️ $_imageCount Image(s)'),
                        onDeleted: () => setState(() => _imageCount = 0),
                      ),
                    if (_imageCount > 0 && _hasVoice) const SizedBox(width: 8),
                    if (_hasVoice)
                      Chip(
                        label: const Text('🎙️ Voice Note'),
                        onDeleted: () => setState(() => _hasVoice = false),
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                IconButton(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_rounded),
                  tooltip: 'Add Image',
                ),
                IconButton(
                  onPressed: _recordVoice,
                  icon: Icon(
                    _hasVoice ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: _hasVoice ? Colors.red : null,
                  ),
                  tooltip: 'Voice Note',
                ),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'File picker - file_picker package add pannina real file varum 📎',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.attach_file_rounded),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => setState(() => _isFavorite = !_isFavorite),
                  icon: Icon(
                    _isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _isFavorite ? const Color(0xFFE85D75) : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
