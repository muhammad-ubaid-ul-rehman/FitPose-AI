import '../models/exercise_model.dart';

/// Supplies the static list of the 10 supported exercises to the
/// Exercises screen. Backed by a constant list for now; could later
/// load from a remote config without changing callers.
abstract class ExerciseRepository {
  List<ExerciseModel> getAllExercises();
  ExerciseModel getById(String id);
}
