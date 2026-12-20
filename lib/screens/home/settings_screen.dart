import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: true,
                  onChanged: (v) {},
                  title: Text('Dark Mode'),
                  secondary: Icon(Icons.dark_mode),
                ),
                Divider(height: 1),
                SwitchListTile(
                  value: true,
                  onChanged: (v) {},
                  title: Text('Auto Backup'),
                  secondary: Icon(Icons.cloud),
                ),
                Divider(height: 1),
                SwitchListTile(
                  value: false,
                  onChanged: (v) {},
                  title: Text('Fingerprint Lock'),
                  secondary: Icon(Icons.fingerprint),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.text_fields),
                  title: Text('Font Size'),
                  trailing: Text('Medium'),
                  onTap: () {},
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.language),
                  title: Text('Language'),
                  trailing: Text('English'),
                  onTap: () {},
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.notifications),
                  title: Text('Notifications'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {},
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.backup),
                  title: Text('Backup & Export'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(context, '/backup');
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Trash'),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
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
