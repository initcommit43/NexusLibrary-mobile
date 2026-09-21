import '../../../core/domain/source.dart';
import 'book_detail.dart';
import 'detail_json.dart';
import 'film_detail.dart';
import 'game_detail.dart';

/// One shape for a title's own page, whatever produced it. A port of the web's `detailView.ts`.
///
/// Each source is cached as it was sent — nested edges from AniList, flat lists from IGDB —
/// because a cache that rewrites its answers cannot be checked against the source later. So the
/// reading happens here instead: one reader per source, all ending at this view, and the page
/// never learns which source it is showing.
///
/// Every list is optional in effect: an empty one is how a section is told it has nothing to
/// say, and it takes itself off the page.
class MediaDetailView {
  const MediaDetailView({
    this.banner,
    this.trailer,
    this.characters = const <CharacterRole>[],
    this.cast = const <DetailPerson>[],
    this.staff = const <DetailPerson>[],
    this.authors = const <DetailPerson>[],
    this.tags = const <MediaTag>[],
    this.links = const <ExternalLink>[],
    this.relations = const <RelatedTitle>[],
    this.recommendations = const <RelatedTitle>[],
    this.scores = const <DetailScore>[],
    this.statusDistribution = const <Distribution>[],
    this.scoreDistribution = const <Distribution>[],
  });

  static const MediaDetailView empty = MediaDetailView();

  final String? banner;
  final MediaTrailer? trailer;
  final List<CharacterRole> characters;

  /// The people in front of the camera, kept apart from the ones behind it. A source with one
  /// kind of credit leaves this empty and says everything through [staff].
  final List<DetailPerson> cast;
  final List<DetailPerson> staff;
  final List<DetailPerson> authors;
  final List<MediaTag> tags;
  final List<ExternalLink> links;
  final List<RelatedTitle> relations;

  /// Titles like this one, which is a different claim from being part of it: a sequel belongs
  /// to the same work, a game that plays similarly is only a suggestion.
  final List<RelatedTitle> recommendations;

  /// Ratings stated rather than charted, for a source that reports one number.
  final List<DetailScore> scores;
  final List<Distribution> statusDistribution;
  final List<Distribution> scoreDistribution;
}

class DetailPerson {
  const DetailPerson({required this.id, required this.name, this.image, this.role});

  final String id;
  final String name;
  final String? image;
  final String? role;
}

class CharacterRole {
  const CharacterRole({required this.character, this.voiceActor});

  final DetailPerson character;
  final DetailPerson? voiceActor;
}

class MediaTag {
  const MediaTag({required this.name, this.rank = 0, this.spoiler = false});

  final String name;

  /// How strongly the tag applies, out of a hundred. Nought where the source does not weigh
  /// its tags, which is every source but AniList.
  final int rank;
  final bool spoiler;
}

/// One bar of a distribution. [key] is the source's own word, kept for colouring by status.
class Distribution {
  const Distribution({required this.key, required this.label, required this.amount});

  final String key;
  final String label;
  final int amount;
}

class ExternalLink {
  const ExternalLink({required this.site, required this.url, this.language});

  final String site;
  final String url;
  final String? language;
}

/// A title related to this one, from either side of the relation.
class RelatedTitle {
  const RelatedTitle({
    required this.id,
    required this.title,
    required this.relation,
    this.cover,
    this.type,
    this.format,
    this.year,
  });

  final String id;
  final String title;
  final String? cover;

  /// "Sequel", "Side story", "Similar": the source's words, tidied.
  final String relation;

  /// ANIME or MANGA where a source distinguishes them.
  final String? type;
  final String? format;
  final int? year;
}

class DetailScore {
  const DetailScore({required this.label, required this.value, this.count});

  final String label;
  final String value;

  /// How many ratings the figure rests on, where the source says. Ninety-four percent from
  /// sixty people and ninety-four percent from twelve thousand are not the same claim, and the
  /// percentage alone cannot tell them apart.
  final int? count;
}

/// A trailer is shown as its still. Only YouTube is read, as on the web.
class MediaTrailer {
  const MediaTrailer({required this.url, this.thumbnail});

  final String url;
  final String? thumbnail;
}

/// Which reader a stored detail needs, by the source that wrote it.
///
/// A source with no reader returns the empty view rather than failing, so its page is the hero
/// and the facts and no empty sections.
MediaDetailView readDetail(Source source, Map<String, dynamic> detail) {
  if (detail.isEmpty) return MediaDetailView.empty;

  return switch (source) {
    Source.anilist => _readAniList(detail),
    Source.igdb => readGameDetail(detail),
    Source.tmdb => readFilmDetail(detail),
    Source.openLibrary => readBookDetail(detail),
    Source.unknown => MediaDetailView.empty,
  };
}

