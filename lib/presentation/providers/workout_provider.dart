import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/exercise_constants.dart';
import '../../data/models/pose_landmark_model.dart';
import '../../data/models/rep_result_model.dart';
import '../../data/models/session_model.dart';
import '../../domain/exercises/exercise_validator.dart';
import '../../domain/exercises/exercise_validator_factory.dart';
import '../../domain/exercises/rep_counter.dart';
import '../../domain/pose/pose_detector.dart';
import '../../domain/pose/pose_detector_mobile.dart';
import 'core_providers.dart';

/// Drives the live Workout screen: current exercise, running rep count,
/// last feedback message, camera/pose-detector lifecycle. Wires together
/// PoseDetector -> ExerciseValidator -> RepCounter -> VoiceCoach, then
/// persists the finished session through SessionRepository on stop().
class WorkoutState {
  final ExerciseType exerciseType;
  final int correctReps;
  final int totalReps;
  final String? lastFeedback;
  final bool isRunning;
  final bool poseDetected;

  const WorkoutState({
    required this.exerciseType,
    this.correctReps = 0,
    this.totalReps = 0,
    this.lastFeedback,
    this.isRunning = false,
    this.poseDetected = false,
  });

  WorkoutState copyWith({
    int? correctReps,
    int? totalReps,
    String? lastFeedback,
    bool? isRunning,
    bool? poseDetected,
  }) {
    return WorkoutState(
      exerciseType: exerciseType,
      correctReps: correctReps ?? this.correctReps,
      totalReps: totalReps ?? this.totalReps,
      lastFeedback: lastFeedback ?? this.lastFeedback,
      isRunning: isRunning ?? this.isRunning,
      poseDetected: poseDetected ?? this.poseDetected,
    );
  }
}

class WorkoutNotifier extends StateNotifier<WorkoutState> {
  final Ref _ref;
  late final ExerciseValidator _validator;
  late final RepCounter _repCounter;

  PoseDetector? _poseDetector;
  StreamSubscription<PoseFrameModel>? _frameSub;
  final List<RepResultModel> _repResults = [];
  DateTime? _sessionStart;

  WorkoutNotifier(this._ref, ExerciseType type)
      : super(WorkoutState(exerciseType: type)) {
    _validator = ExerciseValidatorFactory.forType(type);
    _repCounter = RepCounter(type);
  }

  Future<void> start() async {
    if (state.isRunning) return;
    // Clear any leftover counts/results from a previous workout so a
    // second session on the same provider starts from zero.
    _repCounter.reset();
    _repResults.clear();
    _sessionStart = DateTime.now();

    // NOTE: PoseDetectorMobile wraps camera + google_mlkit_pose_detection.
    // It needs on-device testing (camera image format handling is
    // platform-specific) — see its file header for caveats.
    _poseDetector = PoseDetectorMobile();
    await _poseDetector!.initialize();
    _frameSub = _poseDetector!.frames.listen(_onFrame);

    state = state.copyWith(
      isRunning: true,
      correctReps: 0,
      totalReps: 0,
      lastFeedback: null,
      poseDetected: false,
    );
  }

  void _onFrame(PoseFrameModel frame) {
    final startCheck = _validator.checkStart(frame);
    final targetCheck = _validator.checkTarget(frame);

    if (_validator.isHoldExercise) {
      // Plank-style: no rep counting, just surface the live form feedback.
      state = state.copyWith(
        poseDetected: frame.landmarks.isNotEmpty,
        lastFeedback: targetCheck.feedback,
      );
      return;
    }

    final result = _repCounter.updateState(
      isStartPosition: startCheck.ok,
      isTargetPosition: targetCheck.inTarget,
      isCorrectForm: targetCheck.goodForm,
    );

    if (result.repCompleted) {
      final voice = _ref.read(voiceCoachProvider);
      final isCorrect = result.repType == 'correct';
      if (isCorrect) {
        voice.alertRepCorrect();
      } else {
        voice.alertRepIncorrect();
      }
      _repResults.add(RepResultModel(
        repIndex: _repCounter.totalReps - 1,
        isCorrect: isCorrect,
        formAccuracy: (_repCounter.repAccuracyHistory.last) / 100,
        timestamp: DateTime.now(),
        feedback: targetCheck.feedback,
      ));
    }

    state = state.copyWith(
      correctReps: _repCounter.correctReps,
      totalReps: _repCounter.totalReps,
      lastFeedback: targetCheck.feedback,
      poseDetected: frame.landmarks.isNotEmpty,
    );
  }

  /// Stops the camera/pose stream and persists the session.
  Future<SessionModel> stop() async {
    await _frameSub?.cancel();
    await _poseDetector?.dispose();

    final session = SessionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      exerciseType: state.exerciseType,
      startedAt: _sessionStart ?? DateTime.now(),
      endedAt: DateTime.now(),
      reps: _repResults,
    );
    await _ref.read(sessionRepositoryProvider).addSession(session);

    state = state.copyWith(isRunning: false);
    return session;
  }

  @override
  void dispose() {
    _frameSub?.cancel();
    _poseDetector?.dispose();
    super.dispose();
  }
}

final workoutProvider =
    StateNotifierProvider.family<WorkoutNotifier, WorkoutState, ExerciseType>(
  (ref, type) => WorkoutNotifier(ref, type),
);
