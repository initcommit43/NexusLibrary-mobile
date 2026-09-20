import 'package:flutter/cupertino.dart';

/// Names the shelves and asks once more.
///
/// A confirmation rather than a password, unlike deleting the account: this takes the entries
/// and leaves the account, so the cost of getting it wrong is smaller — but it is still
/// nothing that can be put back, and the shelves are named so nobody clears one they forgot
/// was ticked.
abstract final class ClearLibraryDialog {
  /// Resolves true when the reader confirmed.
  static Future<bool> show(
    BuildContext context, {
    required List<String> shelves,
  }) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Permanently delete everything on these shelves?'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('${shelves.join(', ')}\n\nThis cannot be undone.'),
        ),
        actions: <Widget>[
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
