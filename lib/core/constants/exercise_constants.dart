/// Mirrors the 10 exercises supported by the Python core
/// (pose_detection/exercise_rules.py). Logic itself is ported later —
/// this enum is only the shared identity used across UI + domain layers.
enum ExerciseType {
  squat,
  lunge,
  pushUp,
  plank,
  burpee,
  mountainClimber,
  gluteBridge,
  jumpingJack,
  highKnees,
  tricepsDip,
}

extension ExerciseTypeLabel on ExerciseType {
  String get label {
    switch (this) {
      case ExerciseType.squat:
        return 'Squats';
      case ExerciseType.lunge:
        return 'Lunges';
      case ExerciseType.pushUp:
        return 'Push-ups';
      case ExerciseType.plank:
        return 'Planks';
      case ExerciseType.burpee:
        return 'Burpees';
      case ExerciseType.mountainClimber:
        return 'Mountain Climbers';
      case ExerciseType.gluteBridge:
        return 'Glute Bridges';
      case ExerciseType.jumpingJack:
        return 'Jumping Jacks';
      case ExerciseType.highKnees:
        return 'High Knees';
      case ExerciseType.tricepsDip:
        return 'Triceps Dips';
    }
  }
}
