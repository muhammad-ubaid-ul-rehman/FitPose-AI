import 'dart:convert';
import 'package:hive_ce/hive_ce.dart';
import '../../models/session_model.dart';

/// Hive-backed local storage, storing each session as a JSON string —
/// mirrors utils/session_manager.py's data/sessions.json (a flat JSON
/// list) closely enough to port getStatistics()/etc. 1:1, while getting
/// Hive's faster, app-sandboxed storage instead of a raw file.
abstract class SessionLocalDataSource {
  Future<List<SessionModel>> getAllSessions();
  Future<void> saveSession(SessionModel session);
  Future<void> deleteSession(String id);
  Future<void> clearAll();
}

class SessionLocalDataSourceHive implements SessionLocalDataSource {
  static const String boxName = 'fitpose_sessions';
  Box<String>? _box;

  Future<Box<String>> _openBox() async {
    _box ??= await Hive.openBox<String>(boxName);
    return _box!;
  }

  @override
  Future<List<SessionModel>> getAllSessions() async {
    final box = await _openBox();
    return box.values
        .map((raw) => SessionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveSession(SessionModel session) async {
    final box = await _openBox();
    await box.put(session.id, jsonEncode(session.toJson()));
  }

  @override
  Future<void> deleteSession(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  @override
  Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
