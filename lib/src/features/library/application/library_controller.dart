import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/entries_api.dart';
import '../domain/entry_update.dart';
import '../domain/track_request.dart';
import '../domain/tracked_item.dart';

part 'library_controller.g.dart';

/// Everything the reader is tracking.
///
/// Writes return the row the server saved and it is folded into the list in place: no
/// mutation puts the whole library back into loading, because one card changing status must
/// not blank the screen it sits on. Failures are left to the caller — a screen that started
/// the write is the only thing that knows where to say so.
@riverpod
class Library extends _$Library {
  @override
  Future<List<TrackedItem>> build() => ref.watch(entriesApiProvider).list();

  Future<TrackedItem> track(TrackRequest request) async {
    final added = await ref.read(entriesApiProvider).track(request);
    _amend((current) => <TrackedItem>[...current, added]);
    return added;
  }

  Future<TrackedItem> edit(int entryId, EntryUpdate change) async {
    final saved = await ref.read(entriesApiProvider).update(entryId, change);
    // A screen reading this entry on its own would otherwise go on showing what was replaced.
    ref.invalidate(entryProvider(entryId));
    _amend(
      (current) => <TrackedItem>[
        for (final entry in current) entry.id == entryId ? saved : entry,
      ],
    );
    return saved;
  }

  Future<void> remove(int entryId) async {
    await ref.read(entriesApiProvider).delete(entryId);
    _amend((current) => current.where((entry) => entry.id != entryId).toList());
  }

  void _amend(List<TrackedItem> Function(List<TrackedItem> current) change) {
    final current = state.value;
    if (current == null) {
      // Nothing is loaded to amend — the write still landed, so fetch rather than invent.
      ref.invalidateSelf();
      return;
    }
    state = AsyncData<List<TrackedItem>>(change(current));
  }
}

/// One entry, read on its own. The library list is not a substitute: a detail screen can be
/// opened from a notification with nothing else loaded.
@riverpod
Future<TrackedItem> entry(Ref ref, int entryId) =>
    ref.watch(entriesApiProvider).get(entryId);
