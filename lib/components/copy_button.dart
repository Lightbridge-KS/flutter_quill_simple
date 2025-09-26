import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';

class CopyButton extends StatefulWidget {
  final QuillController controller;

  const CopyButton({
    super.key,
    required this.controller,
  });

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onDocumentChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onDocumentChanged);
    super.dispose();
  }

  void _onDocumentChanged() {
    setState(() {});
  }

  Future<void> _copyToClipboard(BuildContext context) async {
    final plainText = widget.controller.document.toPlainText();

    if (plainText.trim().isNotEmpty) {
      try {
        final delta = widget.controller.document.toDelta();
        final htmlConverter = QuillDeltaToHtmlConverter(delta.toJson());
        final html = htmlConverter.convert();

        final item = DataWriterItem();
        item.add(Formats.plainText(plainText));
        item.add(Formats.htmlText(html));

        await SystemClipboard.instance?.write([item]);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Copied formatted text to clipboard')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Copy failed: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.document.toPlainText().trim().isNotEmpty;

    return IconButton(
      onPressed: hasText ? () => _copyToClipboard(context) : null,
      icon: const Icon(Icons.copy),
      tooltip: 'Copy formatted text',
    );
  }
}