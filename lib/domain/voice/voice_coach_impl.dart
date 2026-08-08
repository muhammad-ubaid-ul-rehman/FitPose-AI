import 'package:flutter_tts/flutter_tts.dart';
import '../../core/constants/exercise_config.dart';
import 'voice_coach.dart';

/// flutter_tts-backed implementation. Mirrors voice.py's debounce logic:
/// the same message is not repeated within 3 seconds unless `force`.
class VoiceCoachImpl implements VoiceCoach {
  final FlutterTts _tts = FlutterTts();

  String? _lastMessage;
  DateTime? _lastMessageTime;
  bool _isSpeaking = false;

  @override
  bool enabled = true;

  VoiceCoachImpl() {
    _tts.setStartHandler(() => _isSpeaking = true);
    _tts.setCompletionHandler(() => _isSpeaking = false);
    _tts.setCancelHandler(() => _isSpeaking = false);
    _tts.setErrorHandler((_) => _isSpeaking = false);
    _tts.setSpeechRate(0.5); // ~150 wpm, matches pyttsx3's rate=150 feel
    _tts.setVolume(0.9);
  }

  @override
  Future<void> speak(String message, {bool force = false}) async {
    if (!enabled) return;

    final now = DateTime.now();
    if (!force && message == _lastMessage && _lastMessageTime != null) {
      if (now.difference(_lastMessageTime!) < const Duration(seconds: 3)) {
        return;
      }
    }
    _lastMessage = message;
    _lastMessageTime = now;

    if (!_isSpeaking) {
      await _tts.speak(message);
    }
  }

  @override
  Future<void> stop() => _tts.stop();

  @override
  Future<void> alertStartDetected() => speak(voiceMessages['start_detected']!);

  @override
  Future<void> alertRepCorrect() => speak(voiceMessages['rep_correct']!);

  @override
  Future<void> alertRepIncorrect() => speak(voiceMessages['rep_incorrect']!);

  @override
  Future<void> alertPosture(String message) => speak(message);

  @override
  Future<void> alertSpeed(String speed) {
    if (speed == 'Too Fast') return speak(voiceMessages['too_fast']!);
    if (speed == 'Too Slow') return speak(voiceMessages['too_slow']!);
    return Future.value();
  }

  @override
  Future<void> alertSessionPaused() => speak(voiceMessages['session_paused']!, force: true);

  @override
  Future<void> alertSessionStopped() => speak(voiceMessages['session_stopped']!, force: true);
}
