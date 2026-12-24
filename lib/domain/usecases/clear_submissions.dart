import '../repositories/submission_repository.dart';

/// Clears all stored submissions from local storage.
class ClearSubmissions {
  const ClearSubmissions(this._repository);

  final SubmissionRepository _repository;

  Future<void> call() => _repository.clearSubmissions();
}
