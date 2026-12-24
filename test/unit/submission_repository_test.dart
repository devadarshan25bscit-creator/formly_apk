import 'package:flutter_test/flutter_test.dart';
import 'package:formly/data/datasources/submission_local_datasource.dart';
import 'package:formly/data/repositories/submission_repository_impl.dart';
import 'package:formly/domain/entities/form_submission_entity.dart';
import 'package:formly/domain/entities/form_template_entity.dart';
import 'package:formly/domain/usecases/clear_submissions.dart';
import 'package:formly/domain/usecases/delete_submission.dart';
import 'package:formly/domain/usecases/get_submissions.dart';
import 'package:formly/domain/usecases/save_submission.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Submission persistence use cases', () {
    test('saves, sorts newest first, deletes, and clears submissions', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = SharedPrefsSubmissionLocalDataSource(prefs: prefs);
      final repo = SubmissionRepositoryImpl(dataSource);

      final save = SaveSubmission(repo);
      final getAll = GetSubmissions(repo);
      final delete = DeleteSubmission(repo);
      final clear = ClearSubmissions(repo);

      final older = FormSubmissionEntity(
        id: 'sub_1',
        templateId: 'profile_setup',
        templateTitle: 'Profile Setup',
        category: FormCategory.profile,
        submittedAt: DateTime(2026, 12, 20, 10, 0),
        answers: const {'full_name': 'Alex'},
      );
      final newer = FormSubmissionEntity(
        id: 'sub_2',
        templateId: 'product_feedback',
        templateTitle: 'Product Feedback',
        category: FormCategory.feedback,
        submittedAt: DateTime(2026, 12, 24, 12, 0),
        answers: const {'overall_rating': 5},
      );

      await save(older);
      await save(newer);

      final list = await getAll();
      expect(list.length, 2);
      expect(list.first.id, 'sub_2');
      expect(list.last.id, 'sub_1');

      await delete('sub_2');
      final afterDelete = await getAll();
      expect(afterDelete.length, 1);
      expect(afterDelete.first.id, 'sub_1');

      await clear();
      expect(await getAll(), isEmpty);
    });
  });
}
