import 'detail_json.dart';
import 'detail_view.dart';

/// Reads Open Library's work record. A port of the web's `bookDetail.ts`.
///
/// No cast, no trailer, nothing like a related title — in their place the people who wrote it
/// and what other readers made of it.
MediaDetailView readBookDetail(Map<String, dynamic> detail) {
  final average = detail['ratingAverage'];
  final count = detail['ratingCount'];

  return MediaDetailView(
    authors: <DetailPerson>[
      for (final raw in readList(detail['authors']))
        if (readText(readRecord(raw)['name']) case final name?)
          DetailPerson(
            id: name,
            name: name,
            image: readText(readRecord(raw)['image']),
            role: readText(readRecord(raw)['lived']),
          ),
    ],
    tags: <MediaTag>[for (final name in readStrings(detail['subjects'])) MediaTag(name: name)],
    links: <ExternalLink>[
      for (final raw in readList(detail['links']))
        if (readText(readRecord(raw)['url']) case final url?)
          ExternalLink(site: readText(readRecord(raw)['site']) ?? 'Website', url: url),
    ],
    // Open Library rates out of five; a page that changed scale by medium would be misread.
    scores: <DetailScore>[
      if (average is num && average > 0)
        DetailScore(
          label: 'Readers',
          value: '${(average * 20).round()}%',
          hint: count is num ? '${groupThousands(count)} ratings' : null,
        ),
    ],
    // Written in the shape AniList writes its own, so these read back unchanged.
    statusDistribution: readStatusDistribution(detail),
    scoreDistribution: readScoreDistribution(detail),
  );
}
