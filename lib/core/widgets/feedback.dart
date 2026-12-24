import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Asks for one line of text. Null when cancelled.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String initial = '',
  bool obscure = false,
  bool digitsOnly = false,
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    label: label,
    action: action,
    initial: initial,
    obscure: obscure,
    digitsOnly: digitsOnly,
    maxLength: maxLength,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.action,
    required this.initial,
    required this.obscure,
    required this.digitsOnly,
    required this.maxLength,
  });

  final String title;
  final String label;
  final String action;
  final String initial;
  final bool obscure;
  final bool digitsOnly;
  final int? maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  // Selected, so typing replaces the old value.
  late final _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.initial,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.initial.length,
      ),
    ),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final text = widget.obscure ? _text.text : _text.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: TextField(
      controller: _text,
      autofocus: true,
      obscureText: widget.obscure,
      maxLength: widget.maxLength,
      keyboardType: widget.digitsOnly ? TextInputType.number : null,
      inputFormatters: [
        if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
      ],
      textCapitalization: widget.obscure
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      decoration: InputDecoration(labelText: widget.label),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: Text(widget.action)),
    ],
  );
}
