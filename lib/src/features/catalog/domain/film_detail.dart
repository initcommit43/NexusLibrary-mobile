import 'detail_json.dart';
import 'detail_view.dart';

/// Reads TMDB's detail payload. A port of the web's `filmDetail.ts`.
///
/// People where a game has companies: TMDB knows faces, the cast with the part each played and
/// the crew with the job.
MediaDetailView readFilmDetail(Map<String, dynamic> detail) {
  final backdrops = readStrings(detail['backdrops']);
  final videos = readList(detail['videos']);
  final trailerId = videos.isEmpty ? null : readText(readRecord(videos.first)['id']);
  final rating = detail['voteAverage'];
  final votes = detail['voteCount'];

  return MediaDetailView(
    // The widest still TMDB has is what a film has instead of the banner an anime carries.
    banner: backdrops.isEmpty ? null : backdrops.first,
    trailer: trailerId == null
        ? null
        : MediaTrailer(url: 'https://www.youtube.com/watch?v=$trailerId'),
    cast: _readPeople(detail, 'cast'),
    staff: _readPeople(detail, 'crew'),
    tags: <MediaTag>[for (final name in readStrings(detail['keywords'])) MediaTag(name: name)],
    links: <ExternalLink>[
      for (final raw in readList(detail['links']))
        if (readText(readRecord(raw)['url']) case final url?)
          ExternalLink(site: readText(readRecord(raw)['site']) ?? 'Website', url: url),
    ],
    recommendations: <RelatedTitle>[
      for (final raw in readList(detail['recommendations']))
        if ((readText(readRecord(raw)['name']), readId(readRecord(raw)['id'])) case (
          final title?,
          final id?,
        ))
          RelatedTitle(
            id: id,
            title: title,
            cover: readText(readRecord(raw)['cover']),
            relation: 'Similar',
            year: int.tryParse(readFact(readRecord(raw)['year']) ?? ''),
          ),
    ],
    // TMDB rates out of ten; every other score on the page is a percentage.
    scores: <DetailScore>[
      if (rating is num && rating > 0)
        DetailScore(
          label: 'Viewers',
          value: '${(rating * 10).round()}%',
          hint: votes is num && votes > 0 ? '${groupThousands(votes)} votes' : null,
        ),
    ],
  );
}

List<DetailPerson> _readPeople(Map<String, dynamic> detail, String key) => <DetailPerson>[
  for (final raw in readList(detail[key]))
    if (readText(readRecord(raw)['name']) case final name?)
      DetailPerson(
        // A name is all TMDB gives to key on, and two people can share one; the role is what
        // separates an actor from the director of the same name.
        id: '$name-${readText(readRecord(raw)['role']) ?? ''}',
        name: name,
        image: readText(readRecord(raw)['image']),
        role: readText(readRecord(raw)['role']),
      ),
];
