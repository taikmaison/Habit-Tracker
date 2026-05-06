import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/habit/habit_cubit.dart';
import '../cubits/habit/habit_state.dart';
import '../cubits/progress/progress_cubit.dart';
import '../cubits/progress/progress_state.dart';
import '../models/habit.dart';
import '../widgets/progress_chart.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    context.read<ProgressCubit>().loadMonth(_selectedMonth);
  }

  void _changeMonth(int delta) {
    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta));
    context.read<ProgressCubit>().loadMonth(_selectedMonth);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Прогресс', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: BlocBuilder<ProgressCubit, ProgressState>(
              builder: (context, progressState) {
                return BlocBuilder<HabitCubit, HabitState>(
                  builder: (context, habitState) {
                    if (progressState is ProgressLoading) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
                    }
                    if (progressState is ProgressError) {
                      return Center(child: Text(progressState.message));
                    }
                    if (progressState is ProgressLoaded && habitState is HabitLoaded) {
                      return _buildContent(progressState, habitState.habits);
                    }
                    return const SizedBox();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Text(
            DateFormat('MMMM yyyy', 'ru').format(_selectedMonth),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _selectedMonth.month == DateTime.now().month &&
                    _selectedMonth.year == DateTime.now().year
                ? null
                : () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ProgressLoaded state, List<Habit> habits) {
    final completedPerDay = <int, int>{};
    for (final log in state.logs) {
      if (log.completed) {
        final weekday = log.date.weekday;
        completedPerDay[weekday] = (completedPerDay[weekday] ?? 0) + 1;
      }
    }

    final completedPerHabit = state.completedPerHabit();
    final daysInMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCards(state.totalCompleted, habits.length, daysInMonth),
        const SizedBox(height: 20),
        const Text('По дням недели', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          height: 160,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
          ),
          child: WeeklyProgressChart(
            completedPerDay: completedPerDay,
            totalHabits: habits.length,
          ),
        ),
        const SizedBox(height: 20),
        if (habits.isNotEmpty) ...[
          const Text('По привычкам', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...habits.map((h) => _buildHabitProgressRow(h, completedPerHabit[h.id] ?? 0, daysInMonth)),
        ],
      ],
    );
  }

  Widget _buildSummaryCards(int total, int habitsCount, int daysInMonth) {
    final possible = habitsCount * daysInMonth;
    final percent = possible > 0 ? (total / possible * 100).toStringAsFixed(0) : '0';
    return Row(
      children: [
        _summaryCard('✅', '$total', 'Выполнено'),
        const SizedBox(width: 12),
        _summaryCard('📊', '$percent%', 'Успешность'),
        const SizedBox(width: 12),
        _summaryCard('📅', '$daysInMonth', 'Дней в месяце'),
      ],
    );
  }

  Widget _summaryCard(String icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitProgressRow(Habit habit, int completed, int daysInMonth) {
    final percent = daysInMonth > 0 ? completed / daysInMonth : 0.0;
    Color color;
    try {
      color = Color(int.parse(habit.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      color = const Color(0xFF6C63FF);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(habit.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(child: Text(habit.title, style: const TextStyle(fontWeight: FontWeight.w600))),
              Text('$completed / $daysInMonth', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}
