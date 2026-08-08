import '../../core/constants/exercise_constants.dart';
import '../datasources/local/session_local_datasource.dart';
import '../models/session_model.dart';

/// Aggregate stats — mirrors session_manager.py's get_statistics() dict.
class SessionStatistics {
  final int totalSessions;
  final int totalReps;
  final int totalCorrect;
  final double avgAccuracy; // percentage, 0..100

  const SessionStatistics({
    required this.totalSessions,
    required this.totalReps,
    required this.totalCorrect,
    required this.avgAccuracy,
  });
}

/// Abstract contract the UI/providers depend on — never the datasource
/// directly. Keeps history/summary screens storage-agnostic (local now,
/// cloud-sync later per ROADMAP.md long-term item).
abstract class SessionRepository {
  Future<List<SessionModel>> getSessions();
  Future<void> addSession(SessionModel session);
  Future<void> deleteSession(String id);
  Future<List<SessionModel>> getSessionsByExercise(ExerciseType type);

  /// Aggregate stats for all sessions, optionally restricted to one
  /// exercise type and/or to sessions started at/after `from`.
  Future<SessionStatistics?> getStatistics({
    ExerciseType? exerciseType,
    DateTime? from,
  });

  Future<void> clearHistory();
}

/// Direct port of utils/session_manager.py's aggregation logic, backed
/// by SessionLocalDataSourceHive.
class SessionRepositoryImpl implements SessionRepository {
  final SessionLocalDataSource _dataSource;

  SessionRepositoryImpl(this._dataSource);

  @override
  Future<List<SessionModel>> getSessions() => _dataSource.getAllSessions();

  @override
  Future<void> addSession(SessionModel session) => _dataSource.saveSession(session);

  @override
  Future<void> deleteSession(String id) => _dataSource.deleteSession(id);

  @override
  Future<List<SessionModel>> getSessionsByExercise(ExerciseType type) async {
    final all = await _dataSource.getAllSessions();
    return all.where((s) => s.exerciseType == type).toList();
  }

  @override
  Future<SessionStatistics?> getStatistics({
    ExerciseType? exerciseType,
    DateTime? from,
  }) async {
    var sessions = await _dataSource.getAllSessions();
    if (exerciseType != null) {
      sessions = sessions.where((s) => s.exerciseType == exerciseType).toList();
    }
    if (from != null) {
      sessions =
          sessions.where((s) => !s.startedAt.isBefore(from)).toList();
    }
    if (sessions.isEmpty) return null;

    final totalReps = sessions.fold<int>(0, (sum, s) => sum + s.totalReps);
    final totalCorrect = sessions.fold<int>(0, (sum, s) => sum + s.correctReps);
    final avgAccuracy = totalReps > 0 ? (totalCorrect / totalReps) * 100 : 0.0;

    return SessionStatistics(
      totalSessions: sessions.length,
      totalReps: totalReps,
      totalCorrect: totalCorrect,
      avgAccuracy: double.parse(avgAccuracy.toStringAsFixed(1)),
    );
  }

  @override
  Future<void> clearHistory() => _dataSource.clearAll();
}
