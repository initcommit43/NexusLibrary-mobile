import 'package:json_annotation/json_annotation.dart';

part 'activity_day.g.dart';

/// One square of the activity map: a day, and how much happened on it. Mirrors
/// `ActivityController.DayResponse`.
///
/// Only days with something on them are sent — the map draws its own blanks, and a year of
/// mostly-empty squares is not worth the wire.
@JsonSerializable(createToJson: false)
class ActivityDay {
  const ActivityDay({required this.date, required this.amount});

  factory ActivityDay.fromJson(Map<String, dynamic> json) => _$ActivityDayFromJson(json);

  final DateTime date;
  final int amount;
}
