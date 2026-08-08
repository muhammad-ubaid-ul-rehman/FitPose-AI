/// Replaces utils/voice_manager.py (desktop, pyttsx3) and
/// mobile/app/core/voice.py (plyer.tts) with a single flutter_tts wrapper
/// (flutter_tts uses the platform's native TTS on both Android and iOS,
/// so one implementation covers what Python needed two backends for).
abstract class VoiceCoach {
  bool enabled = true;

  Future<void> speak(String message, {bool force = false});
  Future<void> stop();

  // ---- convenience alerts, mirrors voice.py's alert_* methods ----
  Future<void> alertStartDetected();
  Future<void> alertRepCorrect();
  Future<void> alertRepIncorrect();
  Future<void> alertPosture(String message);
  Future<void> alertSpeed(String speed);
  Future<void> alertSessionPaused();
  Future<void> alertSessionStopped();
}
