import 'package:nexus_library/src/core/domain/item_state.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/domain/source.dart';
import 'package:nexus_library/src/core/domain/tracking_status.dart';
import 'package:nexus_library/src/features/catalog/domain/media_detail.dart';
import 'package:nexus_library/src/features/library/domain/tracked_item.dart';

/// An AniList `metadata.detail` shaped the way `AniListClient.DETAIL_QUERY` asks for it. No
/// image URLs anywhere, so a widget test never reaches for the network.
Map<String, dynamic> aniListDetail({int airingAt = 0}) => <String, dynamic>{
  'title': <String, dynamic>{
    'romaji': 'Re:Zero kara Hajimeru Isekai Seikatsu 4th Season',
    'english': 'Re:ZERO -Starting Life in Another World- Season 4',
    'native': 'Re:ゼロから始める異世界生活 4th season',
  },
  'bannerImage': null,
  'nextAiringEpisode': <String, dynamic>{'episode': 17, 'airingAt': airingAt},
  'season': 'SPRING',
  'seasonYear': 2026,
  'duration': 24,
  'source': 'LIGHT_NOVEL',
  'popularity': 140045,
  'favourites': 7399,
  'meanScore': 90,
  'studios': <String, dynamic>{
    'edges': <dynamic>[
      <String, dynamic>{
        'isMain': true,
        'node': <String, dynamic>{'id': 314, 'name': 'WHITE FOX'},
      },
      <String, dynamic>{
        'isMain': false,
        'node': <String, dynamic>{'id': 111, 'name': 'KADOKAWA'},
      },
      <String, dynamic>{
        'isMain': false,
        'node': <String, dynamic>{'id': 112, 'name': 'AT-X'},
      },
    ],
  },
  'relations': <String, dynamic>{
    'edges': <dynamic>[
      <String, dynamic>{
        'relationType': 'SIDE_STORY',
        'node': <String, dynamic>{
          'id': 3,
          'type': 'ANIME',
          'format': 'ONA',
          'title': <String, dynamic>{'romaji': 'Re:ZERO Break Time Season 4'},
          'startDate': <String, dynamic>{'year': 2026},
        },
      },
      <String, dynamic>{
        'relationType': 'PREQUEL',
        'node': <String, dynamic>{
          'id': 2,
          'type': 'ANIME',
          'format': 'TV',
          'title': <String, dynamic>{'english': 'Re:ZERO Season 3'},
          'startDate': <String, dynamic>{'year': 2024},
        },
      },
      <String, dynamic>{
        'relationType': 'SOURCE',
        'node': <String, dynamic>{
          'id': 1,
          'type': 'MANGA',
          'format': 'NOVEL',
          'title': <String, dynamic>{'english': 'Re:ZERO -Starting Life in Another World-'},
        },
      },
      <String, dynamic>{
        'relationType': 'SPIN_OFF',
        'node': <String, dynamic>{
          'id': 9,
          'type': 'MANGA',
          'format': 'MANGA',
          'title': <String, dynamic>{'english': 'A printed spin-off'},
        },
      },
    ],
  },
  'characters': <String, dynamic>{
    'edges': <dynamic>[
      <String, dynamic>{
        'role': 'MAIN',
        'node': <String, dynamic>{
          'id': 88,
          'name': <String, dynamic>{'full': 'Subaru Natsuki'},
        },
        'voiceActors': <dynamic>[
          <String, dynamic>{
            'id': 99,
            'name': <String, dynamic>{'full': 'Yuusuke Kobayashi'},
          },
        ],
      },
    ],
  },
  'staff': <String, dynamic>{
    'edges': <dynamic>[
      <String, dynamic>{
        'role': 'Original Story',
        'node': <String, dynamic>{
          'id': 7,
          'name': <String, dynamic>{'full': 'Tappei Nagatsuki'},
        },
      },
      <String, dynamic>{
        'role': 'Director',
        'node': <String, dynamic>{
          'id': 8,
          'name': <String, dynamic>{'full': 'Masahiro Shinohara'},
        },
      },
    ],
  },
  'tags': <dynamic>[
    <String, dynamic>{'name': 'Isekai', 'rank': 97, 'isMediaSpoiler': false},
    <String, dynamic>{'name': 'Time Loop', 'rank': 93, 'isMediaSpoiler': true},
  ],
  'stats': <String, dynamic>{
    'statusDistribution': <dynamic>[
      <String, dynamic>{'status': 'CURRENT', 'amount': 89856},
      <String, dynamic>{'status': 'PLANNING', 'amount': 40997},
      <String, dynamic>{'status': 'COMPLETED', 'amount': 6347},
      <String, dynamic>{'status': 'DROPPED', 'amount': 746},
      <String, dynamic>{'status': 'PAUSED', 'amount': 1210},
    ],
    'scoreDistribution': <dynamic>[
      <String, dynamic>{'score': 10, 'amount': 225},
      <String, dynamic>{'score': 100, 'amount': 11415},
    ],
  },
  'trailer': <String, dynamic>{'id': 'abc123', 'site': 'youtube'},
  'externalLinks': <dynamic>[
    <String, dynamic>{
      'site': 'Official Site',
      'url': 'https://example.com/rezero',
      'language': 'Japanese',
    },
    <String, dynamic>{'site': 'Crunchyroll', 'url': 'https://example.com/cr'},
  ],
  'rankings': <dynamic>[
    <String, dynamic>{
      'rank': 3,
      'type': 'RATED',
      'allTime': true,
      'context': 'highest rated all time',
    },
    <String, dynamic>{
      'rank': 1,
      'type': 'POPULAR',
      'allTime': false,
      'season': 'SPRING',
      'year': 2026,
      'context': 'most popular',
    },
  ],
};

TrackedItem readerEntry({bool favourite = false}) => TrackedItem(
  id: 31,
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '1',
  title: 'Re:ZERO -Starting Life in Another World- Season 4',
  status: TrackingStatus.inProgress,
  isFavourite: favourite,
);

MediaDetail reZero({
  TrackedItem? entry,
  Map<String, dynamic>? detail,
  Map<String, dynamic> extraMetadata = const <String, dynamic>{},
}) => MediaDetail(
  mediaType: MediaType.anime,
  source: Source.anilist,
  externalId: '1',
  title: 'Re:ZERO -Starting Life in Another World- Season 4',
  releaseDate: DateTime.utc(2026, 4, 8),
  itemState: ItemState.ongoing,
  metadata: <String, dynamic>{
    'format': 'TV',
    'summary': 'In the deadly battle at Priestella,<br><br>Subaru &amp; his allies won.',
    'genres': <dynamic>['Action', 'Drama'],
    'episodes': 19,
    'externalRating': 90,
    'detail': detail ?? aniListDetail(),
    ...extraMetadata,
  },
  entry: entry,
);

/// An Open Library book. Its date is the fabricated January the adapter builds from the work's
/// first-publication year, which is the only thing Open Library knows.
MediaDetail dune({Map<String, dynamic>? detail, DateTime? releaseDate}) => MediaDetail(
  mediaType: MediaType.book,
  source: Source.openLibrary,
  externalId: 'OL27448W',
  title: 'Dune',
  releaseDate: releaseDate ?? DateTime.utc(1965),
  itemState: ItemState.released,
  metadata: <String, dynamic>{
    'summary': 'Set on the desert planet Arrakis.',
    'pageCount': 604,
    'detail': detail ?? <String, dynamic>{},
  },
);
