import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_pushups_start / validate_pushups_bottom.
class PushUpRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.pushUp;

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
  bool _bodyLine(PoseFrameModel f) => PoseGeometry.checkAlignment(f,
      LandmarkNames.leftShoulder, LandmarkNames.leftHip, LandmarkNames.leftAnkle,
      threshold: 25);

  @override
  StartCheck checkStart(PoseFrameModel frame) {
    final leftElbow = _leftElbow(frame);
    final rightElbow = _rightElbow(frame);
    final bodyLine = _bodyLine(frame);
    final elbows = leftElbow != null && rightElbow != null &&
        _match(leftElbow, 170) && _match(rightElbow, 170);
    if (elbows && bodyLine) {
      return const StartCheck(true, 'Plank position ready');
    }
    return const StartCheck(false, 'Arms straight, body aligned');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final leftElbow = _leftElbow(frame);
    final rightElbow = _rightElbow(frame);
    final bodyLine = _bodyLine(frame);

    final inBottom = leftElbow != null && rightElbow != null &&
        _match(leftElbow, 90) && _match(rightElbow, 90);

    var good = true;
    final issues = <String>[];
    if (!inBottom) {
      good = false;
      issues.add(leftElbow != null && leftElbow > 90 ? 'Go lower' : 'Lower chest to 90 degrees');
    }
    if (!bodyLine) {
      issues.add('Keep back straight');
      good = false;
    }

    if (good) return TargetCheck(inBottom, true, 'Perfect push-up');
    return TargetCheck(
        inBottom, false, issues.isEmpty ? 'Fix push-up form' : issues.join('; '));
  }
}
