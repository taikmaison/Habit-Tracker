import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../cubits/habit/habit_cubit.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../repositories/habit_repository.dart';

class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  const HabitDetailScreen({super.key, required this.habit});

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late Future<List<HabitLog>> _logsFuture;
  final _repo = HabitRepository();

  @override
  void initState() {
    super.initState();
    _logsFuture = _repo.fetchLogs(widget.habit.id);
  }

  Color get _habitColor {
    try {
      return Color(int.parse(widget.habit.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF6C63FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: _habitColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/add-habit', extra: widget.habit),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_habitColor, _habitColor.withValues(alpha: 0.7)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Text(widget.habit.emoji, style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    Text(widget.habit.title,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    if (widget.habit.description.isNotEmpty)
                      Text(widget.habit.description,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(dayNames),
                  const SizedBox(height: 16),
                  const Text('История выполнения',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildCalendar(),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<HabitCubit>().toggleToday(widget.habit.id);
          setState(() => _logsFuture = _repo.fetchLogs(widget.habit.id));
        },
        backgroundColor: _habitColor,
        icon: const Icon(Icons.check, color: Colors.white),
        label: const Text('Отметить сегодня', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildInfoCard(List<String> dayNames) {
    final activeDays = widget.habit.weekDays.map((d) => dayNames[d - 1]).join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Row(
        children: [
          _infoItem(Icons.calendar_today_outlined, 'Дни', activeDays),
          const SizedBox(width: 20),
          _infoItem(Icons.event_outlined, 'Создана',
              DateFormat('d MMM yyyy', 'ru').format(widget.habit.createdAt)),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 20, color: _habitColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return FutureBuilder<List<HabitLog>>(
      future: _logsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final logs = snapshot.data ?? [];
        final completedDates = logs.where((l) => l.completed).map((l) => l.date.toIso8601String().substring(0, 10)).toSet();
        final streak = _calculateStreak(completedDates, widget.habit.weekDays);

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _habitColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('🔥', '$streak', 'Серия'),
                  _statItem('✅', '${completedDates.length}', 'Всего'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildMiniCalendar(completedDates),
          ],
        );
      },
    );
  }

  Widget _statItem(String icon, String value, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 24)),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildMiniCalendar(Set<String> completedDates) {
    final now = DateTime.now();
    final days = List.generate(28, (i) => now.subtract(Duration(days: 27 - i)));
    final weekDays = widget.habit.weekDays;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        childAspectRatio: 1,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final key = day.toIso8601String().substring(0, 10);
        final isScheduled = weekDays.contains(day.weekday);
        final done = completedDates.contains(key);
        final isToday = key == now.toIso8601String().substring(0, 10);

        // Незапланированный день — полупрозрачный
        if (!isScheduled) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Center(
              child: Text(
                '${day.day}',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade300),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: done
                ? _habitColor
                : (isToday
                    ? _habitColor.withValues(alpha: 0.2)
                    : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(6),
            border: isToday ? Border.all(color: _habitColor, width: 1.5) : null,
          ),
          child: Center(
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 11,
                color: done ? Colors.white : Colors.grey.shade600,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }

  // Серия учитывает только запланированные дни привычки
  int _calculateStreak(Set<String> completedDates, List<int> weekDays) {
    int streak = 0;
    var day = DateTime.now();
    // Если сегодня не запланирован — начинаем с вчера
    if (!weekDays.contains(day.weekday)) {
      day = day.subtract(const Duration(days: 1));
    }
    for (int i = 0; i < 365; i++) {
      if (!weekDays.contains(day.weekday)) {
        // Пропускаем незапланированные дни — они не ломают серию
        day = day.subtract(const Duration(days: 1));
        continue;
      }
      final key = day.toIso8601String().substring(0, 10);
      if (completedDates.contains(key)) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить привычку?'),
        content: Text('«${widget.habit.title}» будет удалена навсегда.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              context.read<HabitCubit>().deleteHabit(widget.habit.id);
              Navigator.pop(context);
              context.go('/');
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
