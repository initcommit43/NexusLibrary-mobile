// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What was waiting while the reader was away.
///
/// Polled rather than pushed: the server sweeps every fifteen minutes and this asks. Nothing
/// here assumes that stays true — when push arrives it feeds the same list.
///
/// Kept alive because the unread count belongs to the whole app rather than to whichever
/// screen last looked at it.

@ProviderFor(Notifications)
final notificationsProvider = NotificationsProvider._();

/// What was waiting while the reader was away.
///
/// Polled rather than pushed: the server sweeps every fifteen minutes and this asks. Nothing
/// here assumes that stays true — when push arrives it feeds the same list.
///
/// Kept alive because the unread count belongs to the whole app rather than to whichever
/// screen last looked at it.
final class NotificationsProvider
    extends $AsyncNotifierProvider<Notifications, NotificationFeed> {
  /// What was waiting while the reader was away.
  ///
  /// Polled rather than pushed: the server sweeps every fifteen minutes and this asks. Nothing
  /// here assumes that stays true — when push arrives it feeds the same list.
  ///
  /// Kept alive because the unread count belongs to the whole app rather than to whichever
  /// screen last looked at it.
  NotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsHash();

  @$internal
  @override
  Notifications create() => Notifications();
}

String _$notificationsHash() => r'e943fe173bf26d5f3ea56fa4b58d012553bcde83';

/// What was waiting while the reader was away.
///
/// Polled rather than pushed: the server sweeps every fifteen minutes and this asks. Nothing
/// here assumes that stays true — when push arrives it feeds the same list.
///
/// Kept alive because the unread count belongs to the whole app rather than to whichever
/// screen last looked at it.

abstract class _$Notifications extends $AsyncNotifier<NotificationFeed> {
  FutureOr<NotificationFeed> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NotificationFeed>, NotificationFeed>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NotificationFeed>, NotificationFeed>,
              AsyncValue<NotificationFeed>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How many are new, for a badge. Watching this rather than the whole feed keeps a badge from
/// rebuilding every time a row changes.

@ProviderFor(unreadNotifications)
final unreadNotificationsProvider = UnreadNotificationsProvider._();

/// How many are new, for a badge. Watching this rather than the whole feed keeps a badge from
/// rebuilding every time a row changes.

final class UnreadNotificationsProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// How many are new, for a badge. Watching this rather than the whole feed keeps a badge from
  /// rebuilding every time a row changes.
  UnreadNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadNotificationsHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadNotificationsHash() =>
    r'aa08a65df6bcd9401cc09e1606a3891db834eee7';
