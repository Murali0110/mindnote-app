import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;
  bool _autoBackup = true;
  bool _fingerprint = false;
  String _fontSize = 'Medium';
  String _language = 'English';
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
    final p = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = p.getBool('dark') ?? false;
      _autoBackup = p.getBool('backup') ?? true;
      _fingerprint = p.getBool('finger') ?? false;
      _fontSize = p.getString('font') ?? 'Medium';
      _language = p.getString('lang') ?? 'English';
      _notifications = p.getBool('notif') ?? true;
      _showBubble = p.getBool('bubble') ?? true;
      _bubbleSize = p.getString('bubbleSize') ?? 'Medium';
      _bubblePos = p.getString('bubblePos') ?? 'Right';
      _autoHide = p.getBool('autoHide') ?? false;
    });
  }

  Future<void> _saveBool(String k, bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(k, v);
  }

  Future<void> _saveStr(String k, String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(k, v);
  }

  void _showPicker(
    String title,
    List<String> options,
    String current,
    void Function(String) onPick,
  ) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) {
            Navigator.pop(c);
            if (v != null) onPick(v);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options
                .map((e) => RadioListTile<String>(title: Text(e), value: e))
                .toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _darkMode,
                  onChanged: (v) {
                    setState(() => _darkMode = v);
                    _saveBool('dark', v);
                  },
                  title: const Text('Dark Mode'),
                  secondary: const Icon(Icons.dark_mode),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _autoBackup,
                  onChanged: (v) {
                    setState(() => _autoBackup = v);
                    _saveBool('backup', v);
                  },
                  title: const Text('Auto Backup'),
                  secondary: const Icon(Icons.cloud),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _fingerprint,
                  onChanged: (v) {
                    setState(() => _fingerprint = v);
                    _saveBool('finger', v);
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
                    (v) {
                      setState(() => _fontSize = v);
                      _saveStr('font', v);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Language'),
                  trailing: Text(_language),
                  onTap: () => _showPicker(
                    'Language',
                    ['English', 'Tamil', 'Hindi'],
                    _language,
                    (v) {
                      setState(() => _language = v);
                      _saveStr('lang', v);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _notifications,
                  onChanged: (v) {
                    setState(() => _notifications = v);
                    _saveBool('notif', v);
                  },
                  title: const Text('Notifications'),
                  secondary: const Icon(Icons.notifications),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.green.shade50,
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.bubble_chart, color: Colors.green),
                  title: Text(
                    'OVERLAY - BUBBLE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _showBubble,
                  onChanged: (v) {
                    setState(() => _showBubble = v);
                    _saveBool('bubble', v);
                  },
                  title: const Text('Show Bubble'),
                  subtitle: const Text('Other apps mela bubble kaatum'),
                  secondary: const Icon(Icons.circle),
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
                    (v) {
                      setState(() => _bubbleSize = v);
                      _saveStr('bubbleSize', v);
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
                    (v) {
                      setState(() => _bubblePos = v);
                      _saveStr('bubblePos', v);
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _autoHide,
                  onChanged: (v) {
                    setState(() => _autoHide = v);
                    _saveBool('autoHide', v);
                  },
                  title: const Text('Auto Hide Bubble'),
                  subtitle: const Text('Game / Video paakumbodhu hide'),
                  secondary: const Icon(Icons.visibility_off),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: () async {
                        final bool ok =
                            await FlutterOverlayWindow.isPermissionGranted();
                        if (!ok) {
                          await FlutterOverlayWindow.requestPermission();
                        } else {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Overlay Permission already irukku!",
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        "Allow Overlay Permission",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup),
                  title: const Text('Backup & Export'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(context, '/backup');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Trash'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(context, '/trash');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
