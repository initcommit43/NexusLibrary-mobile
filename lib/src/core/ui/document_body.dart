import 'package:flutter/material.dart';

import '../theme/nexus_colors.dart';
import '../theme/nexus_spacing.dart';
import '../theme/nexus_type.dart';

/// Renders the Markdown subset the agreement documents are written in.
///
/// Hand-rolled rather than pulled from a package, because the subset is fixed and enforced by
/// the server's own build: `##` and `###` headings, paragraphs, `- ` list items, inline
/// `code`, and `[label](/path)` links. No tables, bold, ordered lists or HTML, and no chance
/// of any appearing later without the backend breaking first. A general Markdown renderer
/// would be several thousand lines to support a grammar that is five rules long.
///
/// Links are drawn but not followed: every one of them points at another page of the same
/// document set, and there is nothing useful to do with a relative path until those pages are
/// routes here.
class DocumentBody extends StatelessWidget {
  const DocumentBody({required this.markdown, super.key});

  final String markdown;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final block in _parse(markdown)) ...<Widget>[
          switch (block.kind) {
            _BlockKind.heading2 => Padding(
              padding: const EdgeInsets.only(top: NexusSpacing.md),
              child: Text(
                block.text,
                style: NexusType.headingMd.copyWith(color: colours.headingText),
              ),
            ),
            _BlockKind.heading3 => Padding(
              padding: const EdgeInsets.only(top: NexusSpacing.xs),
              child: Text(
                block.text,
                style: NexusType.bodyStrong.copyWith(color: colours.headingText),
              ),
            ),
            _BlockKind.bullet => Padding(
              padding: const EdgeInsets.only(left: NexusSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('•  ', style: NexusType.bodySm.copyWith(color: colours.metaText)),
                  Expanded(child: _inline(context, block.text)),
                ],
              ),
            ),
            _BlockKind.paragraph => _inline(context, block.text),
          },
          const SizedBox(height: NexusSpacing.xs),
        ],
      ],
    );
  }

  /// Inline `code` and `[label](/path)`. The label is kept and the target dropped: the
  /// destinations are other documents, and none of them is a screen here yet.
  Widget _inline(BuildContext context, String text) {
    final colours = NexusColors.of(context);
    final base = NexusType.bodySm.copyWith(color: colours.metaText);
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'`([^`]+)`|\[([^\]]+)\]\(([^)]+)\)');

    var at = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > at) {
        spans.add(TextSpan(text: text.substring(at, match.start)));
      }
      final code = match.group(1);
      if (code != null) {
        spans.add(
          TextSpan(
            text: code,
            style: base.copyWith(
              color: colours.headingText,
              backgroundColor: colours.cardSurface,
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: match.group(2), style: base.copyWith(color: colours.link)));
      }
      at = match.end;
    }
    if (at < text.length) {
      spans.add(TextSpan(text: text.substring(at)));
    }

    return Text.rich(TextSpan(style: base, children: spans));
  }

  /// Blank lines separate blocks; a run of ordinary lines is one paragraph, because the source
  /// wraps its prose and a line break inside a sentence is not a break in it.
  static List<_Block> _parse(String markdown) {
    final blocks = <_Block>[];
    final paragraph = StringBuffer();

    void flush() {
      if (paragraph.isNotEmpty) {
        blocks.add(_Block(_BlockKind.paragraph, paragraph.toString().trim()));
        paragraph.clear();
      }
    }

    for (final raw in markdown.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
      } else if (line.startsWith('### ')) {
        flush();
        blocks.add(_Block(_BlockKind.heading3, line.substring(4).trim()));
      } else if (line.startsWith('## ')) {
        flush();
        blocks.add(_Block(_BlockKind.heading2, line.substring(3).trim()));
      } else if (line.startsWith('- ')) {
        flush();
        blocks.add(_Block(_BlockKind.bullet, line.substring(2).trim()));
      } else {
        if (paragraph.isNotEmpty) paragraph.write(' ');
        paragraph.write(line);
      }
    }
    flush();
    return blocks;
  }
}

enum _BlockKind { heading2, heading3, bullet, paragraph }

class _Block {
  const _Block(this.kind, this.text);

  final _BlockKind kind;
  final String text;
}
