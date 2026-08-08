import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_glute_bridge_start / _top.
class GluteBridgeRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.gluteBridge;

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
    final kneeAngle = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    if (kneeAngle != null && _match(kneeAngle, 90)) {
      return const StartCheck(true, 'Starting position');
    }
    return const StartCheck(false, 'Bend knees 90 degrees');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final hipLine = PoseGeometry.checkAlignment(frame,
        LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftKnee,
        threshold: 25);
    final inTarget = hipLine;
    final kneeAngle = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);

    var good = true;
    final issues = <String>[];
    if (!hipLine) {
      issues.add('Lift hips higher');
      good = false;
    }
    if (kneeAngle != null && !_match(kneeAngle, 90)) {
      issues.add('Keep knees bent');
      good = false;
    }

    if (good) return TargetCheck(inTarget, true, 'Perfect bridge');
    return TargetCheck(
        inTarget, false, issues.isEmpty ? 'Fix bridge form' : issues.join('; '));
  }
}
