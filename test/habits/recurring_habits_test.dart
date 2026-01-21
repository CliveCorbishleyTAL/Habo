import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habo/model/habit_data.dart';
import 'package:habo/constants.dart';

void main() {
  group('HabitData - Recurring Habits', () {
    group('isScheduledForDate - Fixed Schedule', () {
      test('daily habit should be scheduled every day', () {
        final habit = HabitData(
          position: 0,
          title: 'Daily Habit',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 1,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isDaily, true);
        expect(habit.isRecurring, false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 1)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 2)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 15)), true);
      });

      test('every 2 days habit should be scheduled correctly', () {
        final habit = HabitData(
          position: 0,
          title: 'Every 2 Days',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 2,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isRecurring, true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 1)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 2)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 3)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 4)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 5)), true);
      });

      test('every 3 days habit should be scheduled correctly', () {
        final habit = HabitData(
          position: 0,
          title: 'Every 3 Days',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 3,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isScheduledForDate(DateTime(2026, 1, 1)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 2)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 3)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 4)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 5)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 6)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 7)), true);
      });

      test('weekly habit (every 7 days) should be scheduled correctly', () {
        final habit = HabitData(
          position: 0,
          title: 'Weekly Habit',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 7,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isScheduledForDate(DateTime(2026, 1, 1)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 4)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 8)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 15)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 22)), true);
      });

      test('should not be scheduled before start date', () {
        final habit = HabitData(
          position: 0,
          title: 'Future Start',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 2,
          startDate: DateTime(2026, 1, 15),
          flexibleSchedule: false,
        );

        expect(habit.isScheduledForDate(DateTime(2026, 1, 1)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 14)), false);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 15)), true);
        expect(habit.isScheduledForDate(DateTime(2026, 1, 17)), true);
      });
    });

    group('getNextScheduledDate', () {
      test('should return next scheduled date for recurring habit', () {
        final habit = HabitData(
          position: 0,
          title: 'Every 3 Days',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 3,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        final nextFrom1 = habit.getNextScheduledDate(DateTime(2026, 1, 1));
        expect(nextFrom1, DateTime(2026, 1, 4));

        final nextFrom2 = habit.getNextScheduledDate(DateTime(2026, 1, 2));
        expect(nextFrom2, DateTime(2026, 1, 4));

        final nextFrom4 = habit.getNextScheduledDate(DateTime(2026, 1, 4));
        expect(nextFrom4, DateTime(2026, 1, 7));
      });

      test('should return start date if before start', () {
        final habit = HabitData(
          position: 0,
          title: 'Future Habit',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 2,
          startDate: DateTime(2026, 2, 1),
          flexibleSchedule: false,
        );

        final next = habit.getNextScheduledDate(DateTime(2026, 1, 15));
        expect(next, DateTime(2026, 2, 1));
      });
    });

    group('getUpcomingScheduledDates', () {
      test('should return correct preview dates for daily habit', () {
        final habit = HabitData(
          position: 0,
          title: 'Daily',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 1,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        final dates = habit.getUpcomingScheduledDates(5);
        expect(dates.length, 5);
        expect(dates[0], DateTime(2026, 1, 1));
        expect(dates[1], DateTime(2026, 1, 2));
        expect(dates[2], DateTime(2026, 1, 3));
        expect(dates[3], DateTime(2026, 1, 4));
        expect(dates[4], DateTime(2026, 1, 5));
      });

      test('should return correct preview dates for recurring habit', () {
        final habit = HabitData(
          position: 0,
          title: 'Every 3 Days',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 3,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        final dates = habit.getUpcomingScheduledDates(5);
        expect(dates.length, 5);
        expect(dates[0], DateTime(2026, 1, 1));
        expect(dates[1], DateTime(2026, 1, 4));
        expect(dates[2], DateTime(2026, 1, 7));
        expect(dates[3], DateTime(2026, 1, 10));
        expect(dates[4], DateTime(2026, 1, 13));
      });
    });

    group('Default values', () {
      test('frequencyDays should default to 1 (daily)', () {
        final habit = HabitData(
          position: 0,
          title: 'Default Habit',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: SplayTreeMap<DateTime, List>(),
          sanction: '',
          showSanction: false,
          accountant: '',
        );

        expect(habit.frequencyDays, 1);
        expect(habit.isDaily, true);
        expect(habit.isRecurring, false);
        expect(habit.flexibleSchedule, false);
        expect(habit.notifyDaysBefore, 0);
      });
    });

    group('isCompletedForDate with recurring habits', () {
      test('should correctly identify completed dates', () {
        final events = SplayTreeMap<DateTime, List>();
        events[DateTime(2026, 1, 1)] = [DayType.check, ''];
        events[DateTime(2026, 1, 4)] = [DayType.check, ''];
        events[DateTime(2026, 1, 7)] = [DayType.fail, ''];

        final habit = HabitData(
          position: 0,
          title: 'Tracked Habit',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: events,
          sanction: '',
          showSanction: false,
          accountant: '',
          frequencyDays: 3,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isCompletedForDate(DateTime(2026, 1, 1)), true);
        expect(habit.isCompletedForDate(DateTime(2026, 1, 4)), true);
        expect(habit.isCompletedForDate(DateTime(2026, 1, 7)), false); // fail
        expect(habit.isCompletedForDate(DateTime(2026, 1, 10)), false); // no event
      });
    });

    group('Numeric habits with recurring schedule', () {
      test('should track progress on scheduled dates', () {
        final events = SplayTreeMap<DateTime, List>();
        events[DateTime(2026, 1, 1)] = [DayType.progress, '', 50.0];
        events[DateTime(2026, 1, 4)] = [DayType.progress, '', 100.0];

        final habit = HabitData(
          position: 0,
          title: 'Numeric Recurring',
          twoDayRule: false,
          cue: '',
          routine: '',
          reward: '',
          showReward: false,
          advanced: false,
          notification: false,
          notTime: const TimeOfDay(hour: 9, minute: 0),
          events: events,
          sanction: '',
          showSanction: false,
          accountant: '',
          habitType: HabitType.numeric,
          targetValue: 100.0,
          frequencyDays: 3,
          startDate: DateTime(2026, 1, 1),
          flexibleSchedule: false,
        );

        expect(habit.isNumeric, true);
        expect(habit.isRecurring, true);
        expect(habit.getProgressForDate(DateTime(2026, 1, 1)), 50.0);
        expect(habit.getProgressPercentage(DateTime(2026, 1, 1)), 0.5);
        expect(habit.isCompletedForDate(DateTime(2026, 1, 1)), false);
        expect(habit.isCompletedForDate(DateTime(2026, 1, 4)), true);
      });
    });
  });
}
