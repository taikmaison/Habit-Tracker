import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/supabase_service.dart';

class HabitRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Habit>> fetchHabits() async {
    final response = await _client
        .from(AppConstants.habitsTable)
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((e) => Habit.fromJson(e)).toList();
  }

  Future<Habit> createHabit(Habit habit) async {
    final response = await _client
        .from(AppConstants.habitsTable)
        .insert(habit.toJson())
        .select()
        .single();
    return Habit.fromJson(response);
  }

  Future<Habit> updateHabit(Habit habit) async {
    final response = await _client
        .from(AppConstants.habitsTable)
        .update(habit.toJson())
        .eq('id', habit.id)
        .select()
        .single();
    return Habit.fromJson(response);
  }

  Future<void> deleteHabit(String id) async {
    await _client.from(AppConstants.habitsTable).delete().eq('id', id);
  }

  Future<List<HabitLog>> fetchLogs(String habitId) async {
    final response = await _client
        .from(AppConstants.habitLogsTable)
        .select()
        .eq('habit_id', habitId)
        .order('date', ascending: false);
    return (response as List).map((e) => HabitLog.fromJson(e)).toList();
  }

  Future<List<HabitLog>> fetchLogsForMonth(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final response = await _client
        .from(AppConstants.habitLogsTable)
        .select()
        .gte('date', start.toIso8601String().substring(0, 10))
        .lte('date', end.toIso8601String().substring(0, 10));
    return (response as List).map((e) => HabitLog.fromJson(e)).toList();
  }

  Future<HabitLog> toggleLog(String habitId, DateTime date) async {
    final dateStr = date.toIso8601String().substring(0, 10);
    final existing = await _client
        .from(AppConstants.habitLogsTable)
        .select()
        .eq('habit_id', habitId)
        .eq('date', dateStr)
        .maybeSingle();

    if (existing != null) {
      await _client
          .from(AppConstants.habitLogsTable)
          .delete()
          .eq('id', existing['id']);
      return HabitLog.fromJson({...existing, 'completed': false});
    } else {
      final response = await _client
          .from(AppConstants.habitLogsTable)
          .insert({'habit_id': habitId, 'date': dateStr, 'completed': true})
          .select()
          .single();
      return HabitLog.fromJson(response);
    }
  }
}
