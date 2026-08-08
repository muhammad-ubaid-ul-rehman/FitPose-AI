import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local/session_local_datasource.dart';
import '../../data/repositories/session_repository.dart';
import '../../domain/voice/voice_coach.dart';
import '../../domain/voice/voice_coach_impl.dart';

/// App-wide singletons — one instance shared by every screen/provider
/// that needs storage or voice, instead of each screen constructing its
/// own (which would e.g. duplicate the Hive box handle or TTS engine).
final sessionLocalDataSourceProvider = Provider<SessionLocalDataSource>(
  (ref) => SessionLocalDataSourceHive(),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepositoryImpl(ref.watch(sessionLocalDataSourceProvider)),
);

final voiceCoachProvider = Provider<VoiceCoach>((ref) => VoiceCoachImpl());
