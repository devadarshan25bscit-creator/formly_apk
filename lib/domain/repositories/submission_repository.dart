import '../entities/form_submission_entity.dart';

/// Repository contract for persisting and querying form submissions.
abstract interface class SubmissionRepository {
  Future<List<FormSubmissionEntity>> getSubmissions();
  Future<void> saveSubmission(FormSubmissionEntity submission);
  Future<void> deleteSubmission(String id);
  Future<void> clearSubmissions();
}
