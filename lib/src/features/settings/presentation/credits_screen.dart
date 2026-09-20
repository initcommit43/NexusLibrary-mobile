import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../domain/credit.dart';

/// Where the catalogue comes from, and what is owed for it.
///
/// In the app rather than behind a link, unlike the agreements: this is not a document the
/// reader accepts at a version, it is an attribution several of these licences require to be
/// shown. A link out would put it behind a tap and a network the reader may not have.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.xs,
            NexusSpacing.screenMargin,
            NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Credits',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'NexusLibrary holds no catalogue of its own. Every title, cover, release date '
                'and synopsis comes from one of the services below, and each of them made that '
                'data available on terms this page is part of keeping.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              for (final credit in nexusCredits) ...<Widget>[
                _CreditEntry(credit: credit, onOpen: () => _open(credit.url)),
                const SizedBox(height: NexusSpacing.lg),
              ],
              Text(
                'Typefaces',
                style: NexusType.headingMd.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Wrap(
                children: <Widget>[
                  for (final font in nexusFontCredits) ...<Widget>[
                    GestureDetector(
                      onTap: () => _open(font.url),
                      child: Text(
                        font.name,
                        style: NexusType.bodySm.copyWith(color: colours.link),
                      ),
                    ),
                    Text(
                      ' (${font.licence})'
                      '${font == nexusFontCredits.last ? '.' : ' and '}',
                      style: NexusType.bodySm.copyWith(color: colours.metaText),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: NexusSpacing.lg),
              Text(
                'Trademarks',
                style: NexusType.headingMd.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'All product names, logos and brands are the property of their owners. Naming '
                'a service here identifies where data came from; it does not imply that the '
                'service endorses, certifies or is affiliated with NexusLibrary.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreditEntry extends StatelessWidget {
  const _CreditEntry({required this.credit, required this.onOpen});

  final Credit credit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final notice = credit.required;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          onTap: onOpen,
          behavior: HitTestBehavior.opaque,
          child: Text(
            credit.name,
            style: NexusType.bodyStrong.copyWith(color: colours.link),
          ),
        ),
        const SizedBox(height: NexusSpacing.xxs),
        Text(
          credit.use,
          style: NexusType.bodySm.copyWith(color: colours.metaText),
        ),
        if (notice != null) ...<Widget>[
          const SizedBox(height: NexusSpacing.xs),
          // Set apart from the description on purpose: this is the wording the licence
          // demands, not a sentence about the service.
          DecoratedBox(
            decoration: BoxDecoration(
              color: colours.cardSurface,
              borderRadius: BorderRadius.circular(NexusRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NexusSpacing.sm,
                vertical: NexusSpacing.xs,
              ),
              child: Text(
                notice,
                style: NexusType.captionMd.copyWith(color: colours.headingText),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
