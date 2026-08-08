import 'package:go_router/go_router.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/exercises/exercises_screen.dart';
import '../../presentation/screens/workout/workout_screen.dart';
import '../../presentation/screens/summary/summary_screen.dart';
import '../../presentation/screens/history/history_screen.dart';

/// Central route table. Screen widgets stay dumb about navigation —
/// they call context.push('/workout/squat') etc.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/exercises',
      builder: (context, state) => const ExercisesScreen(),
    ),
    GoRoute(
      path: '/workout/:exerciseId',
      builder: (context, state) => WorkoutScreen(
        exerciseId: state.pathParameters['exerciseId']!,
      ),
    ),
    GoRoute(
      path: '/summary/:sessionId',
      builder: (context, state) => SummaryScreen(
        sessionId: state.pathParameters['sessionId']!,
      ),
    ),
    GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
  ],
);
