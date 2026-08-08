/// Direct port of mobile/app/core/config.py — tuning constants for pose
/// validation, rep grading, and speed feedback. Keep numbers identical to
/// the Python source unless a change is deliberate and tested.
class ExerciseConfig {
  ExerciseConfig._();

  // Tolerance (25% acceptable deviation) — mirrors ANGLE_TOLERANCE / POSITION_TOLERANCE
  static const double angleTolerance = 25; // degrees
  static const double positionTolerance = 0.25; // 25% of target angle

  /// A rep counts as CORRECT if posture accuracy during the target phase
  /// is at least this percentage (up to 25% off is still fine).
  static const int repCorrectThreshold = 75;

  /// Speed thresholds (seconds per rep) — mirrors SPEED_THRESHOLDS.
  static const Map<String, double> speedThresholds = {
    'too_fast': 0.5,
    'fast': 1.0,
    'normal': 2.5,
    'slow': 4.0,
  };

  static const double minFps = 10;
  static const double poseConfidence = 0.5;
  static const double detectionConfidence = 0.5;
}

/// Pose landmark name constants — mirrors config.py's LANDMARKS dict.
/// PoseDetector implementations must key PoseFrameModel.landmarks by
/// these exact names so ExerciseValidators can look them up.
class LandmarkNames {
  LandmarkNames._();

  static const nose = 'NOSE';
  static const leftShoulder = 'LEFT_SHOULDER';
  static const rightShoulder = 'RIGHT_SHOULDER';
  static const leftElbow = 'LEFT_ELBOW';
  static const rightElbow = 'RIGHT_ELBOW';
  static const leftWrist = 'LEFT_WRIST';
  static const rightWrist = 'RIGHT_WRIST';
  static const leftHip = 'LEFT_HIP';
  static const rightHip = 'RIGHT_HIP';
  static const leftKnee = 'LEFT_KNEE';
  static const rightKnee = 'RIGHT_KNEE';
  static const leftAnkle = 'LEFT_ANKLE';
  static const rightAnkle = 'RIGHT_ANKLE';
  static const leftHeel = 'LEFT_HEEL';
  static const rightHeel = 'RIGHT_HEEL';
}

/// Per-exercise on-screen tip — mirrors config.py's EXERCISE_TIPS.
const Map<String, String> exerciseTips = {
  'Squats': 'Stand straight, then go low until knees hit ~90 degrees.',
  'Lunges': 'Step forward and bend both knees to 90 degrees.',
  'Push-ups': 'Keep your body in a straight plank, chest to 90 degrees.',
  'Planks': 'Hold a straight body line on your forearms.',
  'Burpees': 'Stand -> plank -> stand. Keep your body straight.',
  'Mountain Climbers': 'In plank, drive knees to chest one at a time.',
  'Glute Bridges': 'Lie down, lift hips until body is straight.',
  'Jumping Jacks': 'Arms overhead and feet wide, then back together.',
  'High Knees': 'Run in place lifting knees to hip height.',
  'Triceps Dips': 'Support behind, bend elbows to 90 degrees.',
};

/// Voice alert text — mirrors config.py's VOICE_MESSAGES.
const Map<String, String> voiceMessages = {
  'start_detected': 'Starting position detected',
  'rep_correct': 'Correct',
  'rep_incorrect': 'Incorrect form',
  'back_straight': 'Keep your back straight',
  'go_lower': 'Go lower',
  'chest_up': 'Keep chest up',
  'too_fast': 'Slow down',
  'too_slow': 'Speed up',
  'not_visible': 'Move into frame',
  'session_paused': 'Session paused',
  'session_stopped': 'Session stopped',
};
