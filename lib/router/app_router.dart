import 'package:go_router/go_router.dart';
import '../models/habit.dart';
import '../views/home_screen.dart';
import '../views/add_habit_screen.dart';
import '../views/habit_detail_screen.dart';
import '../views/progress_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/add-habit',
      builder: (context, state) {
        final habit = state.extra as Habit?;
        return AddHabitScreen(habit: habit);
      },
    ),
    GoRoute(
      path: '/habit/:id',
      builder: (context, state) {
        final habit = state.extra as Habit;
        return HabitDetailScreen(habit: habit);
      },
    ),
    GoRoute(
      path: '/progress',
      builder: (context, state) => const ProgressScreen(),
    ),
  ],
);
