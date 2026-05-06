import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/habit.dart';
import '../../models/habit_log.dart';
import '../../repositories/habit_repository.dart';
import 'habit_state.dart';

class HabitCubit extends Cubit<HabitState> {
  final HabitRepository _repo;

  HabitCubit(this._repo) : super(HabitInitial());

  Future<void> loadHabits() async {
    emit(HabitLoading());
    try {
      final habits = await _repo.fetchHabits();
      final logs = <String, List<HabitLog>>{};
      for (final h in habits) {
        logs[h.id] = await _repo.fetchLogs(h.id);
      }
      emit(HabitLoaded(habits: habits, logs: logs));
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }

  Future<void> addHabit(Habit habit) async {
    try {
      await _repo.createHabit(habit);
      await loadHabits();
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }

  Future<void> updateHabit(Habit habit) async {
    try {
      await _repo.updateHabit(habit);
      await loadHabits();
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }

  Future<void> deleteHabit(String id) async {
    try {
      await _repo.deleteHabit(id);
      await loadHabits();
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }

  Future<void> toggleToday(String habitId) async {
    try {
      await _repo.toggleLog(habitId, DateTime.now());
      await loadHabits();
    } catch (e) {
      emit(HabitError(e.toString()));
    }
  }
}
