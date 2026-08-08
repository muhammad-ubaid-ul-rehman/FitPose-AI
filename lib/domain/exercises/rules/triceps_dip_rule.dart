import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_triceps_dips_start / _bottom.
class TricepsDipRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.tricepsDip;

  @override
  bool get isHoldExercise => false;

  bool _match(double? actual, double target) => PoseGeometry.checkAngleMatch(
        actual,
        target,
        angleTolerance: ExerciseConfig.angleTolerance,
        positionTolerance: ExerciseConfig.positionTolerance,
      );

  double? _leftElbow(PoseFrameModel f) => PoseGeometry.calculateAngle(
      f, LandmarkNames.leftShoulder, LandmarkNames.leftElbow, LandmarkNames.leftWrist);
  double? _rightElbow(PoseFrameModel f) => PoseGeometry.calculateAngle(
      f, LandmarkNames.rightShoulder, LandmarkNames.rightElbow, LandmarkNames.rightWrist);

  @override
  StartCheck checkStart(PoseFrameModel frame) {
    final leftElbow = _leftElbow(frame);
    final rightElbow = _rightElbow(frame);
    if (leftElbow != null && rightElbow != null) {
      if (_match(leftElbow, 180) && _match(rightElbow, 180)) {
        return const StartCheck(true, 'Starting position');
      }
    }
    return const StartCheck(false, 'Straighten arms');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final leftElbow = _leftElbow(frame);
    final rightElbow = _rightElbow(frame);
    final inTarget = leftElbow != null && rightElbow != null &&
        _match(leftElbow, 90) && _match(rightElbow, 90);

    var good = true;
    final issues = <String>[];
    for (final entry in {'left elbow': leftElbow, 'right elbow': rightElbow}.entries) {
      if (entry.value == null) {
        good = false;
        issues.add('${entry.key} not visible');
      } else if (!_match(entry.value, 90)) {
        good = false;
        issues.add(entry.value! > 90 ? 'Lower to 90 degrees' : 'Too deep');
      }
    }

    if (good) return TargetCheck(inTarget, true, 'Perfect dip');
    return TargetCheck(inTarget, false, issues.isEmpty ? 'Fix dip form' : issues.join('; '));
  }
}
