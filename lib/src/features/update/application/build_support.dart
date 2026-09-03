import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/client_version_api.dart';
import '../domain/app_version.dart';

part 'build_support.g.dart';

/// The version of the build that is actually installed, read from the bundle rather than from
/// anything compiled in by hand, so it cannot drift from what the store shows.
@Riverpod(keepAlive: true)
Future<AppVersion?> installedVersion(Ref ref) async =>
    AppVersion.tryParse((await PackageInfo.fromPlatform()).version);

/// Whether this build is still one the deployment will answer to.
///
/// Fails open, and deliberately: every way this check can go wrong — no signal, a refused
/// request, a version string either side cannot read — ends with the app usable. Locking
/// somebody out of their library because their train went into a tunnel would be a worse
/// failure than letting a stale build talk to the server for one more session.
@Riverpod(keepAlive: true)
Future<bool> buildIsSupported(Ref ref) async {
  final installed = await ref.watch(installedVersionProvider.future);
  if (installed == null) {
    return true;
  }

  try {
    final minimum = await ref.watch(clientVersionApiProvider).minimumSupported();
    return minimum == null || installed >= minimum;
  } on Object {
    return true;
  }
}
