import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Mindnote User';
  String _motto = 'Write. Remember. Grow.';
  String? _avatarPath;
  List<NoteModel> _notes = [];
  List<Foldermodels> _folders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final name = await StorageService.getUserName();
    final motto = await StorageService.getMotto();
    final avatar = await StorageService.getAvatarPath();
    final notes = await StorageService.loadNotes();
    final folders = await StorageService.loadFolders();
    if (!mounted) return;
    setState(() {
      _name = name;
      _motto = motto;
      _avatarPath = avatar;
      _notes = notes;
      _folders = folders;
      _loading = false;
    });
  }

  Future<void> _openAndReload(String route) async {
    await Navigator.pushNamed(context, route);
    await _loadData();
  }

  Future<void> _pickAvatar() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    await StorageService.setAvatarPath(file.path);
    if (!mounted) return;
    setState(() => _avatarPath = file.path);
  }

  Future<void> _editText({
    required String title,
    required String initialValue,
    required Future<void> Function(String value) onSave,
  }) async {
    final TextEditingController controller = TextEditingController(
      text: initialValue,
    );
    final String? value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), controller.dispose);
    if (!mounted || value == null || value.isEmpty) return;
    await onSave(value);
    await _loadData();
  }

  Future<void> _exportNotes() async {
    final String data = const JsonEncoder.withIndent(
      '  ',
    ).convert(_notes.map((note) => note.toJson()).toList());
    await SharePlus.instance.share(
      ShareParams(text: data, subject: 'Mindnote Backup'),
    );
  }

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('user_email');
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final activeNotes = _notes
        .where((n) => !n.isDeleted && !n.isArchived)
        .toList();
    final int favorites = activeNotes.where((n) => n.isFavorite).length;
    final int reminders = activeNotes.where((n) => n.reminderAt != null).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(0xFF6C4DFF),
                        backgroundImage:
                            _avatarPath != null &&
                                File(_avatarPath!).existsSync()
                            ? FileImage(File(_avatarPath!))
                            : null,
                        child: _avatarPath == null
                            ? const Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: IconButton.filled(
                          onPressed: _pickAvatar,
                          icon: const Icon(Icons.camera_alt, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    _name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Center(child: Text(_motto)),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.note_outlined),
                        title: const Text('Total Notes'),
                        trailing: Text(
                          '${activeNotes.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () =>
                            Navigator.pushReplacementNamed(context, '/home'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.favorite_border),
                        title: const Text('Favorites'),
                        trailing: Text(
                          '$favorites',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _openAndReload('/favorites'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.folder_outlined),
                        title: const Text('Folders'),
                        trailing: Text(
                          '${_folders.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () =>
                            Navigator.pushReplacementNamed(context, '/folders'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.alarm_outlined),
                        title: const Text('Reminders'),
                        trailing: Text(
                          '$reminders',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _openAndReload('/reminders'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit Name'),
                  onTap: () => _editText(
                    title: 'Edit Name',
                    initialValue: _name,
                    onSave: StorageService.setUserName,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.format_quote_outlined),
                  title: const Text('Edit Motto'),
                  onTap: () => _editText(
                    title: 'Edit Motto',
                    initialValue: _motto,
                    onSave: StorageService.setMotto,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  trailing: PopupMenuButton<String>(
                    onSelected: ThemeController.setMode,
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'normal', child: Text('Light')),
                      PopupMenuItem(value: 'dark', child: Text('Dark')),
                      PopupMenuItem(value: 'warm', child: Text('Warm')),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Export / Backup Notes'),
                  onTap: _exportNotes,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.bar_chart_outlined,
                    color: Colors.teal,
                  ),
                  title: const Text('Analytics'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openAndReload('/analytics'),
                ),
                ListTile(
                  leading: const Icon(Icons.history, color: Colors.orange),
                  title: const Text('Recent Activity'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openAndReload('/recent_activity'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF6C4DFF),
                  ),
                  title: const Text('Locked Notes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openAndReload('/locked_notes'),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.archive_outlined,
                    color: Colors.blueGrey,
                  ),
                  title: const Text('Archive'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openAndReload('/archive'),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Trash'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openAndReload('/trash'),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6C4DFF),
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          }
          if (index == 1) {
            Navigator.pushReplacementNamed(context, '/folders');
          }
          if (index == 2) {
            Navigator.pushReplacementNamed(context, '/calendar');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            label: 'Folders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
