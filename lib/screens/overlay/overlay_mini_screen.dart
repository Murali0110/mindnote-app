import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OverlayMiniScreen extends StatefulWidget {
  const OverlayMiniScreen({super.key});
  @override
  State<OverlayMiniScreen> createState() => _OverlayMiniScreenState();
}

class _OverlayMiniScreenState extends State<OverlayMiniScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  List<String> _notes = [];
  bool _isBubble = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notes = p.getStringList('quick_notes') ?? [];
    });
  }

  Future<void> _saveNote() async {
    if (_controller.text.trim().isEmpty) return;
    final p = await SharedPreferences.getInstance();
    _notes.insert(0, _controller.text.trim());
    await p.setStringList('quick_notes', _notes);
    _controller.clear();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved!"), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _deleteNote(int index) async {
    final p = await SharedPreferences.getInstance();
    _notes.removeAt(index);
    await p.setStringList('quick_notes', _notes);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _openMini() async {
    setState(() {
      _isBubble = false;
    });
    await FlutterOverlayWindow.resizeOverlay(340, 460, true);
  }

  Future<void> _shrinkToBubble() async {
    setState(() {
      _isBubble = true;
    });
    await FlutterOverlayWindow.resizeOverlay(70, 70, true);
  }

  void _showHideDialog() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Bubble"),
        content: const Text("Bubble ah hide pannava?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(c);
              FlutterOverlayWindow.closeOverlay();
            },
            child: const Text("Hide", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ===== 1. BUBBLE VIEW =====
    if (_isBubble) {
      return GestureDetector(
        onTap: _openMini,
        onDoubleTap: () async {
          await _openMini();
          if (!context.mounted) return;
          FocusScope.of(context).requestFocus(_focus);
        },
        onLongPress: _showHideDialog,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF6C4DFF),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
          ),
          child: const Icon(Icons.note_add, color: Colors.white, size: 32),
        ),
      );
    }

    // ===== 2. MINI SCREEN VIEW =====
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C4DFF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.note, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Mindnote",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.minimize, size: 20),
                  tooltip: 'Back to Bubble',
                  onPressed: _shrinkToBubble,
                ),
                IconButton(
                  icon: const Icon(Icons.open_in_full, size: 18),
                  tooltip: 'Open Full App',
                  onPressed: () async {
                    await FlutterOverlayWindow.closeOverlay();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => FlutterOverlayWindow.closeOverlay(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              focusNode: _focus,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: "Quick note type pannu...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C4DFF),
                ),
                onPressed: _saveNote,
                child: const Text(
                  "Save Note",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Previous Notes:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(
                      child: Text(
                        "No notes yet",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (c, i) => Card(
                        child: ListTile(
                          dense: true,
                          title: Text(
                            _notes[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              size: 18,
                              color: Colors.red,
                            ),
                            onPressed: () => _deleteNote(i),
                          ),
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
