import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  // Display name -> Google Font name
  static const Map<String, List<MapEntry<String, String>>> categories = {
    'Sans-Serif (Clean & Modern)': [
      MapEntry('Inter', 'Inter'),
      MapEntry('Roboto', 'Roboto'),
      MapEntry('Helvetica Neue', 'Inter'),
      MapEntry('Montserrat', 'Montserrat'),
      MapEntry('Poppins', 'Poppins'),
      MapEntry('Open Sans', 'Open Sans'),
      MapEntry('Lato', 'Lato'),
      MapEntry('Futura', 'Jost'),
      MapEntry('Satoshi', 'Inter'),
    ],
    'Serif (Classic & Editorial)': [
      MapEntry('Times New Roman', 'Tinos'),
      MapEntry('Georgia', 'Merriweather'),
      MapEntry('Garamond', 'EB Garamond'),
      MapEntry('Playfair Display', 'Playfair Display'),
      MapEntry('Merriweather', 'Merriweather'),
      MapEntry('Baskerville', 'Libre Baskerville'),
      MapEntry('Cinzel', 'Cinzel'),
    ],
    'Slab Serif (Bold & Blocky)': [
      MapEntry('Rockwell', 'Roboto Slab'),
      MapEntry('Roboto Slab', 'Roboto Slab'),
      MapEntry('Courier Prime', 'Courier Prime'),
      MapEntry('Arvo', 'Arvo'),
    ],
    'Script & Handwriting': [
      MapEntry('Pacifico', 'Pacifico'),
      MapEntry('Great Vibes', 'Great Vibes'),
      MapEntry('Dancing Script', 'Dancing Script'),
      MapEntry('Lobster', 'Lobster'),
      MapEntry('Caveat', 'Caveat'),
      MapEntry('Brush Script', 'Yellowtail'),
    ],
    'Monospace (Code & Typewriter)': [
      MapEntry('JetBrains Mono', 'JetBrains Mono'),
      MapEntry('Fira Code', 'Fira Code'),
      MapEntry('Consolas', 'JetBrains Mono'),
      MapEntry('Source Code Pro', 'Source Code Pro'),
      MapEntry('Space Mono', 'Space Mono'),
    ],
    'Display & Decorative': [
      MapEntry('Bebas Neue', 'Bebas Neue'),
      MapEntry('Impact', 'Anton'),
      MapEntry('Anton', 'Anton'),
      MapEntry('Oswald', 'Oswald'),
      MapEntry('Bangers', 'Bangers'),
      MapEntry('Press Start 2P', 'Press Start 2P'),
    ],
  };

  static String googleName(String displayName) {
    for (final list in categories.values) {
      for (final e in list) {
        if (e.key == displayName) return e.value;
      }
    }
    return 'Inter';
  }

  static TextStyle style(
    String displayName, {
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.normal,
    FontStyle fontStyle = FontStyle.normal,
    TextDecoration? decoration,
    Color? color,
    double height = 1.6,
  }) {
    try {
      return GoogleFonts.getFont(
        googleName(displayName),
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        decoration: decoration,
        color: color,
        height: height,
      );
    } catch (_) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        decoration: decoration,
        color: color,
        height: height,
      );
    }
  }
}

class UnicodeStyles {
  static const List<String> names = [
    'Bold Serif',
    'Bold Sans',
    'Italic Serif',
    'Bold Italic',
    'Script',
    'Bold Script',
    'Fraktur Gothic',
    'Bold Gothic',
    'Double-Struck',
    'Monospace',
    'Bubble Circled',
    'Bubble Black',
    'Small Caps',
  ];

  static String _map(
    String text, {
    required int upper,
    required int lower,
    int? digit,
    Map<String, String> exceptions = const {},
  }) {
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      if (exceptions.containsKey(ch)) {
        buffer.write(exceptions[ch]);
      } else if (rune >= 65 && rune <= 90) {
        buffer.writeCharCode(upper + rune - 65);
      } else if (rune >= 97 && rune <= 122) {
        buffer.writeCharCode(lower + rune - 97);
      } else if (digit != null && rune >= 48 && rune <= 57) {
        buffer.writeCharCode(digit + rune - 48);
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }

  static String convert(String style, String text) {
    switch (style) {
      case 'Bold Serif':
        return _map(text, upper: 0x1D400, lower: 0x1D41A, digit: 0x1D7CE);
      case 'Bold Sans':
        return _map(text, upper: 0x1D5D4, lower: 0x1D5EE, digit: 0x1D7EC);
      case 'Italic Serif':
        return _map(
          text,
          upper: 0x1D434,
          lower: 0x1D44E,
          exceptions: {'h': 'ℎ'},
        );
      case 'Bold Italic':
        return _map(text, upper: 0x1D468, lower: 0x1D482);
      case 'Script':
        return _map(
          text,
          upper: 0x1D49C,
          lower: 0x1D4B6,
          exceptions: {
            'B': 'ℬ',
            'E': 'ℰ',
            'F': 'ℱ',
            'H': 'ℋ',
            'I': 'ℐ',
            'L': 'ℒ',
            'M': 'ℳ',
            'R': 'ℛ',
            'e': 'ℯ',
            'g': 'ℊ',
            'o': 'ℴ',
          },
        );
      case 'Bold Script':
        return _map(text, upper: 0x1D4D0, lower: 0x1D4EA);
      case 'Fraktur Gothic':
        return _map(
          text,
          upper: 0x1D504,
          lower: 0x1D51E,
          exceptions: {'C': 'ℭ', 'H': 'ℌ', 'I': 'ℑ', 'R': 'ℜ', 'Z': 'ℨ'},
        );
      case 'Bold Gothic':
        return _map(text, upper: 0x1D56C, lower: 0x1D586);
      case 'Double-Struck':
        return _map(
          text,
          upper: 0x1D538,
          lower: 0x1D552,
          digit: 0x1D7D8,
          exceptions: {
            'C': 'ℂ',
            'H': 'ℍ',
            'N': 'ℕ',
            'P': 'ℙ',
            'Q': 'ℚ',
            'R': 'ℝ',
            'Z': 'ℤ',
          },
        );
      case 'Monospace':
        return _map(text, upper: 0x1D670, lower: 0x1D68A, digit: 0x1D7F6);
      case 'Bubble Circled':
        return _map(text, upper: 0x24B6, lower: 0x24D0, exceptions: {'0': '⓪'});
      case 'Bubble Black':
        return _map(text.toUpperCase(), upper: 0x1F150, lower: 0x1F150);
      case 'Small Caps':
        const map = {
          'a': 'ᴀ',
          'b': 'ʙ',
          'c': 'ᴄ',
          'd': 'ᴅ',
          'e': 'ᴇ',
          'f': 'ꜰ',
          'g': 'ɢ',
          'h': 'ʜ',
          'i': 'ɪ',
          'j': 'ᴊ',
          'k': 'ᴋ',
          'l': 'ʟ',
          'm': 'ᴍ',
          'n': 'ɴ',
          'o': 'ᴏ',
          'p': 'ᴘ',
          'q': 'ǫ',
          'r': 'ʀ',
          's': 'ꜱ',
          't': 'ᴛ',
          'u': 'ᴜ',
          'v': 'ᴠ',
          'w': 'ᴡ',
          'x': 'x',
          'y': 'ʏ',
          'z': 'ᴢ',
        };
        return text.toLowerCase().split('').map((c) => map[c] ?? c).join();
      default:
        return text;
    }
  }
}
