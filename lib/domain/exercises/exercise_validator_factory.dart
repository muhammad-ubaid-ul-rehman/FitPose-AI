import '../../core/constants/exercise_constants.dart';
import 'exercise_validator.dart';
import 'rules/squat_rule.dart';
import 'rules/pushup_rule.dart';
import 'rules/lunge_rule.dart';
import 'rules/plank_rule.dart';
import 'rules/burpee_rule.dart';
import 'rules/mountain_climber_rule.dart';
import 'rules/glute_bridge_rule.dart';
import 'rules/jumping_jack_rule.dart';
import 'rules/high_knees_rule.dart';
import 'rules/triceps_dip_rule.dart';

/// Single place that maps ExerciseType -> its ExerciseValidator.
/// Callers (WorkoutNotifier) ask for a validator by type instead of
/// constructing rule classes directly.
class ExerciseValidatorFactory {
  ExerciseValidatorFactory._();

  static ExerciseValidator forType(ExerciseType type) {
    switch (type) {
      case ExerciseType.squat:
        return SquatRule();
      case ExerciseType.pushUp:
        return PushUpRule();
      case ExerciseType.lunge:
        return LungeRule();
      case ExerciseType.plank:
        return PlankRule();
      case ExerciseType.burpee:
        return BurpeeRule();
      case ExerciseType.mountainClimber:
        return MountainClimberRule();
      case ExerciseType.gluteBridge:
        return GluteBridgeRule();
      case ExerciseType.jumpingJack:
        return JumpingJackRule();
      case ExerciseType.highKnees:
        return HighKneesRule();
      case ExerciseType.tricepsDip:
        return TricepsDipRule();
    }
  }
}
