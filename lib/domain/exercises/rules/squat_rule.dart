import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_squats_start / validate_squats_bottom
/// (mobile/app/core/exercise_rules.py).
class SquatRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.squat;

  @override
  bool get isHoldExercise => false;

  bool _match(double? actual, double target) => PoseGeometry.checkAngleMatch(
        actual,
        target,
        angleTolerance: ExerciseConfig.angleTolerance,
        positionTolerance: ExerciseConfig.positionTolerance,
      );

  @override
  StartCheck checkStart(PoseFrameModel frame) {
    final leftHip = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftKnee);
    final leftKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    final rightHip = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightShoulder, LandmarkNames.rightHip, LandmarkNames.rightKnee);
    final rightKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightHip, LandmarkNames.rightKnee, LandmarkNames.rightAnkle);

    if (leftHip == null || leftKnee == null || rightHip == null || rightKnee == null) {
      return const StartCheck(false, 'Move into frame');
    }
    if (_match(leftHip, 170) && _match(leftKnee, 170) &&
        _match(rightHip, 170) && _match(rightKnee, 170)) {
      return const StartCheck(true, 'Starting position detected');
    }
    return const StartCheck(false, 'Stand straight with feet shoulder-width');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final leftHip = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftKnee);
    final leftKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    final rightHip = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightShoulder, LandmarkNames.rightHip, LandmarkNames.rightKnee);
    final rightKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightHip, LandmarkNames.rightKnee, LandmarkNames.rightAnkle);

    final inBottom = leftHip != null && leftKnee != null &&
        _match(leftHip, 90) && _match(leftKnee, 90);

    var good = true;
    final issues = <String>[];

    if (leftHip == null || leftKnee == null || rightHip == null || rightKnee == null) {
      good = false;
      issues.add('Move into frame');
    } else {
      for (final val in [leftHip, leftKnee, rightHip, rightKnee]) {
        if (!_match(val, 90)) {
          good = false;
          issues.add(val > 90 ? 'Go lower' : "Don't squat too low");
          break;
        }
      }
    }

    final backAngle = PoseGeometry.calculateAngle(
        frame, LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle);
    if (backAngle != null && backAngle < 60) {
      issues.add('Keep chest up');
      good = false;
    }

    if (good) return TargetCheck(inBottom, true, 'Perfect squat');
    return TargetCheck(
        inBottom, false, issues.isEmpty ? 'Fix squat form' : issues.toSet().join('; '));
  }
}
