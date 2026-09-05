import 'package:flutter/material.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../../core/theme/nexus_type.dart';

/// Why a sign-in or a registration was refused, in the server's own words where it gave any.
///
/// Field errors are joined onto the message rather than pinned to their inputs: the server
/// names its fields in its own vocabulary, and matching those to the boxes on screen would be
/// a mapping to keep in step with a service that is free to add to it.
class AuthFailureText extends StatelessWidget {
  const AuthFailureText({required this.error, super.key}) : _fixed = null;

  /// A refusal this app made on its own, before anything was sent.
  const AuthFailureText.message(String message, {super.key})
      : error = message,
        _fixed = message;

  final Object error;
  final String? _fixed;

  @override
  Widget build(BuildContext context) {
    return Text(
      _fixed ?? _describe(error),
      textAlign: TextAlign.center,
      style: NexusType.captionMd.copyWith(color: NexusPalette.warning),
    );
  }

  String _describe(Object error) {
    if (error is! ApiFailure) {
      return 'Something went wrong. Try again.';
    }
    if (error is ServerFailure && error.fieldErrors.isNotEmpty) {
      return error.fieldErrors.values.join('\n');
    }
    return error.message;
  }
}
