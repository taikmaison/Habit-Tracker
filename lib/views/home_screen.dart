import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../cubits/habit/habit_cubit.dart';
import '../cubits/habit/habit_state.dart';
import '../widgets/habit_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HabitCubit>().loadHabits();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, d MMMM', 'ru').format(DateTime.now());
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(today, context),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-habit'),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Привычка', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader(String today, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Мои привычки', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              Text(today, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            ],
          ),
          IconButton(
            onPressed: () => context.push('/progress'),
            icon: const Icon(Icons.bar_chart_rounded, size: 28),
            color: const Color(0xFF6C63FF),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<HabitCubit, HabitState>(
      builder: (context, state) {
        if (state is HabitLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
        }
        if (state is HabitError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 8),
                Text(state.message, textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => context.read<HabitCubit>().loadHabits(),
                  child: const Text('Повторить'),
                ),
              ],
            ),
          );
        }
        if (state is HabitLoaded) {
          if (state.habits.isEmpty) return _buildEmpty();

          // Показываем только привычки на сегодняшний день недели
          final todayWeekday = DateTime.now().weekday;
          final todaysHabits = state.habits
              .where((h) => h.weekDays.contains(todayWeekday))
              .toList();

          if (todaysHabits.isEmpty) return _buildRestDay();

          final completed = todaysHabits.where((h) => state.isCompletedToday(h.id)).length;
          return Column(
            children: [
              _buildProgress(completed, todaysHabits.length),
              Expanded(
                child: ListView.builder(
                  itemCount: todaysHabits.length,
                  padding: const EdgeInsets.only(bottom: 100),
                  itemBuilder: (context, index) {
                    final habit = todaysHabits[index];
                    return HabitCard(
                      habit: habit,
                      isCompleted: state.isCompletedToday(habit.id),
                      onToggle: () => context.read<HabitCubit>().toggleToday(habit.id),
                      onTap: () => context.push('/habit/${habit.id}', extra: habit),
                      onDelete: () => context.read<HabitCubit>().deleteHabit(habit.id),
                    );
                  },
                ),
              ),
            ],
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildProgress(int completed, int total) {
    final percent = total > 0 ? completed / total : 0.0;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF9C8FFF)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$completed из $total выполнено сегодня',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🌱', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text('Нет привычек', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Нажмите + чтобы добавить первую привычку',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildRestDay() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🛋️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text('Сегодня выходной!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'На сегодня привычек не запланировано',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
