import '../entities/form_submission_entity.dart';
import '../repositories/submission_repository.dart';

/// Saves a validated submission to local storage.
class SaveSubmission {
  const SaveSubmission(this._repository);

  final SubmissionRepository _repository;

  Future<void> call(FormSubmissionEntity submission) {
    return _repository.saveSubmission(submission);
  }
}
