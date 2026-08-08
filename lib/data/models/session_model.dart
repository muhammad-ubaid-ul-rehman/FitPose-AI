import '../../core/constants/exercise_constants.dart';
import 'rep_result_model.dart';

/// One completed/in-progress workout session.
/// Persisted locally today (Hive, as JSON — mirrors data/sessions.json /
/// utils/session_manager.py from the Python app); a future cloud-sync
/// repository can implement the same SessionRepository interface without
/// touching the UI.
class SessionModel {
  final String id;
  final ExerciseType exerciseType;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<RepResultModel> reps;

  const SessionModel({
    required this.id,
    required this.exerciseType,
    required this.startedAt,
    required this.reps,
    this.endedAt,
  });

  int get correctReps => reps.where((r) => r.isCorrect).length;
  int get totalReps => reps.length;
  double get accuracy => totalReps == 0 ? 0 : correctReps / totalReps;

  Map<String, dynamic> toJson() => {
        'id': id,
        'exercise': exerciseType.name,
        'started_at': startedAt.toIso8601String(),
        'ended_at': endedAt?.toIso8601String(),
        'reps': reps.map((r) => r.toJson()).toList(),
      };

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
        id: json['id'] as String,
        exerciseType: ExerciseType.values.byName(json['exercise'] as String),
        startedAt: DateTime.parse(json['started_at'] as String),
        endedAt: json['ended_at'] != null
            ? DateTime.parse(json['ended_at'] as String)
            : null,
        reps: (json['reps'] as List)
            .map((r) => RepResultModel.fromJson(r as Map<String, dynamic>))
            .toList(),
      );
}
