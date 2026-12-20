import 'package:flutter/material.dart';

class RecentActivityScreen extends StatelessWidget {
  const RecentActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> activities = [
      {
        'title': 'First Note - Edit panniten',
        'time': '10 mins ago',
        'icon': 'edit',
      },
      {
        'title': 'Shopping List - Create panniten',
        'time': '1 hour ago',
        'icon': 'add',
      },
      {
        'title': 'Idea - Delete panniten',
        'time': 'Yesterday',
        'icon': 'delete',
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Recent Activity'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: activities.length,
        itemBuilder: (context, index) {
          IconData icon = Icons.edit;
          if (activities[index]['icon'] == 'add') icon = Icons.add_circle;
          if (activities[index]['icon'] == 'delete') icon = Icons.delete;

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.deepPurple.withValues(alpha: 0.1),
                child: Icon(icon, color: Colors.deepPurple),
              ),
              title: Text(activities[index]['title']!),
              subtitle: Text(activities[index]['time']!),
            ),
          );
        },
      ),
    );
  }
}
