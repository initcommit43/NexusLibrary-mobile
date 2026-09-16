import 'detail_json.dart';
import 'detail_view.dart';

/// Reads IGDB's detail payload. A port of the web's `gameDetail.ts`.
///
/// Flat lists where AniList nests edges, and a vocabulary of its own: a game has engines, modes
/// and perspectives where an anime has studios and a season.
MediaDetailView readGameDetail(Map<String, dynamic> detail) {
  final screenshots = readStrings(detail['screenshots']);

  return MediaDetailView(
    // A screenshot is the closest thing a game has to the banner an anime carries.
    banner: screenshots.isEmpty ? null : screenshots.first,
    trailer: _readTrailer(detail),
    staff: _readCompanies(detail),
    tags: <MediaTag>[
      for (final key in const <String>['themes', 'modes', 'perspectives', 'engines'])
        for (final name in readStrings(detail[key])) MediaTag(name: name),
    ],
    links: <ExternalLink>[
      for (final raw in readList(detail['websites']))
        if (readText(readRecord(raw)['url']) case final url?)
          ExternalLink(site: readText(readRecord(raw)['site']) ?? 'Website', url: url),
    ],
    // What the game is made of, and what it is merely like, are two different lists.
    relations: _readRelated(detail, 'related', 'Related'),
    recommendations: _readRelated(detail, 'similar', 'Similar'),
    scores: <DetailScore>[
      ?_score('Critics', detail['criticRating'], detail['criticRatingCount']),
      ?_score('Players', detail['rating'], detail['ratingCount']),
    ],
  );
}

/// No portraits: IGDB knows companies, not faces.
List<DetailPerson> _readCompanies(Map<String, dynamic> detail) => <DetailPerson>[
  for (final raw in readList(detail['companies']))
    if (readText(readRecord(raw)['name']) case final name?)
      DetailPerson(id: name, name: name, role: readText(readRecord(raw)['role'])),
];

List<RelatedTitle> _readRelated(Map<String, dynamic> detail, String key, String fallback) =>
    <RelatedTitle>[
      for (final raw in readList(detail[key]))
        if (readText(readRecord(raw)['name']) case final title?)
          RelatedTitle(
            id: readId(readRecord(raw)['id']) ?? title,
            title: title,
            cover: readText(readRecord(raw)['cover']),
            relation: readText(readRecord(raw)['relation']) ?? fallback,
          ),
    ];

DetailScore? _score(String label, Object? rating, Object? count) {
  if (rating is! num) return null;
  return DetailScore(
    label: label,
    value: '${rating.round()}%',
    hint: count is num ? '${groupThousands(count)} ratings' : null,
  );
}

/// The first video IGDB lists, which is the one it treats as the trailer.
MediaTrailer? _readTrailer(Map<String, dynamic> detail) {
  final videos = readList(detail['videos']);
  final id = videos.isEmpty ? null : readText(readRecord(videos.first)['id']);
  return id == null ? null : MediaTrailer(url: 'https://www.youtube.com/watch?v=$id');
}
