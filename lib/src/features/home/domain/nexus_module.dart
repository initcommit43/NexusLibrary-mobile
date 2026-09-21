import '../../../core/domain/media_type.dart';
import '../../../core/domain/tracking_status.dart';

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
    required this.planningVerb,
  });

  final MediaType mediaType;

  /// What this type is called when a label has to say which of a module's types it means.
  final String label;

  /// What the in-progress shelf is called here — watching, reading, playing.
  final String inProgressVerb;

  /// What the shelf of things not started yet is called — plan to watch, to read, to play.
  final String planningVerb;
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
      ModuleMediaType(
        mediaType: MediaType.game,
        label: 'Games',
        inProgressVerb: 'Playing',
        planningVerb: 'Plan to play',
      ),
    ],
  ),
  NexusModule(
    slug: 'anime',
    label: 'Anime & Manga',
    types: <ModuleMediaType>[
      ModuleMediaType(
        mediaType: MediaType.anime,
        label: 'Anime',
        inProgressVerb: 'Watching',
        planningVerb: 'Plan to watch',
      ),
      ModuleMediaType(
        mediaType: MediaType.manga,
        label: 'Manga',
        inProgressVerb: 'Reading',
        planningVerb: 'Plan to read',
      ),
    ],
  ),
  NexusModule(
    slug: 'film',
    label: 'Film & TV',
    types: <ModuleMediaType>[
      ModuleMediaType(
        mediaType: MediaType.movie,
        label: 'Films',
        inProgressVerb: 'Watching',
        planningVerb: 'Plan to watch',
      ),
      ModuleMediaType(
        mediaType: MediaType.show,
        label: 'Shows',
        inProgressVerb: 'Watching',
        planningVerb: 'Plan to watch',
      ),
    ],
  ),
  NexusModule(
    slug: 'books',
    label: 'Books',
    types: <ModuleMediaType>[
      ModuleMediaType(
        mediaType: MediaType.book,
        label: 'Books',
        inProgressVerb: 'Reading',
        planningVerb: 'Plan to read',
      ),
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

/// The type definition a media type belongs to, or null for one no module claims.
ModuleMediaType? moduleMediaTypeFor(MediaType? mediaType) {
  if (mediaType == null) return null;
  for (final module in nexusModules) {
    for (final type in module.types) {
      if (type.mediaType == mediaType) return type;
    }
  }
  return null;
}

/// What a module's in-progress shelf is called.
///
/// The verb alone where it is unambiguous, and the verb with the medium after it where it is
/// not: a module holding both films and shows would otherwise head two shelves "Watching",
/// leaving the reader no way to tell which list they are looking at.
String inProgressShelfLabel(NexusModule module, ModuleMediaType type) {
  final sharing = module.types.where((other) => other.inProgressVerb == type.inProgressVerb);
  return sharing.length > 1 ? '${type.inProgressVerb} ${type.label}' : type.inProgressVerb;
}

/// What a shelf is called, in the words of the medium it holds.
///
/// Only the two statuses that describe an activity change their wording: you plan to watch a
/// film and to read a book, and you are watching or reading it now. The other three describe
/// where a title stands rather than what you do with it — finished is finished, whether it was
/// played or read — and wording those per module only makes the same shelf harder to recognise
/// as the reader moves between them.
String statusLabel(MediaType? mediaType, TrackingStatus status) {
  final type = moduleMediaTypeFor(mediaType);
  return switch (status) {
    TrackingStatus.planning => type?.planningVerb ?? 'Planning',
    TrackingStatus.inProgress => type?.inProgressVerb ?? 'In progress',
    TrackingStatus.completed => 'Completed',
    TrackingStatus.paused => 'On hold',
    TrackingStatus.dropped => 'Dropped',
    TrackingStatus.unknown => 'Unknown',
  };
}
