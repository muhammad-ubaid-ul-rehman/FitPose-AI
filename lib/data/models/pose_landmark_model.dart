/// Platform-agnostic pose landmark — the common shape every PoseDetector
/// implementation (ML Kit today, TFLite/MediaPipe-web later) must emit,
/// so domain/exercises rules never touch a platform-specific type.
class PoseLandmarkModel {
  final String name; // e.g. "leftKnee", mirrors MediaPipe landmark names
  final double x;
  final double y;
  final double z;
  final double likelihood; // visibility/confidence, 0..1

  const PoseLandmarkModel({
    required this.name,
    required this.x,
    required this.y,
    required this.z,
    required this.likelihood,
  });
}

/// One frame's worth of landmarks, keyed by name for O(1) lookup
/// (e.g. frame.landmarks['leftKnee']).
class PoseFrameModel {
  final Map<String, PoseLandmarkModel> landmarks;
  final DateTime timestamp;

  const PoseFrameModel({required this.landmarks, required this.timestamp});
}
