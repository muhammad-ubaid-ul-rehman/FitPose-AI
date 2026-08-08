import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_lunges_start / validate_lunges_bottom.
class LungeRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.lunge;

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
        return const StartCheck(true, 'Starting position ready');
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

    final inTarget = leftKnee != null && rightKnee != null &&
        _match(leftKnee, 90) && _match(rightKnee, 90);

    var good = true;
    final issues = <String>[];
    for (final entry in {'front knee': leftKnee, 'back knee': rightKnee}.entries) {
      if (entry.value == null) {
        good = false;
        issues.add('${entry.key} not visible');
      } else if (!_match(entry.value, 90)) {
        good = false;
        issues.add(entry.value! > 90 ? 'Bend knees to 90 degrees' : 'Knees too bent');
      }
    }

    if (good) return TargetCheck(inTarget, true, 'Perfect lunge');
    return TargetCheck(inTarget, false, issues.isEmpty ? 'Fix lunge form' : issues.join('; '));
  }
}
