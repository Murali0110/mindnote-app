import 'package:flutter/material.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> folders = [
      {
        'name': 'Personal',
        'count': 5,
        'icon': Icons.person,
        'color': Colors.blue,
      },
      {'name': 'Work', 'count': 12, 'icon': Icons.work, 'color': Colors.orange},
      {
        'name': 'Ideas',
        'count': 3,
        'icon': Icons.lightbulb,
        'color': Colors.green,
      },
      {
        'name': 'Shopping',
        'count': 2,
        'icon': Icons.shopping_cart,
        'color': Colors.pink,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Folders'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: folders.length,
        itemBuilder: (context, index) {
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: folders[index]['color'].withOpacity(0.15),
                  radius: 30,
                  child: Icon(
                    folders[index]['icon'],
                    color: folders[index]['color'],
                    size: 28,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  folders[index]['name'],
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '${folders[index]['count']} notes',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        child: Icon(Icons.create_new_folder),
      ),
    );
  }
}
