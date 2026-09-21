import '../../library/domain/tracked_item.dart';
import 'detail_json.dart';
import 'media_detail.dart';

/// Achievements live in the two JSONB escape hatches rather than tables of their own: the
/// catalogue on the shared item, because it is the same list for every player, and the unlocks
/// on the reader's entry. Both arrive untyped, so both are read defensively here.
const String _achievementsKey = 'achievements';

/// One achievement a game hands out, as the catalogue lists it.
class Achievement {
  const Achievement({
    required this.id,
    this.name,
    this.description,
    this.icon,
    this.lockedIcon,
    this.hidden = false,
  });

  /// Steam's own key for it, which is what an unlock is recorded against.
  final String id;

  final String? name;
  final String? description;

  /// Steam ships two images: the earned icon and a greyed copy for one still locked.
  final String? icon;
  final String? lockedIcon;

  /// A hidden achievement's description is a spoiler until it is earned.
  final bool hidden;

  /// What the row is headed. The id is a poor name, but it is better than an empty row.
  String get title => name ?? id;

  /// The icon to draw for this achievement in this state.
  String? iconFor({required bool unlocked}) => unlocked ? icon : lockedIcon ?? icon;
}

Achievement? _achievement(Object? raw) {
  final found = readRecord(raw);
  final id = readText(found['id']);
  if (id == null) return null;

  return Achievement(
    id: id,
    name: readText(found['name']),
    description: readText(found['description']),
    icon: readText(found['icon']),
    lockedIcon: readText(found['lockedIcon']),
    hidden: found['hidden'] == true,
  );
}

List<Achievement> achievementsFrom(Object? raw) => <Achievement>[
  for (final entry in readList(raw)) ?_achievement(entry),
];

/// The list already on the shared item, which a title carries whether or not this reader
/// tracks it. Empty until somebody has synced the game, and then it is free.
List<Achievement> achievementCatalogue(MediaDetail media) =>
    achievementsFrom(media.metadata[_achievementsKey]);

/// What this reader has earned, or null where they are not tracking the game or have never
/// synced it.
class AchievementProgress {
  const AchievementProgress({required this.unlocked, required this.unlockedAt, required this.total});

  /// The ids earned, as a set because every row asks whether it is among them.
  final Set<String> unlocked;

  /// When each was earned, in seconds since the epoch, as Steam reports it.
  final Map<String, int> unlockedAt;

  /// How many there are to earn, counted when the unlocks were written rather than now.
  final int total;

  /// Nought to a hundred, and nought rather than a crash where a game has none.
  int get percent => total == 0 ? 0 : (unlocked.length / total * 100).round();
}

AchievementProgress? achievementProgress(TrackedItem? entry) {
  if (entry == null) return null;

  final raw = entry.progressExtra[_achievementsKey];
  if (raw is! Map) return null;

  final unlocked = <String>{for (final id in readList(raw['unlocked'])) ?readText(id)};
  final at = <String, int>{
    for (final MapEntry<dynamic, dynamic> pair in readRecord(raw['unlockedAt']).entries)
      if (pair.value is int) '${pair.key}': pair.value as int,
  };
  final total = raw['total'];

  return AchievementProgress(
    unlocked: unlocked,
    unlockedAt: at,
    total: total is int ? total : unlocked.length,
  );
}
