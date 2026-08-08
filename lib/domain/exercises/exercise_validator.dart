import '../../core/constants/exercise_constants.dart';
import '../../data/models/pose_landmark_model.dart';

/// Result of checkStart() — mirrors Python's (bool, message) return.
class StartCheck {
  final bool ok;
  final String message;
  const StartCheck(this.ok, this.message);
}

/// Result of checkTarget() — mirrors Python's (in_target, good_form,
/// feedback) return.
class TargetCheck {
  final bool inTarget;
  final bool goodForm;
  final String feedback;
  const TargetCheck(this.inTarget, this.goodForm, this.feedback);
}

/// One instance per exercise — direct Dart port of the corresponding
/// validate_<exercise>_* methods on ExerciseValidator in
/// mobile/app/core/exercise_rules.py. Pure geometry logic, no camera/UI
/// dependency, so every implementation is unit-testable on its own.
///
/// Two-phase design mirrors the Python rep cycle:
/// start position -> target position -> back to start = one rep.
/// RepCounter (domain/exercises/rep_counter.dart) drives that state
/// machine and calls into these two methods each frame.
abstract class ExerciseValidator {
  ExerciseType get type;

  /// True only for Plank: it's a continuous hold, not a start/target/
  /// start rep cycle. Callers should track hold duration instead of
  /// calling RepCounter for this exercise (mirrors validate_plank being
  /// the only single-phase check in exercise_rules.py).
  bool get isHoldExercise => false;

  StartCheck checkStart(PoseFrameModel frame);
  TargetCheck checkTarget(PoseFrameModel frame);
}
