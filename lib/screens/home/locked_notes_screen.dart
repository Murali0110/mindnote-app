import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class LockedNotesScreen extends StatefulWidget {
  const LockedNotesScreen({super.key});
  @override
  State<LockedNotesScreen> createState() => _LockedNotesScreenState();
}

class _LockedNotesScreenState extends State<LockedNotesScreen> {
  final TextEditingController _pinController = TextEditingController();
  List<NoteModel> _locked = [];
  String? _savedPin;
  bool _unlocked = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await StorageService.loadNotes();
    if (!mounted) return;
    setState(() {
      _savedPin = prefs.getString('locked_notes_pin');
      _locked = notes.where((n) => n.isLocked && !n.isDeleted).toList();
      _loading = false;
    });
  }

  Future<void> _submitPin() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN minimum 4 digits venum')),
      );
      return;
    }
    if (_savedPin == null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('locked_notes_pin', pin);
      if (!mounted) return;
      setState(() {
        _savedPin = pin;
        _unlocked = true;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PIN set aayiduchu')));
    } else if (pin == _savedPin) {
      setState(() => _unlocked = true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wrong PIN')));
    }
    _pinController.clear();
  }

  Future<void> _removeLock(NoteModel note) async {
    final notes = await StorageService.loadNotes();
    final index = notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    notes[index] = notes[index].copyWith(isLocked: false);
    await StorageService.saveNotes(notes);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_unlocked) {
      return Scaffold(
        appBar: AppBar(title: const Text('Locked Notes')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 80, color: Color(0xFF6C4DFF)),
              const SizedBox(height: 20),
              const Text(
                'Private Notes',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _savedPin == null
                    ? 'First time: oru PIN set pannu, marandhuraadha'
                    : 'PIN enter panni unlock pannu',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: _savedPin == null ? 'Set PIN' : 'Enter PIN',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                onSubmitted: (_) => _submitPin(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitPin,
                  child: Text(
                    _savedPin == null ? 'Set PIN & Open' : 'Unlock',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Locked Notes')),
      body: _locked.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Locked notes onnum illa.\nNote open panni menu la Lock select pannu.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _locked.length,
              itemBuilder: (context, index) {
                final note = _locked[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.lock, color: Color(0xFF6C4DFF)),
                    title: Text(note.title.isEmpty ? 'Untitled' : note.title),
                    subtitle: Text(
                      note.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.lock_open),
                      tooltip: 'Remove lock',
                      onPressed: () => _removeLock(note),
                    ),
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/note_detail',
                        arguments: note,
                      );
                      await _load();
                    },
                  ),
                );
              },
            ),
    );
  }
}
