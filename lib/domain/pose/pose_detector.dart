import '../../data/models/pose_landmark_model.dart';

/// Platform-agnostic pose detection contract. Phase-1 (mobile) implements
/// this with google_mlkit_pose_detection; a future desktop implementation
/// (tflite_flutter) and web implementation (TF.js interop) plug in here
/// without the UI or exercise rules changing — this is the seam that
/// makes the mobile+web+PC goal realistic.
abstract class PoseDetector {
  Future<void> initialize();

  /// Emits one PoseFrameModel per processed camera frame.
  Stream<PoseFrameModel> get frames;

  Future<void> dispose();
}
