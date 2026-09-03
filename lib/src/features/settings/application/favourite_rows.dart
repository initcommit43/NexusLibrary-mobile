import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/settings_api.dart';
import '../domain/row_order.dart';

part 'favourite_rows.g.dart';

/// The order the reader's favourite rows are shown in, and which of them are paired.
@Riverpod(keepAlive: true)
class FavouriteRows extends _$FavouriteRows {
  @override
  Future<RowOrder> build() => ref.watch(settingsApiProvider).favouriteRows();

  /// Sends the whole arrangement, as the endpoint expects: a drop moves everything after it,
  /// and sending the result is what lets a retry be harmless.
  Future<void> replace(RowOrder rows) async {
    state = AsyncData<RowOrder>(
      await ref.read(settingsApiProvider).replaceFavouriteRows(rows),
    );
  }
}
