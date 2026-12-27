import 'dart:convert';
import 'package:flutter/material.dart';

class TodoItem {
  final String id;
  final String text;
  final bool isDone;

  const TodoItem({required this.id, required this.text, this.isDone = false});

  TodoItem copyWith({String? text, bool? isDone}) {
    return TodoItem(
      id: id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'isDone': isDone};

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'] as String,
      text: json['text'] as String,
      isDone: json['isDone'] as bool? ?? false,
    );
  }
}

class NoteModel {
  final String id;
  final String title;
  final String desc;
  final String category;
  final String folderId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? reminderAt;
  final int colorValue;
  final int iconCode;
  final bool isFavorite;
  final bool isPinned;
  final bool isArchived;
  final bool isDeleted;
  final bool isLocked;
  final DateTime? deletedAt;
  final String? imagePath;
  final String? audioPath;
  final List<TodoItem> todos;
  final String fontFamily;
  final String richText;

  const NoteModel({
    required this.id,
    required this.title,
    required this.desc,
    required this.category,
    this.folderId = 'ideas',
    required this.createdAt,
    required this.updatedAt,
    this.reminderAt,
    required this.colorValue,
    required this.iconCode,
    this.isFavorite = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isDeleted = false,
    this.isLocked = false,
    this.deletedAt,
    this.imagePath,
    this.audioPath,
    this.todos = const [],
    this.fontFamily = 'Inter',
    this.richText = '',
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');
  String get date => '${createdAt.day}/${createdAt.month}/${createdAt.year}';

  int get doneTodoCount => todos.where((t) => t.isDone).length;
  bool get isTodoFinished => todos.isNotEmpty && doneTodoCount == todos.length;

  NoteModel copyWith({
    String? title,
    String? desc,
    String? category,
    String? folderId,
    DateTime? reminderAt,
    bool clearReminder = false,
    int? colorValue,
    int? iconCode,
    bool? isFavorite,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    bool? isLocked,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    String? imagePath,
    String? audioPath,
    List<TodoItem>? todos,
    String? fontFamily,
    String? richText,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      desc: desc ?? this.desc,
      category: category ?? this.category,
      folderId: folderId ?? this.folderId,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      reminderAt: clearReminder ? null : (reminderAt ?? this.reminderAt),
      colorValue: colorValue ?? this.colorValue,
      iconCode: iconCode ?? this.iconCode,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      isLocked: isLocked ?? this.isLocked,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      imagePath: imagePath ?? this.imagePath,
      audioPath: audioPath ?? this.audioPath,
      todos: todos ?? this.todos,
      fontFamily: fontFamily ?? this.fontFamily,
      richText: richText ?? this.richText,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'desc': desc,
      'category': category,
      'folderId': folderId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'reminderAt': reminderAt?.toIso8601String(),
      'colorValue': colorValue,
      'iconCode': iconCode,
      'isFavorite': isFavorite,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'isDeleted': isDeleted,
      'isLocked': isLocked,
      'deletedAt': deletedAt?.toIso8601String(),
      'imagePath': imagePath,
      'audioPath': audioPath,
      'todos': todos.map((t) => t.toJson()).toList(),
      'fontFamily': fontFamily,
      'richText': richText,
    };
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      desc: json['desc'] as String? ?? '',
      category: json['category'] as String? ?? 'Ideas',
      folderId: json['folderId'] as String? ?? 'ideas',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      reminderAt: json['reminderAt'] == null
          ? null
          : DateTime.parse(json['reminderAt'] as String),
      colorValue: json['colorValue'] as int? ?? 0xFF6C4DFF,
      iconCode: json['iconCode'] as int? ?? Icons.note.codePoint,
      isFavorite: json['isFavorite'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      isDeleted: json['isDeleted'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
      imagePath: json['imagePath'] as String?,
      audioPath: json['audioPath'] as String?,
      fontFamily: json['fontFamily'] as String? ?? 'Inter',
      richText: json['richText'] as String? ?? '',
      todos: (json['todos'] as List<dynamic>? ?? [])
          .map((e) => TodoItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  static String encodeList(List<NoteModel> notes) {
    return jsonEncode(notes.map((n) => n.toJson()).toList());
  }

  static List<NoteModel> decodeList(String data) {
    if (data.isEmpty) return [];
    final List<dynamic> list = jsonDecode(data) as List<dynamic>;
    return list
        .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class Foldermodels {
  final String id;
  final String name;
  final int iconCode;
  final int colorValue;

  const Foldermodels({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
  });

  Color get color => Color(colorValue);
  IconData get icon => IconData(iconCode, fontFamily: 'MaterialIcons');

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCode': iconCode,
      'colorValue': colorValue,
    };
  }

  factory Foldermodels.fromJson(Map<String, dynamic> json) {
    return Foldermodels(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCode: json['iconCode'] as int,
      colorValue: json['colorValue'] as int,
    );
  }

  static String encodeList(List<Foldermodels> folders) {
    return jsonEncode(folders.map((f) => f.toJson()).toList());
  }

  static List<Foldermodels> decodeList(String data) {
    if (data.isEmpty) return [];
    final List<dynamic> list = jsonDecode(data) as List<dynamic>;
    return list
        .map((e) => Foldermodels.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
