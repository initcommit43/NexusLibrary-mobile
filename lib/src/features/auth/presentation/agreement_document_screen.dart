import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/document_body.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../domain/agreement.dart';

/// One legal document, read in the app.
///
/// Fetched rather than compiled in: text inside a build cannot be revised without shipping a
/// release, and until every install updated, a reader would be shown one revision while the
/// account recorded acceptance of another. The words and the version arrive in one answer for
/// exactly that reason.
class AgreementDocumentScreen extends ConsumerWidget {
  const AgreementDocumentScreen({required this.document, super.key});

  final Agreement document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);
    final text = ref.watch(agreementTextProvider(document));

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
                // The document's own title once it has arrived, and the name the row that led
                // here used in the meantime, so the heading does not change under the reader.
                text.value?.title ?? document.label,
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              switch (text) {
                AsyncData<AgreementText>(:final value) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Last updated ${value.updated}',
                      style: NexusType.captionMd.copyWith(color: colours.metaText),
                    ),
                    const SizedBox(height: NexusSpacing.md),
                    DocumentBody(markdown: value.markdown),
                  ],
                ),
                AsyncError<AgreementText>(:final error) => Text(
                  error is ApiFailure
                      ? error.message
                      : 'That could not be loaded. Try again in a moment.',
                  style: NexusType.bodySm.copyWith(color: colours.metaText),
                ),
                _ => const Padding(
                  padding: EdgeInsets.only(top: NexusSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept alive per document: these are read, left, and often read again from the row above, and
/// they do not change between one reading and the next.
final agreementTextProvider =
    FutureProvider.family<AgreementText, Agreement>((ref, document) {
      return ref.read(agreementsApiProvider).text(document);
    });
