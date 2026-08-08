import 'dart:math';
import '../../data/models/pose_landmark_model.dart';

/// Direct port of the geometry helpers in mobile/app/core/pose_detector.py
/// (get_position, calculate_angle, calculate_distance, check_alignment,
/// check_visibility). Every ExerciseValidator uses ONLY this class to read
/// pose data — never PoseFrameModel directly — so validators stay pure
/// and unit-testable without a camera.
class PoseGeometry {
  PoseGeometry._();

  /// Returns null if the landmark isn't present in this frame.
  static PoseLandmarkModel? _lm(PoseFrameModel frame, String name) =>
      frame.landmarks[name];

  /// (x, y) position of a landmark, or null if not detected.
  static (double, double)? getPosition(PoseFrameModel frame, String name) {
    final lm = _lm(frame, name);
    if (lm == null) return null;
    return (lm.x, lm.y);
  }

  /// Angle at `p2` formed by p1-p2-p3, in degrees (0-180).
  /// Mirrors calculate_angle(img, point1, point2, point3).
  static double? calculateAngle(
    PoseFrameModel frame,
    String p1,
    String p2,
    String p3,
  ) {
    final a = getPosition(frame, p1);
    final b = getPosition(frame, p2);
    final c = getPosition(frame, p3);
    if (a == null || b == null || c == null) return null;

    final radians =
        atan2(c.$2 - b.$2, c.$1 - b.$1) - atan2(a.$2 - b.$2, a.$1 - b.$1);
    var angle = (radians * 180.0 / pi).abs();
    if (angle > 180) angle = 360 - angle;
    return angle;
  }

  /// Straight-line distance between two landmarks.
  static double? calculateDistance(
    PoseFrameModel frame,
    String p1,
    String p2,
  ) {
    final a = getPosition(frame, p1);
    final b = getPosition(frame, p2);
    if (a == null || b == null) return null;
    return sqrt(pow(b.$1 - a.$1, 2) + pow(b.$2 - a.$2, 2));
  }

  /// True if p1-p2-p3 are ~collinear (angle near 180, within `threshold`).
  /// Mirrors check_alignment — used for "body in a straight line" checks
  /// (plank, push-up, burpee).
  static bool checkAlignment(
    PoseFrameModel frame,
    String p1,
    String p2,
    String p3, {
    double threshold = 20,
  }) {
    final angle = calculateAngle(frame, p1, p2, p3);
    if (angle == null) return false;
    return (180 - angle).abs() < threshold;
  }

  /// True if every named landmark has confidence >= threshold.
  static bool checkVisibility(
    PoseFrameModel frame,
    List<String> names, {
    double threshold = 0.5,
  }) {
    for (final name in names) {
      final lm = _lm(frame, name);
      if (lm == null || lm.likelihood < threshold) return false;
    }
    return true;
  }

  /// Tolerance = max(ANGLE_TOLERANCE, target * POSITION_TOLERANCE) —
  /// mirrors ExerciseValidator.check_angle_match in exercise_rules.py.
  static bool checkAngleMatch(
    double? actual,
    double target, {
    required double angleTolerance,
    required double positionTolerance,
  }) {
    if (actual == null) return false;
    final tolerance = max(angleTolerance, target * positionTolerance);
    return (actual - target).abs() <= tolerance;
  }
}
