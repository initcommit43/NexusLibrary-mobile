import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/source.dart';
import '../../../core/domain/tracking_status.dart';
import '../domain/tracked_item.dart';
import 'library_controller.dart';

part 'tracked_status.g.dart';

/// The reader's own status for a title, or null when it is not in their library.
///
/// Looked up by the catalogue's identity rather than an entry id, because the covers that ask
/// — catalogue shelves, search, a studio's titles — only know the title, not whether anyone
/// tracks it. Read from the library already held, so a screen of covers costs no requests, and
/// a status changed anywhere re-badges every cover showing that title. A cover rebuilds only
/// when its own answer changes, not on every edit to the library.
///
/// Null while the library is still loading too: a cover without a badge is the honest thing
/// to draw before the answer is known.
@riverpod
TrackingStatus? trackedStatus(Ref ref, Source source, String externalId) =>
    ref.watch(trackedEntryProvider(source, externalId))?.status;

/// The reader's whole entry for a title, or null when it is not in their library.
///
/// What a cover's status menu opens the edit sheet with. Kept apart from [trackedStatus] so a
/// cover still rebuilds only when its badge changes: this one answers differently for every
/// edit to the entry, and a shelf of covers should not redraw because a note was typed.
@riverpod
TrackedItem? trackedEntry(Ref ref, Source source, String externalId) => ref
    .watch(libraryProvider)
    .value
    ?.where((entry) => entry.source == source && entry.externalId == externalId)
    .firstOrNull;
