import 'package:json_annotation/json_annotation.dart';

/// What happened. Mirrors `dev.nexus.core.activity.ActivityType`.
@JsonEnum(valueField: 'wire')
enum ActivityType {
  added('ADDED'),
  statusChange('STATUS_CHANGE'),
  progress('PROGRESS'),
  rated('RATED'),
  reviewed('REVIEWED'),

  /// A library arriving from a provider: one event for the run, not one per title.
  imported('IMPORTED'),

  /// A later run of the same provider, recorded only when it changed something.
  synced('SYNCED'),

  /// Something a provider recorded rather than this app — an episode watched on AniList.
  /// The feed reads both halves side by side, and this is what the imported half calls itself.
  external('EXTERNAL'),

  /// Never sent; the wire name exists only so the map is total.
  unknown('UNKNOWN');

  const ActivityType(this.wire);

  final String wire;

  /// Whether this happened to a run rather than to a title, and so carries no cover or name.
  bool get isRun => this == imported || this == synced;
}
