import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_plank — the only single-phase check in
/// exercise_rules.py (a hold, not a start/target/start rep cycle).
/// checkTarget() carries the real per-frame form check; checkStart()
/// is a trivial pass-through so callers using the shared interface
/// don't special-case Plank until they read hold-duration logic.
class PlankRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.plank;

  @override
  bool get isHoldExercise => true;

  bool _match(double? actual, double target) => PoseGeometry.checkAngleMatch(
        actual,
        target,
        angleTolerance: ExerciseConfig.angleTolerance,
        positionTolerance: ExerciseConfig.positionTolerance,
      );

  @override
  StartCheck checkStart(PoseFrameModel frame) => const StartCheck(true, 'Get into plank position');

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final bodyLine = PoseGeometry.checkAlignment(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle,
        threshold: 25);
    final leftElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftElbow, LandmarkNames.leftWrist);
    final rightElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightShoulder, LandmarkNames.rightElbow, LandmarkNames.rightWrist);
    final forearms = leftElbow != null && rightElbow != null &&
        _match(leftElbow, 90) && _match(rightElbow, 90);

    var good = true;
    final issues = <String>[];
    if (!bodyLine) {
      good = false;
      final leftShoulderY = PoseGeometry.getPosition(frame, LandmarkNames.leftShoulder)?.$2;
      final leftHipY = PoseGeometry.getPosition(frame, LandmarkNames.leftHip)?.$2;
      if (leftShoulderY != null && leftHipY != null) {
        // NOTE: Python compared raw pixel Y with a +50px threshold.
        // PoseFrameModel coordinates are normalized [0,1], so 50px has no
        // fixed equivalent — using an approximate 0.04 normalized margin.
        // Recalibrate against real camera frames in device testing.
        issues.add(leftHipY > leftShoulderY + 0.04 ? 'Lift your hips' : 'Lower your hips');
      } else {
        issues.add('Not visible');
      }
    }
    if (!forearms) {
      good = false;
      issues.add('Support on forearms');
    }

    if (good) return const TargetCheck(true, true, 'Perfect plank');
    return TargetCheck(false, false, issues.isEmpty ? 'Fix plank form' : issues.join('; '));
  }
}
