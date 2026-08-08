import '../../core/constants/exercise_config.dart';
import '../../core/constants/exercise_constants.dart';

enum RepState { none, start, down }

/// Result of one updateState() call — mirrors Python's
/// (rep_completed, rep_type) tuple return.
class RepUpdateResult {
  final bool repCompleted;
  final String? repType; // 'correct' | 'incorrect' | null
  const RepUpdateResult(this.repCompleted, this.repType);
}

/// Direct port of mobile/app/core/rep_counter.py's RepCounter class —
/// the generic start->target->start state machine shared by every
/// exercise except Plank (a hold, tracked separately by hold duration).
/// One instance per active workout session.
class RepCounter {
  final ExerciseType exercise;

  RepState state = RepState.none;
  int totalReps = 0;
  int correctReps = 0;
  int incorrectReps = 0;

  DateTime? _currentRepStartTime;
  final List<Duration> repTimes = [];

  /// Real posture accuracy % per completed rep.
  final List<int> repAccuracyHistory = [];

  bool _repFormCorrect = true;
  int _targetFrames = 0;
  int _correctTargetFrames = 0;

  final List<String> warnings = [];

  RepCounter(this.exercise);

  /// Resets all per-session counters so the same instance can be reused
  /// for a fresh workout without stale rep counts carrying over.
  void reset() {
    state = RepState.none;
    totalReps = 0;
    correctReps = 0;
    incorrectReps = 0;
    _currentRepStartTime = null;
    repTimes.clear();
    repAccuracyHistory.clear();
    _repFormCorrect = true;
    _targetFrames = 0;
    _correctTargetFrames = 0;
    warnings.clear();
  }

  /// none -> start (start position) -> down (target reached) -> back to
  /// start = one rep. Form is graded frame-by-frame while in the target
  /// position; a rep is "correct" if >= REP_CORRECT_THRESHOLD% of target
  /// frames were within tolerance (up to 25% off still counts as correct).
  RepUpdateResult updateState({
    required bool isStartPosition,
    required bool isTargetPosition,
    required bool isCorrectForm,
  }) {
    var repCompleted = false;
    String? repType;

    switch (state) {
      case RepState.none:
        if (isStartPosition) {
          state = RepState.start;
          _currentRepStartTime = DateTime.now();
        }
        break;

      case RepState.start:
        if (isTargetPosition) {
          state = RepState.down;
          _repFormCorrect = isCorrectForm;
          _targetFrames = 1;
          _correctTargetFrames = isCorrectForm ? 1 : 0;
        }
        break;

      case RepState.down:
        if (isStartPosition) {
          state = RepState.start;
          repCompleted = true;

          if (_currentRepStartTime != null) {
            repTimes.add(DateTime.now().difference(_currentRepStartTime!));
            _currentRepStartTime = DateTime.now();
          }

          final repAccuracy = _targetFrames > 0
              ? ((_correctTargetFrames / _targetFrames) * 100).round()
              : (_repFormCorrect ? 100 : 0);
          repAccuracyHistory.add(repAccuracy);

          if (repAccuracy >= ExerciseConfig.repCorrectThreshold) {
            correctReps++;
            repType = 'correct';
          } else {
            incorrectReps++;
            repType = 'incorrect';
          }

          totalReps++;
          _repFormCorrect = true;
          _targetFrames = 0;
          _correctTargetFrames = 0;
        } else if (isTargetPosition) {
          _targetFrames++;
          if (isCorrectForm) {
            _correctTargetFrames++;
          } else {
            _repFormCorrect = false;
          }
        }
        break;
    }

    return RepUpdateResult(repCompleted, repType);
  }

  String _speedLabel(Duration d) {
    final seconds = d.inMilliseconds / 1000.0;
    const t = ExerciseConfig.speedThresholds;
    if (seconds < t['too_fast']!) return 'Too Fast';
    if (seconds < t['fast']!) return 'Fast';
    if (seconds < t['normal']!) return 'Normal';
    if (seconds < t['slow']!) return 'Slow';
    return 'Too Slow';
  }

  String getSpeedAnalysis() {
    if (repTimes.isEmpty) return 'N/A';
    final avgMs =
        repTimes.map((d) => d.inMilliseconds).reduce((a, b) => a + b) / repTimes.length;
    return _speedLabel(Duration(milliseconds: avgMs.round()));
  }

  String getCurrentSpeed() {
    if (repTimes.isEmpty) return 'Normal';
    return _speedLabel(repTimes.last);
  }

  int getAccuracyPercentage() {
    if (totalReps == 0) return 100;
    return ((correctReps / totalReps) * 100).round();
  }

  void addWarning(String warningMsg) {
    if (!warnings.contains(warningMsg)) warnings.add(warningMsg);
  }

  Map<String, dynamic> getSummary() {
    return {
      'exercise': exercise.label,
      'total_reps': totalReps,
      'correct_reps': correctReps,
      'incorrect_reps': incorrectReps,
      'accuracy': getAccuracyPercentage(),
      'speed': getSpeedAnalysis(),
      'rep_times_seconds': repTimes.map((d) => d.inMilliseconds / 1000.0).toList(),
      'rep_accuracy_history': repAccuracyHistory,
      'warnings': warnings,
    };
  }
}
