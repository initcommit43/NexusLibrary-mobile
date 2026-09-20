import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// Shared by [InsetField] and the date row beside it, so a row with no text field in it still
/// sits at the height of the ones that have one.
const EdgeInsets insetFieldPadding = EdgeInsets.symmetric(
  horizontal: NexusSpacing.md,
  vertical: NexusSpacing.md,
);

/// One field in an `InsetCard`. Borderless: the card and its separators draw the structure, so
/// a border of its own would be a second box around the same thing.
class InsetField extends StatefulWidget {
  const InsetField({
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String hint;

  /// Whether the field hides what is typed. A field that does gets a control for looking at
  /// it: the commonest reason a password is refused is a typo in the one box nobody can read.
  final bool obscure;

  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  State<InsetField> createState() => _InsetFieldState();
}

class _InsetFieldState extends State<InsetField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return TextField(
      controller: widget.controller,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onSubmitted: widget.onSubmitted,
      style: NexusType.bodyMd.copyWith(color: colours.headingText),
      cursorColor: colours.link,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: NexusType.bodyMd.copyWith(color: colours.metaText),
        border: InputBorder.none,
        contentPadding: insetFieldPadding,
        suffixIcon: widget.obscure
            ? GestureDetector(
                onTap: () => setState(() => _hidden = !_hidden),
                behavior: HitTestBehavior.opaque,
                child: Icon(
                  _hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
                  size: 20,
                  color: colours.metaText,
                  semanticLabel: _hidden ? 'Show password' : 'Hide password',
                ),
              )
            : null,
        suffixIconConstraints: const BoxConstraints(
          // Keeps the glyph off the card edge without stretching the row.
          minWidth: NexusSpacing.minimumTapTarget,
          minHeight: NexusSpacing.minimumTapTarget,
        ),
      ),
    );
  }
}
