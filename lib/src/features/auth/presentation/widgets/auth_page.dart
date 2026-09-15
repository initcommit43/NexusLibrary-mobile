import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoIcons, showCupertinoModalPopup;
import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';

/// The shell both auth screens sit in: the wordmark, a line about the product, and the form.
///
/// Shared rather than copied so the two screens cannot drift apart — they differ only in their
/// blurb, their fields and their footer.
class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.blurb,
    required this.children,
    this.footer,
    super.key,
  });

  /// Below the status bar. Not centred: a form that jumps as fields are added reads as two
  /// different screens rather than one.
  static const double _topInset = 112;

  final String blurb;
  final List<Widget> children;

  /// Sits at the foot of the screen rather than under the form. The way to the other auth
  /// screen is not part of the task in hand, and directly under the button it would be the
  /// second thing read after it.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      // The default already lifts the body clear of the keyboard, which is what keeps the
      // footer sitting just above it rather than behind it.
      body: GestureDetector(
        // Anywhere that is not a field or a control dismisses the keyboard. Translucent so
        // the taps that do belong to something still reach it: hit testing runs deepest
        // first, and this only catches what nothing else wanted.
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: _topInset,
                    left: NexusSpacing.screenMargin,
                    right: NexusSpacing.screenMargin,
                    bottom: NexusSpacing.xl,
                  ),
                  child: Column(
                    children: <Widget>[
                      Text(
                        'NexusLibrary',
                        // Outside the type ramp on purpose: the wordmark is set tighter and
                        // heavier than displayXl, a brand decision rather than a text tier.
                        style: NexusType.displayXl.copyWith(
                          color: colours.headingText,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -3,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: NexusSpacing.xs),
                      Text(
                        blurb,
                        textAlign: TextAlign.center,
                        style: NexusType.bodySm.copyWith(
                          color: colours.metaText,
                        ),
                      ),
                      const SizedBox(height: NexusSpacing.xl),
                      ...children,
                    ],
                  ),
                ),
              ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: NexusSpacing.screenMargin,
                    right: NexusSpacing.screenMargin,
                    bottom: NexusSpacing.xs,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared by [AuthField] and [AuthDateField], so a row with no text field in it still sits at
/// the height of the ones that have one.
const EdgeInsets _fieldPadding = EdgeInsets.symmetric(
  horizontal: NexusSpacing.md,
  vertical: NexusSpacing.md,
);

/// One field in an [InsetCard]. Borderless: the card and its separators draw the structure,
/// so a border of its own would be a second box around the same thing.
class AuthField extends StatefulWidget {
  const AuthField({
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
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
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
        contentPadding: _fieldPadding,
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

/// A date in an [InsetCard], drawn as iOS draws its collapsed date picker: the label on the
/// left and, once a date is chosen, that date in a pill on the right.
///
/// Empty until something is picked rather than opening on a default. A prefilled date is one a
/// person can submit without ever looking at it, which is the wrong way for an age check to go.
class AuthDateField extends StatelessWidget {
  const AuthDateField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The earliest birth date the server accepts. The wheel stops there rather than offering
  /// years that would only come back refused.
  static final DateTime _earliest = DateTime(1900);

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    // Dropped first, or the field that had it takes the focus back as the sheet closes and the
    // keyboard comes up over the date that was just picked.
    FocusScope.of(context).unfocus();
    final colours = NexusColors.of(context);
    final now = DateTime.now();
    // Midnight rather than now: the picker asserts its initial date is not past its maximum,
    // and a wheel with no time column has nowhere to show the difference.
    final today = DateTime(now.year, now.month, now.day);

    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 216,
        color: colours.cardSurface,
        child: SafeArea(
          top: false,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: value ?? today,
            minimumDate: _earliest,
            maximumDate: today,
            onDateTimeChanged: onChanged,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final picked = value;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: () => _pick(context),
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: _fieldPadding,
                  child: Text(
                    label,
                    style: NexusType.bodyMd.copyWith(
                      color: picked == null ? colours.metaText : colours.headingText,
                    ),
                  ),
                ),
              ),
              if (picked != null)
                Padding(
                  padding: const EdgeInsets.only(right: NexusSpacing.md),
                  child: _DatePill(date: picked),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.date});

  /// Apple's `tertiarySystemFill`, which is what iOS fills this pill with. The design system
  /// has no token for it.
  static const Color _fill = Color.fromRGBO(118, 118, 128, 0.12);

  static const double _height = 34;

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(NexusRadius.full),
      ),
      child: Text(
        _shortDate(date),
        style: NexusType.bodyMd.copyWith(color: colours.headingText),
      ),
    );
  }
}

const List<String> _monthAbbreviations = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Sep 14, 2000", as the iOS picker writes it in English. By hand, since the app carries no
/// date-formatting package and this is the one place it needs this shape.
String _shortDate(DateTime date) =>
    '${_monthAbbreviations[date.month - 1]} ${date.day}, ${date.year}';

/// A link under the form, or at the foot of the screen.
///
/// The prompt is optional: "Forgot password?" is the whole thought, where the way to the other
/// screen needs a question in front of it.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.action,
    required this.onPressed,
    this.prompt,
    super.key,
  });

  final String? prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexusSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (prompt != null) ...<Widget>[
              Text(
                prompt!,
                style: NexusType.captionMd.copyWith(color: colours.metaText),
              ),
              const SizedBox(width: NexusSpacing.xxs),
            ],
            Text(
              action,
              style: NexusType.buttonMd.copyWith(color: colours.link),
            ),
          ],
        ),
      ),
    );
  }
}
