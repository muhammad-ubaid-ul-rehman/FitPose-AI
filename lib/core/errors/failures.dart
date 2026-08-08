/// Lightweight failure types instead of throwing raw exceptions across
/// layers — used by repositories/providers to report camera, storage,
/// and pose-model errors in a UI-friendly way.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

class PoseModelFailure extends Failure {
  const PoseModelFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure(super.message);
}
