import 'package:flutter/material.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});
  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  List<Foldermodels> _folders = [];
  List<NoteModel> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final folders = await StorageService.loadFolders();
    final notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _folders = folders;
      _notes = notes;
      _loading = false;
    });
  }

  int _countFor(Foldermodels folder) {
    if (folder.id == 'favorites') {
      return _notes.where((n) => n.isFavorite).length;
    }
    return _notes.where((n) => n.folderId == folder.id).length;
  }

  Future<void> _addFolder() async {
    final TextEditingController controller = TextEditingController();
    final String? name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Folder name...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), controller.dispose);
    if (!mounted || name == null || name.isEmpty) return;

    final Foldermodels folder = Foldermodels(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      iconCode: Icons.folder_rounded.codePoint,
      colorValue: 0xFF6C4DFF,
    );
    setState(() => _folders.add(folder));
    await StorageService.saveFolders(_folders);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$name folder created')));
  }

  Future<void> _openFolder(Foldermodels folder) async {
    final List<NoteModel> folderNotes = folder.id == 'favorites'
        ? _notes.where((n) => n.isFavorite).toList()
        : _notes.where((n) => n.folderId == folder.id).toList();

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) =>
            _FolderNotesScreen(folder: folder, notes: folderNotes),
      ),
    );
    if (!mounted) return;
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Folders'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _folders.length,
              itemBuilder: (context, index) {
                final Foldermodels folder = _folders[index];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _openFolder(folder),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: folder.color.withValues(alpha: 0.15),
                          child: Icon(
                            folder.icon,
                            color: folder.color,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          folder.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text('${_countFor(folder)} notes'),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFolder,
        child: const Icon(Icons.create_new_folder_rounded),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6C4DFF),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          }
          if (index == 2) {
            Navigator.pushReplacementNamed(context, '/calendar');
          }
          if (index == 3) {
            Navigator.pushReplacementNamed(context, '/profile');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Folders'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _FolderNotesScreen extends StatefulWidget {
  final Foldermodels folder;
  final List<NoteModel> notes;
  const _FolderNotesScreen({required this.folder, required this.notes});

  @override
  State<_FolderNotesScreen> createState() => _FolderNotesScreenState();
}

class _FolderNotesScreenState extends State<_FolderNotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<NoteModel> notes = widget.notes.where((note) {
      final String q = _query.toLowerCase();
      return note.title.toLowerCase().contains(q) ||
          note.desc.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.folder.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search by title or content...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('No notes in this folder'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final NoteModel note = notes[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(note.icon, color: note.color),
                          title: Text(note.title),
                          subtitle: Text(
                            note.desc,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/note_detail',
                            arguments: note,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
