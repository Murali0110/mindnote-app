import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LockService {
  static Future<bool> verify(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('locked_notes_pin');
    if (!context.mounted) return false;
    if (savedPin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('First Profile > Locked Notes la PIN set pannu'),
        ),
      );
      return false;
    }
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Locked Note'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Enter PIN',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) =>
              Navigator.pop(context, controller.text.trim() == savedPin),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim() == savedPin),
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    if (result != true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wrong PIN')));
    }
    return result == true;
  }
}
