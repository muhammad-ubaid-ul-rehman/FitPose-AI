/// App-wide config flags — e.g. toggling voice coaching, model paths.
/// Kept separate from core/constants so it can vary per build flavor
/// (dev/prod) once flavors are set up.
class Env {
  Env._();

  static const bool voiceCoachingEnabledByDefault = true;
  static const int defaultTargetReps = 12;
}
