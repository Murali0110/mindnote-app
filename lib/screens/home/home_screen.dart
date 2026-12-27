import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../main.dart';
import '../../models/note_model.dart';
import '../../services/overlay_service.dart';
import '../../services/storage_service.dart';
import '../../services/lock_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SpeechToText _speech = SpeechToText();
  String _query = '';
  String _category = 'All';
  List<NoteModel> _notes = [];
  List<Foldermodels> _folders = [];
  String _userName = 'Mindnote User';
  String? _avatarPath;
  bool _isListening = false;
  bool _loading = true;

  final List<String> _categories = [
    'All',
    'Ideas',
    'Personal',
    'Work',
    'Travel',
    'Todo',
    'Favorites',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final notes = await StorageService.loadNotes();
    final folders = await StorageService.loadFolders();
    final name = await StorageService.getUserName();
    final avatar = await StorageService.getAvatarPath();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _folders = folders;
      _userName = name;
      _avatarPath = avatar;
      _loading = false;
    });
  }

  List<NoteModel> get _activeNotes =>
      _notes.where((n) => !n.isDeleted && !n.isArchived).toList();

  List<NoteModel> get _filtered {
    return _activeNotes.where((n) {
      final q = _query.toLowerCase();
      final matchSearch =
          n.title.toLowerCase().contains(q) || n.desc.toLowerCase().contains(q);
      bool matchCat = true;
      if (_category == 'Favorites') {
        matchCat = n.isFavorite;
      } else if (_category == 'Todo') {
        matchCat = n.todos.isNotEmpty;
      } else if (_category != 'All') {
        matchCat = n.category == _category;
      }
      return matchSearch && matchCat;
    }).toList()..sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    final bool available = await _speech.initialize();
    if (!available) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone is not available')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _query = result.recognizedWords;
          _searchController.text = _query;
        });
      },
    );
  }

  Future<void> _openCreate() async {
    final result = await Navigator.pushNamed(context, '/create_note');
    if (!mounted) return;
    if (result is NoteModel) {
      await _loadData();
    } else {
      await _loadData();
    }
  }

  Future<void> _shareNote(NoteModel note) async {
    final String todoText = note.todos.isEmpty
        ? ''
        : '\n\nChecklist:\n${note.todos.map((t) => '${t.isDone ? '[x]' : '[ ]'} ${t.text}').join('\n')}';
    await SharePlus.instance.share(
      ShareParams(
        text: '${note.title}\n\n${note.desc}$todoText\n\nShared from Mindnote',
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notes = _filtered;
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pushReplacementNamed(
                            context,
                            '/profile',
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFF6C4DFF),
                            backgroundImage:
                                _avatarPath != null &&
                                    File(_avatarPath!).existsSync()
                                ? FileImage(File(_avatarPath!))
                                : null,
                            child: _avatarPath == null
                                ? const Icon(Icons.person, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hello, $_userName',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_activeNotes.length} notes saved',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.palette_outlined),
                          tooltip: 'Theme',
                          onSelected: ThemeController.setMode,
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'normal',
                              child: Text('Light Theme'),
                            ),
                            PopupMenuItem(
                              value: 'dark',
                              child: Text('Dark Theme'),
                            ),
                            PopupMenuItem(
                              value: 'warm',
                              child: Text('Warm Theme'),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () async {
                            await OverlayService.showBubble();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Bubble is ON')),
                            );
                          },
                          icon: const Icon(
                            Icons.bubble_chart,
                            color: Colors.green,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/reminders'),
                          icon: const Icon(Icons.notifications_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          const Icon(Icons.search, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => setState(() => _query = v),
                              decoration: const InputDecoration(
                                hintText: 'Search your notes...',
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _toggleMic,
                            icon: Icon(
                              _isListening ? Icons.mic : Icons.mic_none,
                              color: _isListening
                                  ? Colors.red
                                  : const Color(0xFF6C4DFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8E7BFF), Color(0xFF6C4DFF)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your ideas,\nbeautifully\norganized.',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: _openCreate,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF6C4DFF),
                                  ),
                                  child: const Text('+ New Note'),
                                ),
                              ],
                            ),
                          ),
                          const Text('💡', style: TextStyle(fontSize: 64)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Space',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            '/folders',
                          ),
                          child: const Text('See all →'),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _folders.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final folder = _folders[index];
                          final count = folder.id == 'favorites'
                              ? _activeNotes.where((n) => n.isFavorite).length
                              : _activeNotes
                                    .where((n) => n.folderId == folder.id)
                                    .length;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _category = folder.name),
                            child: Container(
                              width: 112,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: theme.dividerColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(folder.icon, color: folder.color),
                                  const Spacer(),
                                  Text(
                                    folder.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$count notes',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Notes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _category = 'All';
                            _query = '';
                            _searchController.clear();
                          }),
                          child: const Text('See all →'),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 9),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          return ChoiceChip(
                            label: Text(cat),
                            selected: _category == cat,
                            showCheckmark: false,
                            onSelected: (selected) =>
                                setState(() => _category = cat),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (notes.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(Icons.note_add_outlined, size: 56),
                            SizedBox(height: 12),
                            Text(
                              'No notes yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text('Tap + New Note to create your first note.'),
                          ],
                        ),
                      )
                    else
                      ...notes.map((note) => _noteCard(note, theme)),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _bottomItem(Icons.home, 'Home', true, () {}),
            _bottomItem(Icons.folder_outlined, 'Folders', false, () {
              Navigator.pushReplacementNamed(context, '/folders');
            }),
            const SizedBox(width: 48),
            _bottomItem(Icons.calendar_today, 'Calendar', false, () {
              Navigator.pushReplacementNamed(context, '/calendar');
            }),
            _bottomItem(Icons.person_outline, 'Profile', false, () {
              Navigator.pushReplacementNamed(context, '/profile');
            }),
          ],
        ),
      ),
    );
  }

  Widget _noteCard(NoteModel note, ThemeData theme) {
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
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.isLocked ? '🔒 Locked note' : note.desc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              '${note.category} · ${note.date}'
              '${note.todos.isEmpty ? '' : ' · Todo ${note.doneTodoCount}/${note.todos.length}${note.isTodoFinished ? ' Finished' : ''}'}'
              '${note.reminderAt == null ? '' : ' · Reminder set'}',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _shareNote(note),
              icon: const Icon(Icons.share_outlined, size: 20),
            ),
            IconButton(
              onPressed: () async {
                final updated = note.copyWith(isFavorite: !note.isFavorite);
                setState(() {
                  final index = _notes.indexWhere((n) => n.id == note.id);
                  if (index != -1) _notes[index] = updated;
                });
                await StorageService.saveNotes(_notes);
              },
              icon: Icon(
                note.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: note.isFavorite ? Colors.red : null,
                size: 20,
              ),
            ),
          ],
        ),
        onTap: () async {
          if (note.isLocked && !await LockService.verify(context)) return;
          if (!mounted) return;
          await Navigator.pushNamed(context, '/note_detail', arguments: note);
          if (!mounted) return;
          await _loadData();
        },
      ),
    );
  }

  Widget _bottomItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? const Color(0xFF6C4DFF) : Colors.grey),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? const Color(0xFF6C4DFF) : Colors.grey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
