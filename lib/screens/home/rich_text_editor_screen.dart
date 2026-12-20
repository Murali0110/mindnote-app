import 'package:flutter/material.dart';

class RichTextEditorScreen extends StatelessWidget {
  const RichTextEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Rich Text Editor'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Done',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(onPressed: () {}, icon: Icon(Icons.format_bold)),
                IconButton(onPressed: () {}, icon: Icon(Icons.format_italic)),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.format_underline),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.format_list_bulleted),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.format_list_numbered),
                ),
                IconButton(onPressed: () {}, icon: Icon(Icons.color_lens)),
              ],
            ),
          ),
          Divider(height: 1),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: TextField(
                maxLines: null,
                expands: true,
                decoration: InputDecoration(
                  hintText:
                      'Inga rich text la type pannu...\nBold, Italic ellam use pannalaam!',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
