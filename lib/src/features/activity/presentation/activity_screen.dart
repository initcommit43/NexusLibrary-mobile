import 'package:flutter/cupertino.dart' show CupertinoIcons, CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../../notifications/application/notifications_controller.dart';
import '../application/activity_feed.dart';
import '../domain/feed_copy.dart';
import 'widgets/feed_row.dart';

/// Which half of the feed is on screen.
enum _Feed { notifications, activity }

/// What was waiting, and what the reader has done.
///
/// Both halves live on one screen because they answer the same question from two sides — what
/// has happened since I last looked — and a phone has no room to make that two destinations.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  _Feed _showing = _Feed.notifications;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            if (_showing == _Feed.notifications) {
              await ref.read(notificationsProvider.notifier).refresh();
            } else {
              ref.invalidate(activityFeedProvider);
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    NexusSpacing.screenMargin,
                    NexusSpacing.xs,
                    NexusSpacing.screenMargin,
                    NexusSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      GlassButton(
                        icon: CupertinoIcons.chevron_back,
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(height: NexusSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            // The title follows the tab rather than naming the screen: the
                            // two halves are what the reader came for, and the page itself
                            // has no name they would recognise.
                            _showing == _Feed.notifications ? 'Notifications' : 'Activity',
                            // The same treatment the wordmark uses, so a sub-page still
                            // reads as the same product.
                            style: NexusType.displayXl.copyWith(
                              color: colours.headingText,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -3,
                              height: 1.3,
                            ),
                          ),
                          _MarkAllRead(showing: _showing),
                        ],
                      ),
                      const SizedBox(height: NexusSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<_Feed>(
                          groupValue: _showing,
                          backgroundColor: colours.elevatedSurface,
                          thumbColor: colours.cardSurface,
                          onValueChanged: (value) {
                            if (value != null) setState(() => _showing = value);
                          },
                          children: <_Feed, Widget>{
                            _Feed.notifications: _Segment(
                              label: 'Notifications',
                              selected: _showing == _Feed.notifications,
                            ),
                            _Feed.activity: _Segment(
                              label: 'Activity',
                              selected: _showing == _Feed.activity,
                            ),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showing == _Feed.notifications)
                const _Notifications()
              else
                const _Activity(),
              const SliverToBoxAdapter(child: SizedBox(height: NexusSpacing.xl)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clears the unread marks in one go.
///
/// Kept on both tabs rather than shown only where it works. It has nothing to do on the
/// activity half, but a control that comes and goes as the tab changes reads as the screen
/// rearranging itself — so it stays put and goes quiet instead. The same rule covers a
/// notifications list with nothing unread in it.
class _MarkAllRead extends ConsumerWidget {
  const _MarkAllRead({required this.showing});

  final _Feed showing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final unread = ref.watch(unreadNotificationsProvider);
    final live = showing == _Feed.notifications && unread > 0;

    return GestureDetector(
      onTap: live ? () => ref.read(notificationsProvider.notifier).markAllRead() : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xs),
        child: Text(
          'Mark all read',
          style: NexusType.buttonMd.copyWith(
            color: live ? colours.link : colours.disabledText,
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NexusSpacing.xs),
      child: Text(
        label,
        style: NexusType.captionMd.copyWith(
          color: selected ? colours.headingText : colours.metaText,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _Notifications extends ConsumerWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(notificationsProvider);

    return switch (feed) {
      AsyncData(:final value) when value.items.isEmpty =>
        const _Message('Nothing waiting. Episodes turn up here as they air.'),
      AsyncData(:final value) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
          child: InsetCard(
            separatorInset: FeedRow.textInset,
            children: <Widget>[
              for (final item in value.items)
                _Swipeable(
                  id: item.id,
                  // Only an unread row has anything to do, so only an unread row moves.
                  enabled: !item.isRead,
                  onSwiped: () => ref.read(notificationsProvider.notifier).markRead(item.id),
                  child: FeedRow(
                    title: item.title,
                    note: notificationMessage(item),
                    when: relativeAge(item.createdAt),
                    coverUrl: item.coverUrl,
                    unread: !item.isRead,
                    onPressed: item.isRead
                        ? null
                        : () => ref.read(notificationsProvider.notifier).markRead(item.id),
                  ),
                ),
            ],
          ),
        ),
      ),
      AsyncError(:final error) => _Message('$error'),
      _ => const _Waiting(),
    };
  }
}

/// A row that marks itself read when dragged aside.
///
/// The row stays put afterwards rather than disappearing: marking something read changes
/// how it looks, not whether it happened, and a list that shortens under the thumb loses the
/// place the reader was keeping. So the drag is refused once it has done its work, and the
/// row springs back with its dot gone.
class _Swipeable extends StatelessWidget {
  const _Swipeable({
    required this.id,
    required this.child,
    required this.enabled,
    required this.onSwiped,
  });

  /// The notification's own id, so a row keeps its identity as the list is refetched.
  final int id;

  final Widget child;
  final bool enabled;
  final VoidCallback onSwiped;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Dismissible(
      key: ValueKey<int>(id),
      direction: DismissDirection.endToStart,
      background: const ColoredBox(
        color: NexusPalette.primary,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: NexusSpacing.lg),
            child: Icon(
              CupertinoIcons.checkmark,
              size: 20,
              color: NexusPalette.onPrimary,
            ),
          ),
        ),
      ),
      confirmDismiss: (direction) async {
        onSwiped();
        return false;
      },
      child: child,
    );
  }
}

class _Activity extends ConsumerWidget {
  const _Activity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(activityFeedProvider);

    return switch (feed) {
      AsyncData(:final value) when value.isEmpty =>
        const _Message('Nothing yet. What you track turns up here.'),
      AsyncData(:final value) => SliverList.separated(
        itemCount: groupByDay(value).length,
        separatorBuilder: (context, index) => const SizedBox(height: NexusSpacing.lg),
        itemBuilder: (context, index) => _Day(group: groupByDay(value)[index]),
      ),
      AsyncError(:final error) => _Message('$error'),
      _ => const _Waiting(),
    };
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.group});

  final ActivityGroup group;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            dayLabel(group.day),
            style: NexusType.captionMd.copyWith(color: colours.metaText),
          ),
          const SizedBox(height: NexusSpacing.xs),
          InsetCard(
            separatorInset: FeedRow.textInset,
            children: <Widget>[
              for (final event in group.events)
                FeedRow(
                  // A run belongs to no title, so it says what it moved instead.
                  title: event.type.isRun ? runTitle(event) : event.title ?? 'Untitled',
                  note: describeActivity(event),
                  when: clockTime(event.createdAt),
                  coverUrl: event.coverUrl,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: NexusType.bodySm.copyWith(color: NexusColors.of(context).metaText),
        ),
      ),
    ),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const SliverFillRemaining(
    hasScrollBody: false,
    child: Center(child: CircularProgressIndicator()),
  );
}
