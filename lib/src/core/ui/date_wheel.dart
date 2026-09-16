import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode, showCupertinoModalPopup;
import 'package:flutter/widgets.dart';

import '../theme/nexus_colors.dart';

/// Opens the iOS date wheel in a popup from the foot of the screen.
///
/// Every date the reader sets goes through this one wheel, so a birth date and the day a
/// series was started are picked the same way.
Future<void> showDateWheel(
  BuildContext context, {
  required DateTime initial,
  required ValueChanged<DateTime> onChanged,
  DateTime? earliest,
  DateTime? latest,
}) {
  // Dropped first, or the field that had it takes the focus back as the popup closes and the
  // keyboard comes up over the date that was just picked.
  FocusScope.of(context).unfocus();
  final colours = NexusColors.of(context);

  return showCupertinoModalPopup<void>(
    context: context,
    builder: (context) => Container(
      height: 216,
      color: colours.cardSurface,
      child: SafeArea(
        top: false,
        child: CupertinoDatePicker(
          mode: CupertinoDatePickerMode.date,
          initialDateTime: initial,
          minimumDate: earliest,
          maximumDate: latest,
          onDateTimeChanged: onChanged,
        ),
      ),
    ),
  );
}

const List<String> _monthAbbreviations = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Sep 14, 2000", as the iOS picker writes it in English. By hand, since the app carries no
/// date-formatting package and this is the only shape it needs.
String shortDate(DateTime date) =>
    '${_monthAbbreviations[date.month - 1]} ${date.day}, ${date.year}';
