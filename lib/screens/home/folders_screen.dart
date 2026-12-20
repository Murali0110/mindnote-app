import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});
  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  List<Map<String, dynamic>> folders = [
    {
      'name': 'Personal',
      'count': 5,
      'icon': Icons.person_rounded,
      'color': Colors.blue,
    },
    {
      'name': 'Work',
      'count': 12,
      'icon': Icons.work_outline_rounded,
      'color': Colors.orange,
    },
    {
      'name': 'Ideas',
      'count': 3,
      'icon': Icons.lightbulb_rounded,
      'color': Colors.green,
    },
    {
      'name': 'Todo',
      'count': 2,
      'icon': Icons.checklist_rounded,
      'color': Colors.pink,
    },
  ];

  void _addFolder() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('New Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Folder name...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.purple),
            child: const Text('Create', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    // ✅ WARNING FIX - Screen innum irukka nu check pannitu dhaan setState
    if (!mounted) return;
    if (name != null && name.isNotEmpty) {
      setState(
        () => folders.add({
          'name': name,
          'count': 0,
          'icon': Icons.folder_rounded,
          'color': AppColors.purple,
        }),
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$name Folder Created ✅')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Folders',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: folders.length,
        itemBuilder: (context, index) {
          final f = folders[index];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${f['name']} - ${f['count']} notes')),
              );
            },
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
              color: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: (f['color'] as Color).withValues(
                      alpha: 0.15,
                    ),
                    radius: 30,
                    child: Icon(f['icon'], color: f['color'], size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    f['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${f['count']} notes',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFolder,
        backgroundColor: AppColors.purple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.create_new_folder_rounded),
      ),
    );
  }
}
