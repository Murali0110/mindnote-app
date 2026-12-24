import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class StorageService {
  static const String _notesKey = 'mindnote_notes_v2';
  static const String _foldersKey = 'mindnote_folders_v2';

  static List<Foldermodels> get defaultFolders => [
    Foldermodels(
      id: 'ideas',
      name: 'Ideas',
      iconCode: Icons.lightbulb_outline.codePoint,
      colorValue: 0xFFFFC94D,
    ),
    Foldermodels(
      id: 'personal',
      name: 'Personal',
      iconCode: Icons.person_outline.codePoint,
      colorValue: 0xFFFF8FAB,
    ),
    Foldermodels(
      id: 'work',
      name: 'Work',
      iconCode: Icons.work_outline.codePoint,
      colorValue: 0xFF8ECDF6,
    ),
    Foldermodels(
      id: 'travel',
      name: 'Travel',
      iconCode: Icons.flight_takeoff.codePoint,
      colorValue: 0xFFB5E48C,
    ),
    Foldermodels(
      id: 'favorites',
      name: 'Favorites',
      iconCode: Icons.favorite_outline.codePoint,
      colorValue: 0xFFFF6B6B,
    ),
  ];

  static Future<List<NoteModel>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = prefs.getString(_notesKey) ?? '';
    if (data.isEmpty) return [];
    try {
      return NoteModel.decodeList(data);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, NoteModel.encodeList(notes));
  }

  static Future<List<Foldermodels>> loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = prefs.getString(_foldersKey) ?? '';
    if (data.isEmpty) {
      await saveFolders(defaultFolders);
      return defaultFolders;
    }
    try {
      final folders = Foldermodels.decodeList(data);
      return folders.isEmpty ? defaultFolders : folders;
    } catch (_) {
      return defaultFolders;
    }
  }

  static Future<void> saveFolders(List<Foldermodels> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_foldersKey, Foldermodels.encodeList(folders));
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name') ?? 'Mindnote User';
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
  }

  static Future<String?> getAvatarPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('avatar_path');
  }

  static Future<void> setAvatarPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('avatar_path', path);
  }

  static Future<String> getMotto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_motto') ?? 'Write. Remember. Grow.';
  }

  static Future<void> setMotto(String motto) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_motto', motto);
  }
}
