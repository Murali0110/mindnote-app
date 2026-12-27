import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_fonts.dart';
import '../../models/note_model.dart';
import '../../services/storage_service.dart';

class RichTextEditorScreen extends StatefulWidget {
  const RichTextEditorScreen({super.key});
  @override
  State<RichTextEditorScreen> createState() => _RichTextEditorScreenState();
}

class _RichTextEditorScreenState extends State<RichTextEditorScreen> {
  late QuillController _quill;
  NoteModel? _note;
  bool _loaded = false;
  String _font = 'Inter';
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _quill = QuillController.basic();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is NoteModel) {
      _note = args;
      _font = args.fontFamily;
      Document doc;
      if (args.richText.isNotEmpty) {
        doc = Document.fromJson(jsonDecode(args.richText) as List<dynamic>);
      } else {
        final clean = args.desc.replaceAll('**', '').replaceAll('__', '');
        doc = Document()..insert(0, clean);
      }
      _quill = QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
      );
    }
  }

  @override
  void dispose() {
    _quill.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String get _googleFamily =>
      GoogleFonts.getFont(AppFonts.googleName(_font)).fontFamily ?? _font;

  void _applyFont(String font) {
    setState(() => _font = font);
    final attribute = Attribute.fromKeyValue('font', _googleFamily);
    final length = _quill.document.length;
    if (length > 1) {
      _quill.formatText(0, length - 1, attribute);
    }
    _quill.formatSelection(attribute);
  }

  void _applyUnicode(String style) {
    final selection = _quill.selection;
    if (!selection.isValid || selection.start == selection.end) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('First text select pannu da')),
      );
      return;
    }
    final selected = _quill.document.getPlainText(
      selection.start,
      selection.end - selection.start,
    );
    final converted = UnicodeStyles.convert(style, selected);
    _quill.replaceText(
      selection.start,
      selection.end - selection.start,
      converted,
      TextSelection(
        baseOffset: selection.start,
        extentOffset: selection.start + converted.length,
      ),
    );
  }

  void _showFontPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Font Style',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            for (final category in AppFonts.categories.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Text(
                  category.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
              for (final font in category.value)
                ListTile(
                  title: Text(
                    font.key,
                    style: AppFonts.style(font.key, fontSize: 20),
                  ),
                  subtitle: Text(
                    'AaBbCc 123',
                    style: AppFonts.style(font.key, fontSize: 15),
                  ),
                  trailing: _font == font.key
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    _applyFont(font.key);
                  },
                ),
            ],
            const Padding(
              padding: EdgeInsets.only(top: 20, bottom: 8),
              child: Text(
                'Unicode Text Styles (text select panni click pannu)',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            for (final style in UnicodeStyles.names)
              ListTile(
                title: Text(UnicodeStyles.convert(style, style)),
                subtitle: Text(UnicodeStyles.convert(style, 'AaBbCc 123')),
                onTap: () {
                  Navigator.pop(context);
                  _applyUnicode(style);
                },
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_note != null) {
      final notes = await StorageService.loadNotes();
      final index = notes.indexWhere((n) => n.id == _note!.id);
      if (index != -1) {
        notes[index] = notes[index].copyWith(
          desc: _quill.document.toPlainText().trim(),
          richText: jsonEncode(_quill.document.toDelta().toJson()),
          fontFamily: _font,
        );
        await StorageService.saveNotes(notes);
      }
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _note?.title.isNotEmpty == true ? _note!.title : 'Rich Text Editor',
        ),
        actions: [TextButton(onPressed: _save, child: const Text('Done'))],
      ),
      body: Column(
        children: [
          Row(
            children: [
              TextButton.icon(
                onPressed: _showFontPicker,
                icon: const Icon(Icons.font_download_outlined),
                label: Text(_font),
              ),
            ],
          ),
          QuillSimpleToolbar(
            controller: _quill,
            config: const QuillSimpleToolbarConfig(
              showFontFamily: false,
              showFontSize: true,
              showBoldButton: true,
              showItalicButton: true,
              showUnderLineButton: true,
              showStrikeThrough: true,
              showColorButton: true,
              showBackgroundColorButton: true,
              showClearFormat: true,
              showAlignmentButtons: true,
              showLeftAlignment: true,
              showCenterAlignment: true,
              showRightAlignment: true,
              showJustifyAlignment: true,
              showHeaderStyle: true,
              showListNumbers: true,
              showListBullets: true,
              showListCheck: true,
              showCodeBlock: false,
              showQuote: true,
              showIndent: true,
              showLink: false,
              showUndo: true,
              showRedo: true,
              showSearchButton: false,
              showSubscript: false,
              showSuperscript: false,
              showInlineCode: false,
              showDirection: false,
              showLineHeightButton: false,
              multiRowsDisplay: false,
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: QuillEditor(
              controller: _quill,
              focusNode: _focusNode,
              scrollController: _scrollController,
              config: const QuillEditorConfig(
                placeholder: 'Inga type pannu da...',
                autoFocus: true,
                padding: EdgeInsets.all(20),
                scrollable: true,
                expands: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
