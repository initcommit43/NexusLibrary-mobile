import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/nexus_colors.dart';
import '../../../../core/theme/nexus_palette.dart';
import '../../../activity/domain/activity_day.dart';

/// A square per day for the last half-year, darker the more happened on it.
///
/// The server sends only the days that saw something, so the blanks are drawn here rather
/// than carried over the wire.
class ActivityMap extends StatelessWidget {
  const ActivityMap({required this.days, required this.weeks, super.key});

  static const double _maxSquare = 10;
  static const double _gap = 3;
  static const int _rows = DateTime.daysPerWeek;

  final List<ActivityDay> days;
  final int weeks;

  /// How tall the map comes out at a given square size.
  static double heightFor(double square) => square * _rows + _gap * (_rows - 1);

  @override
  Widget build(BuildContext context) {
    final byDay = <DateTime, int>{
      for (final day in days) _dayOnly(day.date): day.amount,
    };
    final busiest = byDay.values.fold<int>(0, math.max);

    // The last column is the week containing today, so the map ends on the day it is read.
    final today = _dayOnly(DateTime.now());
    final lastColumnStart = today.subtract(Duration(days: today.weekday - 1));

    return LayoutBuilder(
      builder: (context, constraints) {
        final square = math.min(
          _maxSquare,
          (constraints.maxWidth - _gap * (weeks - 1)) / weeks,
        );

        return SizedBox(
          height: heightFor(square),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (var week = weeks - 1; week >= 0; week--) ...<Widget>[
                if (week != weeks - 1) const SizedBox(width: _gap),
                Column(
                  children: <Widget>[
                    for (var weekday = 0; weekday < _rows; weekday++) ...<Widget>[
                      if (weekday != 0) const SizedBox(height: _gap),
                      _Square(
                        size: square,
                        amount: byDay[lastColumnStart.subtract(
                              Duration(days: week * DateTime.daysPerWeek - weekday),
                            )] ??
                            0,
                        busiest: busiest,
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  static DateTime _dayOnly(DateTime moment) =>
      DateTime(moment.year, moment.month, moment.day);
}

class _Square extends StatelessWidget {
  const _Square({required this.size, required this.amount, required this.busiest});

  final double size;
  final int amount;
  final int busiest;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    // Four steps against the busiest day rather than against a fixed count: what counts as a
    // full day differs wildly between someone reading a chapter and someone finishing a
    // series, and the map is about shape rather than volume.
    final Color colour;
    if (amount <= 0 || busiest <= 0) {
      colour = colours.hairline;
    } else {
      final step = (amount / busiest * 4).ceil().clamp(1, 4);
      colour = NexusPalette.primary.withValues(alpha: 0.25 * step);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
