/// Base failure type returned across domain and data layers.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Failure triggered when local storage cannot be read or written.
final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Failure triggered when form validation rules are not satisfied.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Failure triggered when a requested template or submission is missing.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}
