import 'package:flutter/material.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> archivedNotes = [
      {'title': 'Old Project Note', 'desc': 'Idhu archive panniten...'},
      {'title': 'Pazhaya Idea', 'desc': 'Ippo theva illa...'},
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Archive'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: archivedNotes.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Icon(Icons.archive, color: Colors.grey),
              title: Text(
                archivedNotes[index]['title']!,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(archivedNotes[index]['desc']!),
              trailing: IconButton(
                onPressed: () {},
                icon: Icon(Icons.unarchive),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/detail');
              },
            ),
          );
        },
      ),
    );
  }
}
