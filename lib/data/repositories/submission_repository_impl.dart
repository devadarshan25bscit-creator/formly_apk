import '../../domain/entities/form_submission_entity.dart';
import '../../domain/repositories/submission_repository.dart';
import '../datasources/submission_local_datasource.dart';
import '../models/form_submission_model.dart';

/// Concrete implementation persisting submissions to local storage.
class SubmissionRepositoryImpl implements SubmissionRepository {
  SubmissionRepositoryImpl(this._localDataSource);

  final SubmissionLocalDataSource _localDataSource;

  @override
  Future<List<FormSubmissionEntity>> getSubmissions() async {
    return _localDataSource.loadSubmissions();
  }

  @override
  Future<void> saveSubmission(FormSubmissionEntity submission) async {
    final current = await _localDataSource.loadSubmissions();
    final updated = [
      FormSubmissionModel.fromEntity(submission),
      ...current.where((item) => item.id != submission.id),
    ];
    await _localDataSource.saveAllSubmissions(updated);
  }

  @override
  Future<void> deleteSubmission(String id) async {
    final current = await _localDataSource.loadSubmissions();
    final updated = current.where((item) => item.id != id).toList();
    await _localDataSource.saveAllSubmissions(updated);
  }

  @override
  Future<void> clearSubmissions() => _localDataSource.clearAll();
}
