import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';
import 'squat_rule.dart';

/// Port of validate_burpees(img, phase). Start phase reuses the squat
/// start check (stand tall); target phase checks a straight-arm plank —
/// mirrors Python delegating to validate_squats_start for "start".
class BurpeeRule implements ExerciseValidator {
  final SquatRule _squatStart = SquatRule();

  @override
  ExerciseType get type => ExerciseType.burpee;

  @override
  bool get isHoldExercise => false;

  bool _match(double? actual, double target) => PoseGeometry.checkAngleMatch(
        actual,
        target,
        angleTolerance: ExerciseConfig.angleTolerance,
        positionTolerance: ExerciseConfig.positionTolerance,
      );

  @override
  StartCheck checkStart(PoseFrameModel frame) => _squatStart.checkStart(frame);

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final bodyLine = PoseGeometry.checkAlignment(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle,
        threshold: 30);
    final leftElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftElbow, LandmarkNames.leftWrist);
    final rightElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightShoulder, LandmarkNames.rightElbow, LandmarkNames.rightWrist);

    final inTarget = bodyLine && leftElbow != null && rightElbow != null &&
        _match(leftElbow, 170) && _match(rightElbow, 170);

    var good = true;
    final issues = <String>[];
    if (!bodyLine) {
      issues.add('Keep body straight');
      good = false;
    }
    if (!(leftElbow != null && rightElbow != null &&
        _match(leftElbow, 170) && _match(rightElbow, 170))) {
      issues.add('Support on straight arms');
      good = false;
    }

    if (good) return TargetCheck(inTarget, true, 'Good plank');
    return TargetCheck(
        inTarget, false, issues.isEmpty ? 'Fix burpee form' : issues.join('; '));
  }
}