MediaDetailView _readAniList(Map<String, dynamic> detail) => MediaDetailView(
  banner: readText(detail['bannerImage']),
  trailer: _readAniListTrailer(detail),
  characters: _readCharacters(detail),
  staff: _readStaff(detail),
  tags: _readTags(detail),
  links: _readLinks(detail),
  relations: _readRelations(detail),
  statusDistribution: readStatusDistribution(detail),
  scoreDistribution: readScoreDistribution(detail),
);

DetailPerson? _person(Object? node, Object? role) {
  final found = readRecord(node);
  final id = readId(found['id']);
  if (id == null) return null;
  return DetailPerson(
    id: id,
    name: readText(readRecord(found['name'])['full']) ?? id,
    image: readText(readRecord(found['image'])['medium']),
    role: humanise(role),
  );
}

List<CharacterRole> _readCharacters(Map<String, dynamic> detail) => <CharacterRole>[
  for (final raw in readList(readRecord(detail['characters'])['edges']))
    ?_character(readRecord(raw)),
];

CharacterRole? _character(Map<String, dynamic> edge) {
  final character = _person(edge['node'], edge['role']);
  if (character == null) return null;
  // Only Japanese voice actors are asked for, so at most one comes back.
  final voices = readList(edge['voiceActors']);
  return CharacterRole(
    character: character,
    voiceActor: voices.isEmpty ? null : _person(voices.first, 'Japanese'),
  );
}

List<DetailPerson> _readStaff(Map<String, dynamic> detail) => <DetailPerson>[
  for (final raw in readList(readRecord(detail['staff'])['edges']))
    ?_person(readRecord(raw)['node'], readRecord(raw)['role']),
];

List<MediaTag> _readTags(Map<String, dynamic> detail) => <MediaTag>[
  for (final raw in readList(detail['tags']))
    if (readText(readRecord(raw)['name']) case final name?)
      MediaTag(
        name: name,
        rank: switch (readRecord(raw)['rank']) {
          final num rank => rank.round(),
          _ => 0,
        },
        spoiler: readRecord(raw)['isMediaSpoiler'] == true,
      ),
];

List<ExternalLink> _readLinks(Map<String, dynamic> detail) => <ExternalLink>[
  for (final raw in readList(detail['externalLinks']))
    if ((readText(readRecord(raw)['site']), readText(readRecord(raw)['url'])) case (
      final site?,
      final url?,
    ))
      ExternalLink(site: site, url: url, language: readText(readRecord(raw)['language'])),
];

List<RelatedTitle> _readRelations(Map<String, dynamic> detail) => <RelatedTitle>[
  for (final raw in readList(readRecord(detail['relations'])['edges']))
    if (readId(readRecord(readRecord(raw)['node'])['id']) case final id?)
      _relation(readRecord(raw), id),
];

RelatedTitle _relation(Map<String, dynamic> edge, String id) {
  final node = readRecord(edge['node']);
  final titles = readRecord(node['title']);
  final year = readRecord(node['startDate'])['year'];
  return RelatedTitle(
    id: id,
    title:
        readText(titles['english']) ??
        readText(titles['romaji']) ??
        readText(titles['native']) ??
        id,
    cover: readText(readRecord(node['coverImage'])['large']),
    relation: humanise(edge['relationType']) ?? 'Related',
    type: readText(node['type']),
    format: readText(node['format']),
    year: year is int ? year : null,
  );
}

MediaTrailer? _readAniListTrailer(Map<String, dynamic> detail) {
  final trailer = readRecord(detail['trailer']);
  final id = readText(trailer['id']);
  if (id == null || trailer['site'] != 'youtube') return null;
  return MediaTrailer(
    url: 'https://www.youtube.com/watch?v=$id',
    thumbnail: readText(trailer['thumbnail']),
  );
}

/// Shared with Open Library, which writes its reading-log counts in AniList's shape.
List<Distribution> readStatusDistribution(Map<String, dynamic> detail) => <Distribution>[
  for (final raw in readList(readRecord(detail['stats'])['statusDistribution']))
    if ((readText(readRecord(raw)['status']), readRecord(raw)['amount']) case (
      final status?,
      final int amount,
    ))
      Distribution(key: status, label: humanise(status)!, amount: amount),
];

List<Distribution> readScoreDistribution(Map<String, dynamic> detail) => <Distribution>[
  for (final raw in readList(readRecord(detail['stats'])['scoreDistribution']))
    if ((readRecord(raw)['score'], readRecord(raw)['amount']) case (
      final int score,
      final int amount,
    ))
      Distribution(key: '$score', label: '$score', amount: amount),
];
