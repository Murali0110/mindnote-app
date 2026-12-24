import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class OverlayMiniScreen extends StatefulWidget {
  const OverlayMiniScreen({super.key});
  @override
  State<OverlayMiniScreen> createState() => _OverlayMiniScreenState();
}

class _OverlayMiniScreenState extends State<OverlayMiniScreen> {
  bool _isBubble = true;
  bool _busy = false;
  String? _reminderTitle;
  String? _reminderBody;
  final TextEditingController _controller = TextEditingController();
  List<NoteModel> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
    FlutterOverlayWindow.overlayListener.listen((Object? data) {
      if (!mounted || data is! String) return;
      if (data.startsWith('reminder|')) {
        final List<String> parts = data.split('|');
        setState(() {
          _isBubble = false;
          _reminderTitle = parts.length > 1 ? parts[1] : 'Reminder';
          _reminderBody = parts.length > 2 ? parts[2] : '';
        });
      } else if (data == 'bubble') {
        setState(() {
          _isBubble = true;
          _reminderTitle = null;
          _reminderBody = null;
        });
      }
    });
  }

  Future<void> _loadNotes() async {
    final List<NoteModel> notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() => _notes = notes.take(10).toList());
  }

  Future<void> _openMini() async {
    if (_busy) return;
    _busy = true;
    try {
      await FlutterOverlayWindow.updateFlag(OverlayFlag.focusPointer);
      await FlutterOverlayWindow.resizeOverlay(340, 460, true);
      await _loadNotes();
      if (mounted) setState(() => _isBubble = false);
    } finally {
      _busy = false;
    }
  }

  Future<void> _shrinkToBubble() async {
    if (_busy) return;
    _busy = true;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      await FlutterOverlayWindow.updateFlag(OverlayFlag.defaultFlag);
      await FlutterOverlayWindow.resizeOverlay(84, 84, true);
      if (mounted) {
        setState(() {
          _isBubble = true;
          _reminderTitle = null;
          _reminderBody = null;
        });
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _addNote() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    final DateTime now = DateTime.now();
    final NoteModel note = NoteModel(
      id: now.millisecondsSinceEpoch.toString(),
      title: text.length > 40 ? '${text.substring(0, 40)}...' : text,
      desc: text,
      category: 'Ideas',
      folderId: 'ideas',
      createdAt: now,
      updatedAt: now,
      colorValue: 0xFF6C4DFF,
      iconCode: Icons.lightbulb_rounded.codePoint,
    );
    final List<NoteModel> notes = await StorageService.loadNotes();
    notes.insert(0, note);
    await StorageService.saveNotes(notes);
    _controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    await _loadNotes();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isBubble) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: GestureDetector(
            onTap: _openMini,
            child: Image.asset(
              'assets/icons/bubble.png',
              width: 76,
              height: 76,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6246EA),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.note_alt_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F7FF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE3DEFF)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/icons/bubble.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Mindnote',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: _shrinkToBubble,
                  icon: const Icon(Icons.remove_rounded),
                ),
                IconButton(
                  onPressed: () => FlutterOverlayWindow.closeOverlay(),
                  icon: const Icon(Icons.close_rounded, color: Colors.red),
                ),
              ],
            ),
            if (_reminderTitle != null && !keyboardOpen) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reminder',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _reminderTitle!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if ((_reminderBody ?? '').isNotEmpty) Text(_reminderBody!),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _controller,
              maxLines: keyboardOpen ? 2 : 3,
              decoration: InputDecoration(
                hintText: 'Write a quick note...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addNote,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Save note'),
              ),
            ),
            if (!keyboardOpen) ...[
              const Divider(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your notes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _notes.isEmpty
                    ? const Center(child: Text('No notes yet'))
                    : ListView.builder(
                        itemCount: _notes.length,
                        itemBuilder: (context, index) {
                          final NoteModel note = _notes[index];
                          return Card(
                            color: Colors.white,
                            child: ListTile(
                              title: Text(
                                note.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                note.desc,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ] else
              const Spacer(),
          ],
        ),
      ),
    );
  }
}
