import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_mountain_climbers_start / _target.
class MountainClimberRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.mountainClimber;

  @override
  bool get isHoldExercise => false;

  @override
  StartCheck checkStart(PoseFrameModel frame) {
    final bodyLine = PoseGeometry.checkAlignment(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle,
        threshold: 25);
    final leftElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftElbow, LandmarkNames.leftWrist);
    final rightElbow = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightShoulder, LandmarkNames.rightElbow, LandmarkNames.rightWrist);
    final arms = leftElbow != null && rightElbow != null &&
        PoseGeometry.checkAngleMatch(leftElbow, 170, angleTolerance: 25, positionTolerance: 0.25) &&
        PoseGeometry.checkAngleMatch(rightElbow, 170, angleTolerance: 25, positionTolerance: 0.25);
    if (bodyLine && arms) {
      return const StartCheck(true, 'Plank position ready');
    }
    return const StartCheck(false, 'Get into plank position');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final leftKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    final rightKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightHip, LandmarkNames.rightKnee, LandmarkNames.rightAnkle);
    final leftDrive = leftKnee != null && leftKnee < 110;
    final rightDrive = rightKnee != null && rightKnee < 110;
    final inTarget = leftDrive || rightDrive;
    final bodyLine = PoseGeometry.checkAlignment(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle,
        threshold: 25);

    var good = true;
    final issues = <String>[];
    if (!bodyLine) {
      issues.add('Keep hips stable');
      good = false;
    }
    if (!inTarget) {
      issues.add('Drive knees to chest');
      good = false;
    }

    if (good) return TargetCheck(inTarget, true, 'Good form');
    return TargetCheck(inTarget, false, issues.isEmpty ? 'Fix form' : issues.join('; '));
  }
}
