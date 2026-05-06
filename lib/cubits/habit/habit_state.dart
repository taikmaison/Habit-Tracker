import 'package:equatable/equatable.dart';
import '../../models/habit.dart';
import '../../models/habit_log.dart';

abstract class HabitState extends Equatable {
  const HabitState();
  @override
  List<Object?> get props => [];
}

class HabitInitial extends HabitState {}

class HabitLoading extends HabitState {}

class HabitLoaded extends HabitState {
  final List<Habit> habits;
  final Map<String, List<HabitLog>> logs; // habitId -> logs for today

  const HabitLoaded({required this.habits, required this.logs});

  bool isCompletedToday(String habitId) {
    final today = DateTime.now();
    final todayStr = today.toIso8601String().substring(0, 10);
    return logs[habitId]?.any((l) => l.date.toIso8601String().substring(0, 10) == todayStr && l.completed) ?? false;
  }

  @override
  List<Object?> get props => [habits, logs];
}

class HabitError extends HabitState {
  final String message;
  const HabitError(this.message);
  @override
  List<Object?> get props => [message];
}
