import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/exercise_constants.dart';

/// Grid of the 10 supported exercises. Tapping one pushes into the live
/// Workout screen. Maps to mobile/app/screens/exercises_screen.py.
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  static const _icons = {
    ExerciseType.squat: Icons.accessibility_new,
    ExerciseType.lunge: Icons.directions_walk,
    ExerciseType.pushUp: Icons.fitness_center,
    ExerciseType.plank: Icons.horizontal_rule,
    ExerciseType.burpee: Icons.bolt,
    ExerciseType.mountainClimber: Icons.terrain,
    ExerciseType.gluteBridge: Icons.airline_seat_flat,
    ExerciseType.jumpingJack: Icons.accessibility,
    ExerciseType.highKnees: Icons.directions_run,
    ExerciseType.tricepsDip: Icons.chair_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Exercises'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GridView.builder(
          itemCount: ExerciseType.values.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, index) {
            final type = ExerciseType.values[index];
            return GestureDetector(
              onTap: () => context.push('/workout/${type.name}'),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.surfaceMuted,
                      child: Icon(_icons[type], color: AppColors.primary),
                    ),
                    Text(
                      type.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '12 reps target',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
