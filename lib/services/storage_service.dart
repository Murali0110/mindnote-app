import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note_model.dart';

class StorageService {
  static const String _notesKey = 'mindnote_notes_v2';
  static const String _foldersKey = 'mindnote_folders_v2';

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>>? _userDoc() {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static CollectionReference<Map<String, dynamic>>? _notesRef() {
    return _userDoc()?.collection('notes');
  }

  static CollectionReference<Map<String, dynamic>>? _foldersRef() {
    return _userDoc()?.collection('folders');
  }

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

  // ---------- NOTES ----------
  static Future<List<NoteModel>> _loadLocalNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = prefs.getString(_notesKey) ?? '';
    if (data.isEmpty) return [];
    try {
      return NoteModel.decodeList(data);
    } catch (_) {
      return [];
    }
  }

  static Future<void> _saveLocalNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notesKey, NoteModel.encodeList(notes));
  }

  static Future<List<NoteModel>> loadNotes() async {
    final ref = _notesRef();
    if (ref == null) return _loadLocalNotes();
    try {
      final snap = await ref.get();
      if (snap.docs.isEmpty) {
        final local = await _loadLocalNotes();
        if (local.isNotEmpty) await saveNotes(local);
        return local;
      }
      final notes = snap.docs.map((d) => NoteModel.fromJson(d.data())).toList();
      await _saveLocalNotes(notes);
      return notes;
    } catch (_) {
      return _loadLocalNotes();
    }
  }

  static Future<void> saveNotes(List<NoteModel> notes) async {
    await _saveLocalNotes(notes);
    final ref = _notesRef();
    if (ref == null) return;
    try {
      final existing = await ref.get();
      final keepIds = notes.map((n) => n.id).toSet();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in existing.docs) {
        if (!keepIds.contains(doc.id)) batch.delete(doc.reference);
      }
      for (final note in notes) {
        batch.set(ref.doc(note.id), note.toJson());
      }
      await batch.commit();
    } catch (_) {}
  }

  // ---------- FOLDERS ----------
  static Future<List<Foldermodels>> _loadLocalFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = prefs.getString(_foldersKey) ?? '';
    if (data.isEmpty) return defaultFolders;
    try {
      final folders = Foldermodels.decodeList(data);
      return folders.isEmpty ? defaultFolders : folders;
    } catch (_) {
      return defaultFolders;
    }
  }

  static Future<void> _saveLocalFolders(List<Foldermodels> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_foldersKey, Foldermodels.encodeList(folders));
  }

  static Future<List<Foldermodels>> loadFolders() async {
    final ref = _foldersRef();
    if (ref == null) return _loadLocalFolders();
    try {
      final snap = await ref.get();
      if (snap.docs.isEmpty) {
        final local = await _loadLocalFolders();
        await saveFolders(local);
        return local;
      }
      final folders = snap.docs
          .map((d) => Foldermodels.fromJson(d.data()))
          .toList();
      await _saveLocalFolders(folders);
      return folders;
    } catch (_) {
      return _loadLocalFolders();
    }
  }

  static Future<void> saveFolders(List<Foldermodels> folders) async {
    await _saveLocalFolders(folders);
    final ref = _foldersRef();
    if (ref == null) return;
    try {
      final existing = await ref.get();
      final keepIds = folders.map((f) => f.id).toSet();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in existing.docs) {
        if (!keepIds.contains(doc.id)) batch.delete(doc.reference);
      }
      for (final folder in folders) {
        batch.set(ref.doc(folder.id), folder.toJson());
      }
      await batch.commit();
    } catch (_) {}
  }

  // ---------- PROFILE ----------
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final local = prefs.getString('user_name');
    try {
      final doc = await _userDoc()?.get();
      final cloud = doc?.data()?['name'] as String?;
      if (cloud != null && cloud.isNotEmpty) {
        await prefs.setString('user_name', cloud);
        return cloud;
      }
    } catch (_) {}
    return local ?? 'Mindnote User';
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    try {
      await _userDoc()?.set({'name': name}, SetOptions(merge: true));
    } catch (_) {}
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
    final local = prefs.getString('user_motto');
    try {
      final doc = await _userDoc()?.get();
      final cloud = doc?.data()?['motto'] as String?;
      if (cloud != null && cloud.isNotEmpty) {
        await prefs.setString('user_motto', cloud);
        return cloud;
      }
    } catch (_) {}
    return local ?? 'Write. Remember. Grow.';
  }

  static Future<void> setMotto(String motto) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_motto', motto);
    try {
      await _userDoc()?.set({'motto': motto}, SetOptions(merge: true));
    } catch (_) {}
  }
}
