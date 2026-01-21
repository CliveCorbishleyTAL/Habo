import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:habo/constants.dart';
import 'package:habo/model/category.dart';

class HabitData {
  HabitData({
    this.id,
    required this.position,
    required this.title,
    required this.twoDayRule,
    required this.cue,
    required this.routine,
    required this.reward,
    required this.showReward,
    required this.advanced,
    required this.notification,
    required this.notTime,
    required this.events,
    required this.sanction,
    required this.showSanction,
    required this.accountant,
    this.habitType = HabitType.boolean,
    this.targetValue = 100.0,
    this.partialValue = 10.0,
    this.unit = '',
    this.categories = const [],
    this.archived = false,
    this.frequencyDays = 1,
    DateTime? startDate,
    this.flexibleSchedule = false,
    this.notifyDaysBefore = 0,
  }) : startDate = startDate ?? DateTime.now();

  SplayTreeMap<DateTime, List> events;
  int streak = 0;
  int? id;
  int position;
  String title;
  bool twoDayRule;
  String cue;
  String routine;
  String reward;
  bool showReward;
  bool advanced;
  bool notification;
  TimeOfDay notTime;
  String sanction;
  bool showSanction;
  String accountant;

  // Numeric habit fields
  HabitType habitType;
  double targetValue;
  double partialValue;
  String unit;

  // Categories assigned to this habit
  List<Category> categories;

  // Archive status
  bool archived;

  // Recurring habit fields
  int frequencyDays; // 1 = daily, 2 = every 2 days, etc.
  DateTime startDate; // When the schedule starts
  bool flexibleSchedule; // Shift schedule on early completion
  int notifyDaysBefore; // Notify X days before scheduled day (0 = only on day)

  // Helper methods for numeric habits
  bool get isNumeric => habitType == HabitType.numeric;
  bool get isBoolean => habitType == HabitType.boolean;

  double getProgressForDate(DateTime date) {
    final event = events[date];
    if (event == null) return 0.0;

    if (event[0] == DayType.check) return targetValue;
    if (event[0] == DayType.progress && event.length > 2) {
      return (event[2] as double?) ?? 0.0;
    }
    return 0.0;
  }

  double getProgressPercentage(DateTime date) {
    if (!isNumeric || targetValue <= 0) return 0.0;
    final progress = getProgressForDate(date);
    return (progress / targetValue).clamp(0.0, 1.0);
  }

  bool isCompletedForDate(DateTime date) {
    if (isBoolean) {
      final event = events[date];
      return event != null && event[0] == DayType.check;
    } else {
      return getProgressForDate(date) >= targetValue;
    }
  }

  // Helper methods for recurring habits
  bool get isRecurring => frequencyDays > 1;
  bool get isDaily => frequencyDays == 1;

  /// Determines if a specific date is scheduled for this habit.
  /// For flexible scheduling, the schedule shifts based on actual completions.
  /// For fixed scheduling, the schedule is based purely on the start date.
  bool isScheduledForDate(DateTime date) {
    if (isDaily) return true;

    // Normalize to date only (no time component)
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(startDate.year, startDate.month, startDate.day);

    // Can't be scheduled before start date
    if (normalizedDate.isBefore(normalizedStart)) return false;

    if (flexibleSchedule) {
      return _isScheduledFlexible(normalizedDate, normalizedStart);
    } else {
      return _isScheduledFixed(normalizedDate, normalizedStart);
    }
  }

  /// Fixed scheduling: based purely on start date and frequency
  bool _isScheduledFixed(DateTime date, DateTime start) {
    final daysDiff = date.difference(start).inDays;
    return daysDiff % frequencyDays == 0;
  }

  /// Flexible scheduling: schedule shifts based on actual completions
  bool _isScheduledFlexible(DateTime date, DateTime start) {
    // Start from the start date and walk forward
    DateTime currentScheduled = start;

    while (currentScheduled.isBefore(date) || currentScheduled.isAtSameMomentAs(date)) {
      if (currentScheduled.isAtSameMomentAs(date)) {
        return true;
      }

      // Check if there was a completion on or before this scheduled date
      // that would shift the next scheduled date
      DateTime? completionDate = _findCompletionBetween(currentScheduled, date);

      if (completionDate != null && completionDate.isBefore(currentScheduled)) {
        // Early completion - next scheduled date is frequencyDays after completion
        currentScheduled = completionDate.add(Duration(days: frequencyDays));
      } else if (completionDate != null && completionDate.isAtSameMomentAs(currentScheduled)) {
        // On-time completion - next scheduled date is as expected
        currentScheduled = currentScheduled.add(Duration(days: frequencyDays));
      } else {
        // No completion found, continue with normal schedule
        currentScheduled = currentScheduled.add(Duration(days: frequencyDays));
      }
    }

    return false;
  }

  /// Find a completion date between two dates (inclusive of start)
  DateTime? _findCompletionBetween(DateTime start, DateTime end) {
    for (var entry in events.entries) {
      final eventDate = DateTime(entry.key.year, entry.key.month, entry.key.day);
      if ((eventDate.isAfter(start) || eventDate.isAtSameMomentAs(start)) &&
          eventDate.isBefore(end)) {
        final dayType = entry.value[0] as DayType;
        if (dayType == DayType.check ||
            (dayType == DayType.progress && entry.value.length > 2 && entry.value[2] >= targetValue)) {
          return eventDate;
        }
      }
    }
    return null;
  }

  /// Gets the next scheduled date from a given date
  DateTime? getNextScheduledDate(DateTime fromDate) {
    final normalizedFrom = DateTime(fromDate.year, fromDate.month, fromDate.day);
    final normalizedStart = DateTime(startDate.year, startDate.month, startDate.day);

    if (normalizedFrom.isBefore(normalizedStart)) {
      return normalizedStart;
    }

    if (isDaily) {
      return normalizedFrom.add(const Duration(days: 1));
    }

    // Look up to a year ahead for the next scheduled date
    for (int i = 1; i <= 365; i++) {
      final checkDate = normalizedFrom.add(Duration(days: i));
      if (isScheduledForDate(checkDate)) {
        return checkDate;
      }
    }
    return null;
  }

  /// Gets upcoming scheduled dates for preview (from start date)
  List<DateTime> getUpcomingScheduledDates(int count) {
    List<DateTime> dates = [];
    final normalizedStart = DateTime(startDate.year, startDate.month, startDate.day);

    if (isDaily) {
      for (int i = 0; i < count; i++) {
        dates.add(normalizedStart.add(Duration(days: i)));
      }
    } else {
      DateTime current = normalizedStart;
      for (int i = 0; i < count; i++) {
        dates.add(current);
        current = current.add(Duration(days: frequencyDays));
      }
    }
    return dates;
  }
}
