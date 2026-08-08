import 'dart:math';

/// Shared geometry helpers for joint-angle based form validation.
/// This is where pose_detection/pose_detector.py's angle math
/// (e.g. calculate_angle(a, b, c)) will be ported to Dart later —
/// kept isolated so exercise rules never do their own trig.
class AngleMath {
  AngleMath._();

  /// Placeholder signature matching the Python `calculate_angle`.
  /// Point = (x, y) in normalized [0,1] coordinates from the pose model.
  static double calculateAngle(
    (double, double) a,
    (double, double) b,
    (double, double) c,
  ) {
    final radians = atan2(c.$2 - b.$2, c.$1 - b.$1) -
        atan2(a.$2 - b.$2, a.$1 - b.$1);
    var angle = (radians * 180.0 / pi).abs();
    if (angle > 180) angle = 360 - angle;
    return angle;
  }
}
