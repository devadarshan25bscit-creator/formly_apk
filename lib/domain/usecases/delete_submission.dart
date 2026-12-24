import '../repositories/submission_repository.dart';

/// Deletes a single submission by its identifier.
class DeleteSubmission {
  const DeleteSubmission(this._repository);

  final SubmissionRepository _repository;

  Future<void> call(String id) => _repository.deleteSubmission(id);
}
