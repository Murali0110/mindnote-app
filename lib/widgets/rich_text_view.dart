import 'package:flutter/material.dart';
import '../constants/app_fonts.dart';

class RichTextView extends StatelessWidget {
  final String text;
  final String fontFamily;
  const RichTextView({
    super.key,
    required this.text,
    this.fontFamily = 'Inter',
  });

  List<TextSpan> _spans(String line) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'(\*\*.+?\*\*|__.+?__|\*.+?\*)');
    int start = 0;
    for (final match in pattern.allMatches(line)) {
      if (match.start > start) {
        spans.add(TextSpan(text: line.substring(start, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      } else if (token.startsWith('__')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      start = match.end;
    }
    if (start < line.length) {
      spans.add(TextSpan(text: line.substring(start)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in text.split('\n'))
          if (line.startsWith('# '))
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                line.substring(2),
                style: AppFonts.style(
                  fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else if (line.startsWith('## '))
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                line.substring(3),
                style: AppFonts.style(
                  fontFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: RichText(
                text: TextSpan(
                  style: AppFonts.style(fontFamily, color: Colors.black87),
                  children: _spans(line),
                ),
              ),
            ),
      ],
    );
  }
}
