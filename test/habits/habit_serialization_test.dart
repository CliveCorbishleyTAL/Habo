import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habo/habits/habit.dart';
import 'package:habo/model/habit_data.dart';
import 'package:habo/constants.dart';

void main() {
  group('Habit Serialization - Recurring Habits', () {
    group('toMap', () {
      test('should include recurring habit fields', () {
        final habit = Habit(
          habitData: HabitData(
            id: 1,
            position: 0,
            title: 'Test Recurring',
            twoDayRule: false,
            cue: 'Test cue',
            routine: 'Test routine',
            reward: 'Test reward',
            showReward: false,
            advanced: false,
            notification: true,
            notTime: const TimeOfDay(hour: 9, minute: 0),
            events: SplayTreeMap<DateTime, List>(),
            sanction: '',
            showSanction: false,
            accountant: '',
            frequencyDays: 3,
            startDate: DateTime(2026, 1, 15),
            flexibleSchedule: true,
            notifyDaysBefore: 1,
          ),
        );

        final map = habit.toMap();

        expect(map['frequencyDays'], 3);
        expect(map['startDate'], DateTime(2026, 1, 15).toIso8601String());
        expect(map['flexibleSchedule'], 1); // true = 1
        expect(map['notifyDaysBefore'], 1);
      });

      test('should use default values for daily habits', () {
        final habit = Habit(
          habitData: HabitData(
            id: 1,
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
          ),
        );

        final map = habit.toMap();

        expect(map['frequencyDays'], 1);
        expect(map['flexibleSchedule'], 0); // false = 0
        expect(map['notifyDaysBefore'], 0);
      });
    });

    group('toJson', () {
      test('should include recurring habit fields in JSON', () {
        final habit = Habit(
          habitData: HabitData(
            id: 1,
            position: 0,
            title: 'Test JSON',
            twoDayRule: true,
            cue: 'Cue',
            routine: 'Routine',
            reward: 'Reward',
            showReward: true,
            advanced: true,
            notification: true,
            notTime: const TimeOfDay(hour: 10, minute: 30),
            events: SplayTreeMap<DateTime, List>(),
            sanction: 'Sanction',
            showSanction: true,
            accountant: 'Partner',
            frequencyDays: 7,
            startDate: DateTime(2026, 2, 1),
            flexibleSchedule: false,
            notifyDaysBefore: 2,
          ),
        );

        final json = habit.toJson();

        expect(json['frequencyDays'], 7);
        expect(json['startDate'], DateTime(2026, 2, 1).toIso8601String());
        expect(json['flexibleSchedule'], 0);
        expect(json['notifyDaysBefore'], 2);
      });
    });

    group('fromJson', () {
      test('should parse recurring habit fields from JSON', () {
        final json = {
          'id': 1,
          'position': 0,
          'title': 'Parsed Habit',
          'twoDayRule': 0,
          'cue': 'Test cue',
          'routine': 'Test routine',
          'reward': 'Test reward',
          'showReward': 0,
          'advanced': 0,
          'notification': 1,
          'notTime': '9:0',
          'events': {},
          'sanction': '',
          'showSanction': 0,
          'accountant': '',
          'habitType': 0,
          'targetValue': 1.0,
          'partialValue': 1.0,
          'unit': '',
          'archived': 0,
          'frequencyDays': 5,
          'startDate': '2026-03-01T00:00:00.000',
          'flexibleSchedule': 1,
          'notifyDaysBefore': 3,
        };

        final habit = Habit.fromJson(json);

        expect(habit.habitData.frequencyDays, 5);
        expect(habit.habitData.startDate, DateTime(2026, 3, 1));
        expect(habit.habitData.flexibleSchedule, true);
        expect(habit.habitData.notifyDaysBefore, 3);
      });

      test('should use defaults when recurring fields are missing', () {
        final json = {
          'id': 1,
          'position': 0,
          'title': 'Old Format Habit',
          'twoDayRule': 0,
          'cue': '',
          'routine': '',
          'reward': '',
          'showReward': 0,
          'advanced': 0,
          'notification': 0,
          'notTime': '12:0',
          'events': {},
          'sanction': '',
          'showSanction': 0,
          'accountant': '',
          // No recurring fields - simulates old backup format
        };

        final habit = Habit.fromJson(json);

        expect(habit.habitData.frequencyDays, 1);
        expect(habit.habitData.flexibleSchedule, false);
        expect(habit.habitData.notifyDaysBefore, 0);
        expect(habit.habitData.isDaily, true);
      });
    });

    group('Round-trip serialization', () {
      test('should preserve all recurring fields through toJson/fromJson', () {
        final original = Habit(
          habitData: HabitData(
            id: 42,
            position: 5,
            title: 'Round Trip Test',
            twoDayRule: true,
            cue: 'Morning',
            routine: 'Exercise',
            reward: 'Coffee',
            showReward: true,
            advanced: true,
            notification: true,
            notTime: const TimeOfDay(hour: 7, minute: 30),
            events: SplayTreeMap<DateTime, List>(),
            sanction: 'No dessert',
            showSanction: true,
            accountant: 'Spouse',
            habitType: HabitType.boolean,
            frequencyDays: 14,
            startDate: DateTime(2026, 1, 1),
            flexibleSchedule: true,
            notifyDaysBefore: 2,
          ),
        );

        final json = original.toJson();
        final restored = Habit.fromJson(json);

        expect(restored.habitData.id, original.habitData.id);
        expect(restored.habitData.title, original.habitData.title);
        expect(restored.habitData.frequencyDays, 14);
        expect(restored.habitData.startDate, DateTime(2026, 1, 1));
        expect(restored.habitData.flexibleSchedule, true);
        expect(restored.habitData.notifyDaysBefore, 2);
        expect(restored.habitData.isRecurring, true);
      });
    });
  });
}
