import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../core/domain/media_type.dart';
import '../core/domain/source.dart';
import '../features/auth/domain/agreement.dart';
import 'app_routes.dart';

/// Opens a title's page over whatever is on screen.
///
/// The one way in, so every cover that leads to a title spells the path the same way: with the
/// source's wire name, which is what [sourceFromPath] reads back.
Future<void> openMedia(
  BuildContext context, {
  required Source source,
  required String externalId,
}) => context.pushNamed<void>(
  AppRoute.media.name,
  pathParameters: <String, String>{'source': source.wire, 'externalId': externalId},
);

/// Opens the catalogue search over whatever is on screen.
Future<void> openSearch(BuildContext context) => context.pushNamed<void>(AppRoute.search.name);

/// Opens one shelf at its full length.
///
/// The label travels with it rather than being looked up again: the row that was tapped
/// already knows what it is called.
Future<void> openShelf(
  BuildContext context, {
  required MediaType mediaType,
  required String shelfId,
  required String label,
}) => context.pushNamed<void>(
  AppRoute.shelf.name,
  pathParameters: <String, String>{'mediaType': mediaType.wire, 'shelf': shelfId},
  queryParameters: <String, String>{'label': label},
);

/// The media type a path names, or [MediaType.unknown] for one this build has never heard of,
/// which a link written by a newer build can carry. The server refuses it and the screen says so,
/// the way [sourceFromPath] leaves it.
MediaType mediaTypeFromPath(String? wire) {
  for (final type in MediaType.values) {
    if (type != MediaType.unknown && type.wire == wire) return type;
  }
  return MediaType.unknown;
}

/// Opens a studio's page over whatever is on screen.
Future<void> openStudio(BuildContext context, {required Source source, required String studioId}) =>
    context.pushNamed<void>(
      AppRoute.studio.name,
      pathParameters: <String, String>{'source': source.wire, 'studioId': studioId},
    );

/// The source a path names, or [Source.unknown] for one this build has never heard of, which a
/// link written by a newer build can carry. The server refuses it, and the screen shows why.
Source sourceFromPath(String? wire) => Source.values.firstWhere(
  (source) => source != Source.unknown && source.wire == wire,
  orElse: () => Source.unknown,
);

/// Opens one legal document over whatever is on screen.
Future<void> openAgreement(BuildContext context, Agreement document) =>
    context.pushNamed<void>(
      AppRoute.agreementDocument.name,
      pathParameters: <String, String>{'document': document.wire},
    );
