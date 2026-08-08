import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_high_knees_start / _target.
class HighKneesRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.highKnees;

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
    final leftKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    final rightKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightHip, LandmarkNames.rightKnee, LandmarkNames.rightAnkle);
    if (leftKnee != null && rightKnee != null) {
      if (_match(leftKnee, 170) && _match(rightKnee, 170)) {
        return const StartCheck(true, 'Standing ready');
      }
    }
    return const StartCheck(false, 'Stand straight');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final leftKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.leftHip, LandmarkNames.leftKnee, LandmarkNames.leftAnkle);
    final rightKnee = PoseGeometry.calculateAngle(frame,
        LandmarkNames.rightHip, LandmarkNames.rightKnee, LandmarkNames.rightAnkle);
    final leftLift = leftKnee != null && leftKnee < 110;
    final rightLift = rightKnee != null && rightKnee < 110;
    final inTarget = leftLift || rightLift;

    if (inTarget) return TargetCheck(inTarget, true, 'Good knee lift');
    return TargetCheck(inTarget, false, 'Lift knees to hip height');
  }
}
