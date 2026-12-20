import 'package:flutter/material.dart';

class NoteModel {
  final String title;
  final String desc;
  final String category;
  final String date;
  final Color color;
  final IconData icon;
  bool isFavorite;

  NoteModel({
    required this.title,
    required this.desc,
    required this.category,
    required this.date,
    required this.color,
    required this.icon,
    this.isFavorite = false,
  });
}
