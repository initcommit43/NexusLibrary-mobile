import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/notifications_api.dart';
import '../domain/notification_feed.dart';

part 'notifications_controller.g.dart';

/// What was waiting while the reader was away.
///
/// Polled rather than pushed: the server sweeps every fifteen minutes and this asks. Nothing
/// here assumes that stays true — when push arrives it feeds the same list.
///
/// Kept alive because the unread count belongs to the whole app rather than to whichever
/// screen last looked at it.
@Riverpod(keepAlive: true)
class Notifications extends _$Notifications {
  @override
  Future<NotificationFeed> build() => ref.watch(notificationsApiProvider).waiting();

  /// Refetches. What a pull-to-refresh, or a return to the foreground, is for.
  Future<void> refresh() async {
    state = AsyncData<NotificationFeed>(await ref.read(notificationsApiProvider).waiting());
  }

  /// Both of these take the server's answer whole rather than editing the list here: the row
  /// and the count have to agree, and only one of them knows the count.
  Future<void> markRead(int notificationId) async {
    state = AsyncData<NotificationFeed>(
      await ref.read(notificationsApiProvider).markRead(notificationId),
    );
  }

  Future<void> markAllRead() async {
    state = AsyncData<NotificationFeed>(
      await ref.read(notificationsApiProvider).markAllRead(),
    );
  }
}

/// How many are new, for a badge. Watching this rather than the whole feed keeps a badge from
/// rebuilding every time a row changes.
@riverpod
int unreadNotifications(Ref ref) =>
    ref.watch(notificationsProvider).value?.unread ?? 0;
