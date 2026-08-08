import '../../../core/constants/exercise_config.dart';
import '../../../core/constants/exercise_constants.dart';
import '../../../data/models/pose_landmark_model.dart';
import '../../pose/pose_geometry.dart';
import '../exercise_validator.dart';

/// Port of validate_jumping_jacks_start / _target (feet/shoulder ratio +
/// arms-overhead check, not angle-based like the others).
class JumpingJackRule implements ExerciseValidator {
  @override
  ExerciseType get type => ExerciseType.jumpingJack;

  @override
  bool get isHoldExercise => false;

  double? _feetShoulderRatio(PoseFrameModel f) {
    final shoulder = PoseGeometry.calculateDistance(
        f, LandmarkNames.leftShoulder, LandmarkNames.rightShoulder);
    final feet = PoseGeometry.calculateDistance(
        f, LandmarkNames.leftAnkle, LandmarkNames.rightAnkle);
    if (shoulder == null || feet == null || shoulder == 0) return null;
    return feet / shoulder;
  }

  /// True if both wrists are above (normalized-Y-wise, smaller y = higher)
  /// their shoulders by a visible margin.
  bool? _armsUp(PoseFrameModel f) {
    final lw = PoseGeometry.getPosition(f, LandmarkNames.leftWrist);
    final rw = PoseGeometry.getPosition(f, LandmarkNames.rightWrist);
    final ls = PoseGeometry.getPosition(f, LandmarkNames.leftShoulder);
    final rs = PoseGeometry.getPosition(f, LandmarkNames.rightShoulder);
    if (lw == null || rw == null || ls == null || rs == null) return null;
    // NOTE: Python used a 20px margin on pixel coords; approximated here
    // as a normalized margin — recalibrate during device testing.
    const margin = 0.02;
    return lw.$2 < ls.$2 - margin && rw.$2 < rs.$2 - margin;
  }

  @override
  StartCheck checkStart(PoseFrameModel frame) {
    final ratio = _feetShoulderRatio(frame);
    final armsUp = _armsUp(frame);
    if (armsUp == null || ratio == null) {
      return const StartCheck(false, 'Move into frame');
    }
    if (!armsUp && ratio < 1.3) {
      return const StartCheck(true, 'Starting position ready');
    }
    return const StartCheck(false, 'Stand with arms down, feet together');
  }

  @override
  TargetCheck checkTarget(PoseFrameModel frame) {
    final ratio = _feetShoulderRatio(frame);
    final armsUp = _armsUp(frame);
    if (armsUp == null || ratio == null) {
      return const TargetCheck(false, false, 'Move into frame');
    }
    final inTarget = armsUp && ratio > 1.4;

    var good = true;
    final issues = <String>[];
    if (!armsUp) {
      issues.add('Raise arms overhead');
      good = false;
    }
    if (!(ratio > 1.4)) {
      issues.add('Jump feet wide');
      good = false;
    }

    if (good) return TargetCheck(inTarget, true, 'Good');
    return TargetCheck(inTarget, false, issues.isEmpty ? 'Fix form' : issues.join('; '));
  }
}
