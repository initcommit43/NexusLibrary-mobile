import '../../../core/domain/media_type.dart';

/// One kind of thing a module tracks.
///
/// A module can own several, and they do not share a vocabulary: you watch anime and read
/// manga, and calling both "watching" is simply wrong. Mirrors the web's `MediaTypeDefinition`
/// so the two clients name the same shelf the same way.
class ModuleMediaType {
  const ModuleMediaType({
    required this.mediaType,
    required this.label,
    required this.inProgressVerb,
  });

  final MediaType mediaType;

  /// What this type is called when a label has to say which of a module's types it means.
  final String label;

  /// What the in-progress shelf is called here — watching, reading, playing.
  final String inProgressVerb;
}

/// A module as the reader moves between them: one home page, one set of shelves.
///
/// The mobile home is scoped to a single module at a time, the way the web's is. This mirrors
/// the web's module registry rather than the backend's adapters, because it is a grouping the
/// UI makes: the API knows only media types.
class NexusModule {
  const NexusModule({required this.slug, required this.label, required this.types});

  /// Stable, and what is written to disk as the last module used.
  final String slug;

  final String label;
  final List<ModuleMediaType> types;

  /// Whether a shelf label has to name its media type. A module with one type would only be
  /// repeating itself.
  bool get namesTypes => types.length > 1;
}

/// Every module, in the order the reader meets them.
const List<NexusModule> nexusModules = <NexusModule>[
  NexusModule(
    slug: 'games',
    label: 'Games',
    types: <ModuleMediaType>[
      ModuleMediaType(mediaType: MediaType.game, label: 'Games', inProgressVerb: 'Playing'),
    ],
  ),
  NexusModule(
    slug: 'anime',
    label: 'Anime & Manga',
    types: <ModuleMediaType>[
      ModuleMediaType(mediaType: MediaType.anime, label: 'Anime', inProgressVerb: 'Watching'),
      ModuleMediaType(mediaType: MediaType.manga, label: 'Manga', inProgressVerb: 'Reading'),
    ],
  ),
  NexusModule(
    slug: 'film',
    label: 'Film & TV',
    types: <ModuleMediaType>[
      ModuleMediaType(mediaType: MediaType.movie, label: 'Films', inProgressVerb: 'Watching'),
      ModuleMediaType(mediaType: MediaType.show, label: 'Shows', inProgressVerb: 'Watching'),
    ],
  ),
  NexusModule(
    slug: 'books',
    label: 'Books',
    types: <ModuleMediaType>[
      ModuleMediaType(mediaType: MediaType.book, label: 'Books', inProgressVerb: 'Reading'),
    ],
  ),
];

/// The module a slug names, or null for one this build has never heard of — which is what a
/// downgrade leaves behind on disk.
NexusModule? moduleForSlug(String? slug) {
  for (final module in nexusModules) {
    if (module.slug == slug) return module;
  }
  return null;
}
