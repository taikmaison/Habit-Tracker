import 'package:equatable/equatable.dart';
import '../../models/habit_log.dart';

abstract class ProgressState extends Equatable {
  const ProgressState();
  @override
  List<Object?> get props => [];
}

class ProgressInitial extends ProgressState {}

class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final List<HabitLog> logs;
  final DateTime month;

  const ProgressLoaded({required this.logs, required this.month});

  int get totalCompleted => logs.where((l) => l.completed).length;

  Map<String, int> completedPerHabit() {
    final map = <String, int>{};
    for (final log in logs) {
      if (log.completed) {
        map[log.habitId] = (map[log.habitId] ?? 0) + 1;
      }
    }
    return map;
  }

  @override
  List<Object?> get props => [logs, month];
}

class ProgressError extends ProgressState {
  final String message;
  const ProgressError(this.message);
  @override
  List<Object?> get props => [message];
}
