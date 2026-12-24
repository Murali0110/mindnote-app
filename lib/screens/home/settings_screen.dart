import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../../services/notification_service.dart';
import '../../services/overlay_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoBackup = true;
  bool _fingerprint = false;
  String _fontSize = 'Medium';
  bool _notifications = true;
  bool _showBubble = true;
  String _bubbleSize = 'Medium';
  String _bubblePos = 'Right';
  bool _autoHide = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _autoBackup = prefs.getBool('backup') ?? true;
      _fingerprint = prefs.getBool('finger') ?? false;
      _fontSize = prefs.getString('font') ?? 'Medium';
      _notifications = prefs.getBool('notif') ?? true;
      _showBubble = prefs.getBool('bubble') ?? true;
      _bubbleSize = prefs.getString('bubbleSize') ?? 'Medium';
      _bubblePos = prefs.getString('bubblePos') ?? 'Right';
      _autoHide = prefs.getBool('autoHide') ?? false;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  void _showPicker(
    String title,
    List<String> options,
    String current,
    void Function(String value) onPick,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            return ListTile(
              title: Text(option),
              trailing: option == current ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.pop(context);
                onPick(option);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  subtitle: Text(ThemeController.mode.value),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      await ThemeController.setMode(value);
                      setState(() {});
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'normal', child: Text('Light')),
                      PopupMenuItem(value: 'dark', child: Text('Dark')),
                      PopupMenuItem(value: 'warm', child: Text('Warm')),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _autoBackup,
                  onChanged: (value) {
                    setState(() => _autoBackup = value);
                    _saveBool('backup', value);
                  },
                  title: const Text('Auto Backup'),
                  secondary: const Icon(Icons.cloud_outlined),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _fingerprint,
                  onChanged: (value) {
                    setState(() => _fingerprint = value);
                    _saveBool('finger', value);
                  },
                  title: const Text('Fingerprint Lock'),
                  secondary: const Icon(Icons.fingerprint),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.text_fields),
                  title: const Text('Font Size'),
                  trailing: Text(_fontSize),
                  onTap: () => _showPicker(
                    'Font Size',
                    ['Small', 'Medium', 'Large'],
                    _fontSize,
                    (value) {
                      setState(() => _fontSize = value);
                      _saveString('font', value);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _notifications,
                  onChanged: (value) async {
                    setState(() => _notifications = value);
                    await _saveBool('notif', value);
                    if (value) {
                      await NotificationService.requestPermission();
                    }
                  },
                  title: const Text('Notifications'),
                  secondary: const Icon(Icons.notifications_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.bubble_chart, color: Colors.green),
                  title: Text(
                    'Overlay Bubble',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _showBubble,
                  onChanged: (value) async {
                    setState(() => _showBubble = value);
                    await _saveBool('bubble', value);
                    if (value) {
                      await OverlayService.showBubble();
                    } else {
                      await OverlayService.closeBubble();
                    }
                  },
                  title: const Text('Show Bubble'),
                  subtitle: const Text('Show bubble over other apps'),
                  secondary: const Icon(Icons.circle_outlined),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.photo_size_select_large),
                  title: const Text('Bubble Size'),
                  trailing: Text(_bubbleSize),
                  onTap: () => _showPicker(
                    'Bubble Size',
                    ['Small', 'Medium', 'Large'],
                    _bubbleSize,
                    (value) {
                      setState(() => _bubbleSize = value);
                      _saveString('bubbleSize', value);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: const Text('Bubble Position'),
                  trailing: Text(_bubblePos),
                  onTap: () => _showPicker(
                    'Bubble Position',
                    ['Left', 'Right'],
                    _bubblePos,
                    (value) {
                      setState(() => _bubblePos = value);
                      _saveString('bubblePos', value);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _autoHide,
                  onChanged: (value) {
                    setState(() => _autoHide = value);
                    _saveBool('autoHide', value);
                  },
                  title: const Text('Auto Hide Bubble'),
                  secondary: const Icon(Icons.visibility_off_outlined),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final bool granted =
                            await OverlayService.ensurePermission();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              granted
                                  ? 'Overlay permission is allowed'
                                  : 'Overlay permission is not allowed',
                            ),
                          ),
                        );
                      },
                      child: const Text('Allow Overlay Permission'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
