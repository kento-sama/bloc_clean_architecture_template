import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// A column of fields that scrolls. With a [footer] the main button stays
/// visible at the bottom, also above the keyboard.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.children,
    this.footer = const [],
    this.formKey,
    this.maxWidth = 480,
    this.isCentred,
  });

  final List<Widget> children;

  /// Errors and the main button.
  final List<Widget> footer;
  final GlobalKey<FormState>? formKey;
  final double maxWidth;

  /// By default only a page without a [footer] is centred.
  final bool? isCentred;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // On a phone on its side, or above a keyboard, there is hardly any
      // height. Then the footer scrolls along, so the fields stay visible.
      final isPinned =
          footer.isNotEmpty && constraints.maxHeight >= Breakpoints.short;
      return Column(
        children: [
          // Always at the same place, so the fields keep what was typed.
          Expanded(
            child: SafeArea(
              bottom: !isPinned,
              child: Align(
                alignment: isCentred ?? footer.isEmpty
                    ? Alignment.center
                    : Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [...children, if (!isPinned) ...footer],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (isPinned)
            ActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: footer,
              ),
            ),
        ],
      );
    },
  );
}

class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              message!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        );
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    child: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.isNew = false,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool isNew;
  final String? Function(String? value)? validator;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    validator: widget.validator ?? notEmpty,
    onFieldSubmitted: (_) => widget.onSubmitted?.call(),
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
  );
}

String? notEmpty(String? value) =>
    (value?.trim() ?? '').isEmpty ? 'This is required.' : null;

String? validEmail(String? value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter an email address.';

/// Null for an empty field.
String? optionalText(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}
