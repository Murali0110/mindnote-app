import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../../models/note_model.dart';
import '../../services/overlay_service.dart';
import '../../services/storage_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with WidgetsBindingObserver {
  static const Color purple = Color(0xFF6C4DFF);
  static const Color background = Color(0xFFF8F7FF);
  static const Color darkText = Color(0xFF27213A);

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';
  bool _overlayActive = false;
  bool _busy = false;
  bool _loading = true;
  List<NoteModel> _notes = [];

  final List<String> _categories = [
    'All',
    'Favorites',
    'Ideas',
    'Personal',
    'Work',
    'Travel',
    'Todo',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkOverlay();
    _loadNotes();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkOverlay();
      _loadNotes();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  List<NoteModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return _notes.where((note) {
      final matchSearch =
          q.isEmpty ||
          note.title.toLowerCase().contains(q) ||
          note.desc.toLowerCase().contains(q) ||
          note.category.toLowerCase().contains(q);
      bool matchCategory = true;
      if (_selectedCategory == 'Favorites') {
        matchCategory = note.isFavorite;
      } else if (_selectedCategory == 'Todo') {
        matchCategory = note.todos.isNotEmpty;
      } else if (_selectedCategory != 'All') {
        matchCategory = note.category == _selectedCategory;
      }
      return matchSearch && matchCategory;
    }).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> _checkOverlay() async {
    try {
      final active = await FlutterOverlayWindow.isActive();
      if (!mounted) return;
      setState(() => _overlayActive = active);
    } catch (e) {
      debugPrint('Overlay status error: $e');
    }
  }

  Future<void> _startOverlay() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await OverlayService.showBubble();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await _checkOverlay();
      if (!mounted) return;
      _showMessage(
        _overlayActive
            ? 'Mindnote floating notes enabled!'
            : 'Allow Display over other apps permission first.',
      );
    } catch (e) {
      debugPrint('Start overlay error: $e');
      _showMessage('Could not start floating notes.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _closeOverlay() async {
    await OverlayService.closeBubble();
    if (!mounted) return;
    setState(() => _overlayActive = false);
    _showMessage('Floating note icon removed.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final notes = _filtered;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Search',
          style: TextStyle(fontWeight: FontWeight.bold, color: darkText),
        ),
        backgroundColor: background,
        foregroundColor: darkText,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFECE7FF), Color(0xFFF8F6FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE1D9FF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/icons/bubble.png',
                          width: 54,
                          height: 54,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 13),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mindnote Floating Notes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: darkText,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Quick notes over other apps',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _overlayActive
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: _overlayActive ? Colors.green : Colors.grey,
                          size: 24,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _busy ? null : _startOverlay,
                        icon: Icon(
                          _busy
                              ? Icons.hourglass_top_rounded
                              : Icons.edit_note_rounded,
                        ),
                        label: Text(
                          _busy
                              ? 'Please wait...'
                              : _overlayActive
                              ? 'Floating Notes Enabled'
                              : 'Enable Floating Notes',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    if (_overlayActive) ...[
                      const SizedBox(height: 9),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _closeOverlay,
                          icon: const Icon(Icons.close_rounded),
                          label: const Text('Remove Floating Icon'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Color(0xFFFFD5D5)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Find your notes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search notes...',
                  prefixIcon: const Icon(Icons.search_rounded, color: purple),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFECE9F5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFECE9F5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: purple, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final selected = _selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: const Color(0xFFE7E0FF),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: selected ? purple : const Color(0xFFECE9F5),
                      ),
                      labelStyle: TextStyle(
                        color: selected ? purple : darkText,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : notes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 52,
                              color: purple,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _query.isEmpty
                                  ? 'No notes in this category'
                                  : 'No notes found for "$_query"',
                              style: const TextStyle(
                                color: darkText,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Icon(note.icon, color: note.color),
                              title: Text(
                                note.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                note.desc,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: note.isFavorite
                                  ? const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                      size: 20,
                                    )
                                  : null,
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  '/note_detail',
                                  arguments: note,
                                );
                                if (!mounted) return;
                                await _loadNotes();
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
