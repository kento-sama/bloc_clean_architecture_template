import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Large number keys inside the screen. Unlike the keyboard of the phone they
/// never cover the field or the button below.
///
/// The field that belongs to it uses [TextInputType.none], so a connected
/// keyboard still works.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.maxDigits,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  final int maxDigits;

  static const _keyHeight = 56.0;

  void _replace(int start, int end, String key) {
    final text = controller.text.replaceRange(start, end, key);
    if (text.length > maxDigits) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + key.length),
    );
    onChanged();
  }

  void _press(String key) {
    unawaited(HapticFeedback.selectionClick());
    final selection = _selection;
    _replace(selection.start, selection.end, key);
  }

  void _delete() {
    unawaited(HapticFeedback.selectionClick());
    final selection = _selection;
    if (!selection.isCollapsed) {
      _replace(selection.start, selection.end, '');
    } else if (selection.start > 0) {
      _replace(selection.start - 1, selection.start, '');
    }
  }

  void _clear() => _replace(0, controller.text.length, '');

  /// A field that never had the focus has no cursor. Then type at the end.
  TextSelection get _selection => controller.selection.isValid
      ? controller.selection
      : TextSelection.collapsed(offset: controller.text.length);

  @override
  Widget build(BuildContext context) => TextFieldTapRegion(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (final row in [
          const ['1', '2', '3'],
          const ['4', '5', '6'],
          const ['7', '8', '9'],
          const ['', '0', '<'],
        ])
          Row(
            spacing: 8,
            children: [for (final key in row) Expanded(child: _key(key))],
          ),
      ],
    ),
  );

  Widget _key(String key) => switch (key) {
    '' => const SizedBox(height: _keyHeight),
    '<' => _PadKey(
      height: _keyHeight,
      onPressed: _delete,
      onLongPress: _clear,
      child: const Icon(
        Icons.backspace_outlined,
        semanticLabel: 'Delete the last digit',
      ),
    ),
    _ => _PadKey(
      key: Key('pad-$key'),
      height: _keyHeight,
      onPressed: () => _press(key),
      child: Text(key),
    ),
  };
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    super.key,
    required this.height,
    required this.onPressed,
    this.onLongPress,
    required this.child,
  });

  final double height;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      style: TextButton.styleFrom(
        minimumSize: Size.fromHeight(height),
        backgroundColor: theme.colorScheme.surfaceContainerHigh,
        foregroundColor: theme.colorScheme.onSurface,
        textStyle: theme.textTheme.headlineSmall,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: child,
    );
  }
}
