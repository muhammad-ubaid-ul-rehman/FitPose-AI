import '../../core/constants/exercise_constants.dart';

/// Static metadata for an exercise (for the Exercises list screen).
/// Per-rep grading logic lives in domain/exercises/rules/* (ported later).
class ExerciseModel {
  final ExerciseType type;
  final String description;
  final String iconAsset;
  final int defaultTargetReps;

  const ExerciseModel({
    required this.type,
    required this.description,
    required this.iconAsset,
    this.defaultTargetReps = 12,
  });
}
