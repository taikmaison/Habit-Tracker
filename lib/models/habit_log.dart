import 'package:equatable/equatable.dart';

class HabitLog extends Equatable {
  final String id;
  final String habitId;
  final DateTime date;
  final bool completed;

  const HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.completed,
  });

  factory HabitLog.fromJson(Map<String, dynamic> json) => HabitLog(
        id: json['id'] as String,
        habitId: json['habit_id'] as String,
        date: DateTime.parse(json['date'] as String),
        completed: json['completed'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'habit_id': habitId,
        'date': date.toIso8601String().substring(0, 10),
        'completed': completed,
      };

  @override
  List<Object?> get props => [id, habitId, date, completed];
}
