import 'package:flutter_test/flutter_test.dart';
import 'package:fitpose/core/constants/exercise_constants.dart';
import 'package:fitpose/domain/exercises/rep_counter.dart';

// Mirrors the offline harness referenced in PROJECT_BRIEF.md
// (fitpose_mobile_core.py): a good rep should grade ~100%, a rep with
// bad form throughout the target phase should grade 0% and count as
// incorrect. This exercises RepCounter's state machine directly with
// synthetic start/target/form flags — no camera or real angles needed,
// since RepCounter doesn't know which exercise it's counting for.
void main() {
  group('RepCounter', () {
    test('one good rep is graded correct with 100% rep accuracy', () {
      final counter = RepCounter(ExerciseType.squat);

      // start position
      counter.updateState(
          isStartPosition: true, isTargetPosition: false, isCorrectForm: false);
      // enter target with good form
      counter.updateState(
          isStartPosition: false, isTargetPosition: true, isCorrectForm: true);
      // stay in target, still good form
      counter.updateState(
          isStartPosition: false, isTargetPosition: true, isCorrectForm: true);
      // back to start = rep completes
      final result = counter.updateState(
          isStartPosition: true, isTargetPosition: false, isCorrectForm: false);

      expect(result.repCompleted, isTrue);
      expect(result.repType, 'correct');
      expect(counter.totalReps, 1);
      expect(counter.correctReps, 1);
      expect(counter.incorrectReps, 0);
      expect(counter.repAccuracyHistory.last, 100);
    });

    test('a rep with consistently bad form is graded incorrect', () {
      final counter = RepCounter(ExerciseType.squat);

      counter.updateState(
          isStartPosition: true, isTargetPosition: false, isCorrectForm: false);
      counter.updateState(
          isStartPosition: false, isTargetPosition: true, isCorrectForm: false);
      counter.updateState(
          isStartPosition: false, isTargetPosition: true, isCorrectForm: false);
      final result = counter.updateState(
          isStartPosition: true, isTargetPosition: false, isCorrectForm: false);

      expect(result.repCompleted, isTrue);
      expect(result.repType, 'incorrect');
      expect(counter.totalReps, 1);
      expect(counter.correctReps, 0);
      expect(counter.incorrectReps, 1);
      expect(counter.repAccuracyHistory.last, 0);
    });

    test('accuracy percentage aggregates across multiple reps', () {
      final counter = RepCounter(ExerciseType.squat);

      void doRep(bool goodForm) {
        counter.updateState(
            isStartPosition: true, isTargetPosition: false, isCorrectForm: false);
        counter.updateState(
            isStartPosition: false, isTargetPosition: true, isCorrectForm: goodForm);
        counter.updateState(
            isStartPosition: true, isTargetPosition: false, isCorrectForm: false);
      }

      doRep(true);
      doRep(true);
      doRep(false);

      expect(counter.totalReps, 3);
      expect(counter.correctReps, 2);
      expect(counter.incorrectReps, 1);
      expect(counter.getAccuracyPercentage(), 67); // round(2/3 * 100)
    });
  });
}
