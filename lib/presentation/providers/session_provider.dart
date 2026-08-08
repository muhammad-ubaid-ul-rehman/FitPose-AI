import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/session_model.dart';
import 'core_providers.dart';

/// Exposes session history to History/Summary screens, backed by
/// SessionRepository (Hive datasource).
final sessionListProvider =
    StateNotifierProvider<SessionListNotifier, List<SessionModel>>(
  (ref) => SessionListNotifier(ref),
);

class SessionListNotifier extends StateNotifier<List<SessionModel>> {
  final Ref _ref;
  SessionListNotifier(this._ref) : super(const []);

  Future<void> load() async {
    final repo = _ref.read(sessionRepositoryProvider);
    state = await repo.getSessions();
  }

  Future<void> add(SessionModel session) async {
    final repo = _ref.read(sessionRepositoryProvider);
    await repo.addSession(session);
    state = [...state, session];
  }
}
