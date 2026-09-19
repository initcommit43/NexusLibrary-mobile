import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/detail_routes.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/nexus_tab_bar.dart';
import '../../../routing/app_routes.dart';
import '../application/home_shelves.dart';
import '../domain/home_shelf.dart';
import 'widgets/glass_button.dart';
import 'widgets/shelf_carousel.dart';

/// The first screen of the app: one module's shelves, led by what is about to air.
///
/// Which module that is comes from the last one used rather than from a picker — see
/// `CurrentModule`. The header's left control goes back to the picker; the right one goes to
/// notifications.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final shelves = ref.watch(homeShelvesProvider);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async => ref.refresh(homeShelvesProvider.future),
          child: CustomScrollView(
            // Always scrollable so the pull-to-refresh works on a short or failed page.
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              const SliverToBoxAdapter(child: _Header()),
              switch (shelves) {
                // Any value held, not only settled data: stepping a card's progress rebuilds
                // the shelves, and the page must not blank to a spinner for one number.
                AsyncValue(:final value?) => _Shelves(shelves: value),
                AsyncError(:final error) => _Filler(child: _Failed(error: error)),
                _ => const _Filler(child: CircularProgressIndicator()),
              },
              // Room for the bar that floats over the foot of the screen.
              const SliverToBoxAdapter(
                child: SizedBox(height: NexusTabBar.reservedHeight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NexusSpacing.screenMargin,
        NexusSpacing.xs,
        NexusSpacing.screenMargin,
        NexusSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                // Pushed, so the module picker can be dismissed with a rightward swipe as
                // well as by its own control.
                onPressed: () => context.pushNamed(AppRoute.modules.name),
              ),
              GlassButton(
                icon: CupertinoIcons.bell_fill,
                onPressed: () => context.pushNamed(AppRoute.activity.name),
              ),
            ],
          ),
          const SizedBox(height: NexusSpacing.md),
          Text(
            'NexusLibrary',
            // The wordmark sits outside the type ramp on purpose: it is set tighter and
            // heavier than displayXl, which is a brand decision rather than a text tier.
            style: NexusType.displayXl.copyWith(
              color: colours.headingText,
              fontWeight: FontWeight.w600,
              letterSpacing: -3,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Shelves extends StatelessWidget {
  const _Shelves({required this.shelves});

  final List<HomeShelf> shelves;

  @override
  Widget build(BuildContext context) {
    if (shelves.isEmpty) {
      return const _Filler(child: _Empty());
    }
    return SliverList.separated(
      itemCount: shelves.length,
      separatorBuilder: (context, index) => const SizedBox(height: NexusSpacing.lg),
      itemBuilder: (context, index) {
        final shelf = shelves[index];
        final mediaType = shelf.mediaType;
        return ShelfCarousel(
          shelf: shelf,
          onSeeAll: mediaType == null
              ? null
              : () => openShelf(
                  context,
                  mediaType: mediaType,
                  shelfId: shelf.key,
                  label: shelf.label,
                ),
        );
      },
    );
  }
}

/// Holds a single message in whatever room is left under the header.
class _Filler extends StatelessWidget {
  const _Filler({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.all(NexusSpacing.xl),
      child: Center(child: child),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Text(
    'Nothing here yet. Track something and it turns up on this page.',
    textAlign: TextAlign.center,
    style: NexusType.bodySm.copyWith(color: NexusColors.of(context).metaText),
  );
}

class _Failed extends StatelessWidget {
  const _Failed({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'Could not load your shelves.',
          style: NexusType.bodyMd.copyWith(color: colours.headingText),
        ),
        const SizedBox(height: NexusSpacing.xs),
        Text(
          '$error',
          textAlign: TextAlign.center,
          style: NexusType.captionMd.copyWith(color: colours.metaText),
        ),
      ],
    );
  }
}
