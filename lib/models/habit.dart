import 'package:equatable/equatable.dart';

class Habit extends Equatable {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final List<int> weekDays; // 1=Mon ... 7=Sun
  final String color;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.weekDays,
    required this.color,
    required this.createdAt,
  });

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        emoji: json['emoji'] as String? ?? '✅',
        weekDays: List<int>.from(json['week_days'] as List),
        color: json['color'] as String? ?? '#6C63FF',
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'emoji': emoji,
        'week_days': weekDays,
        'color': color,
      };

  Habit copyWith({
    String? title,
    String? description,
    String? emoji,
    List<int>? weekDays,
    String? color,
  }) =>
      Habit(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        emoji: emoji ?? this.emoji,
        weekDays: weekDays ?? this.weekDays,
        color: color ?? this.color,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, title, description, emoji, weekDays, color, createdAt];
}
