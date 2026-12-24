import '../entities/form_submission_entity.dart';
import '../repositories/submission_repository.dart';

/// Retrieves saved submissions sorted newest-first.
class GetSubmissions {
  const GetSubmissions(this._repository);

  final SubmissionRepository _repository;

  Future<List<FormSubmissionEntity>> call() async {
    final items = await _repository.getSubmissions();
    final sorted = List<FormSubmissionEntity>.from(items)
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return sorted;
  }
}
