import 'package:flutter/material.dart';

import '../../../../core/domain/media_type.dart';
import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_spacing.dart';
import '../../../../core/theme/nexus_type.dart';
import '../../../catalog/domain/detail_view.dart';
import '../../../catalog/domain/media_facts.dart';
import 'detail_section.dart';

/// The People tab: who made it, and who is in it.
class PeopleTab extends StatelessWidget {
  const PeopleTab({required this.mediaType, required this.view, super.key});

  final MediaType mediaType;
  final MediaDetailView view;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (view.cast.isNotEmpty) PeopleCarousel(title: 'Cast', people: view.cast),
        if (view.staff.isNotEmpty)
          PeopleCarousel(title: creditsLabel(mediaType), people: view.staff),
        if (view.characters.isNotEmpty)
          DetailSection(
            title: 'Characters',
            gap: NexusSpacing.md,
            child: Column(
              children: <Widget>[
                for (final (index, role) in view.characters.indexed) ...<Widget>[
                  if (index > 0) const SizedBox(height: NexusSpacing.md),
                  _CharacterPair(role: role),
                ],
              ],
            ),
          ),
        if (view.authors.isNotEmpty) PeopleCarousel(title: 'Authors', people: view.authors),
      ],
    );
  }
}

/// People two to a column, in columns that scroll sideways past the screen edge.
class PeopleCarousel extends StatelessWidget {
  const PeopleCarousel({required this.title, required this.people, super.key});

  static const double _columnWidth = 290;
  static const double _photo = 72;

  final String title;
  final List<DetailPerson> people;

  @override
  Widget build(BuildContext context) {
    final columns = (people.length / 2).ceil();
    final rows = people.length == 1 ? 1 : 2;

    return DetailSection(
      title: title,
      gap: NexusSpacing.md,
      inset: false,
      child: SizedBox(
        height: _photo * rows + NexusSpacing.md * (rows - 1),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          // No right inset: the last column is meant to be cut by the edge.
          padding: const EdgeInsets.only(left: NexusSpacing.screenMargin),
          itemCount: columns,
          separatorBuilder: (context, index) => const SizedBox(width: NexusSpacing.lg),
          itemBuilder: (context, column) => SizedBox(
            width: _columnWidth,
            child: Column(
              children: <Widget>[
                _Person(person: people[column * 2]),
                if (column * 2 + 1 < people.length) ...<Widget>[
                  const SizedBox(height: NexusSpacing.md),
                  _Person(person: people[column * 2 + 1]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.person});

  final DetailPerson person;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Row(
      children: <Widget>[
        DetailPortrait(size: PeopleCarousel._photo, image: person.image),
        const SizedBox(width: NexusSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                person.name,
                style: NexusType.bodyMd.copyWith(color: colours.headingText, height: 1.2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (person.role != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  person.role!,
                  style: NexusType.bodySm.copyWith(color: colours.metaText, height: 1.2),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A character beside the actor who voices them, which is how both are usually recalled.
class _CharacterPair extends StatelessWidget {
  const _CharacterPair({required this.role});

  static const double _photo = 56;

  final CharacterRole role;

  @override
  Widget build(BuildContext context) {
    final voice = role.voiceActor;

    return Row(
      children: <Widget>[
        Expanded(
          child: Row(
            children: <Widget>[
              DetailPortrait(size: _photo, image: role.character.image),
              const SizedBox(width: NexusSpacing.sm),
              Expanded(child: _Names(person: role.character, end: false)),
            ],
          ),
        ),
        Expanded(
          child: voice == null
              ? const SizedBox.shrink()
              : Row(
                  children: <Widget>[
                    Expanded(child: _Names(person: voice, end: true)),
                    const SizedBox(width: NexusSpacing.sm),
                    DetailPortrait(size: _photo, image: voice.image),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Names extends StatelessWidget {
  const _Names({required this.person, required this.end});

  final DetailPerson person;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final align = end ? TextAlign.right : TextAlign.left;

    return Column(
      crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          person.name,
          style: NexusType.bodySm.copyWith(color: colours.headingText, height: 1.2),
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (person.role != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            person.role!,
            style: NexusType.captionMd.copyWith(color: colours.metaText, height: 1.2),
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
