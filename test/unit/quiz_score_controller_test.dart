import 'package:flutter_test/flutter_test.dart';
import 'package:formly/presentation/controllers/quiz_score_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('QuizScoreController', () {
    test('saves attempts, tracks best score, persists, and resets', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = QuizScoreController(prefs: prefs);
      await controller.load();

      expect(controller.totalAttempts, 0);
      expect(controller.quizzesPassedCount, 0);

      final firstBest = await controller.saveAttempt(
        quizId: 'quiz_identity_kyc',
        score: 2,
        totalQuestions: 5,
      );
      expect(firstBest, isTrue);
      expect(controller.quizzesPassedCount, 0);

      final higherBest = await controller.saveAttempt(
        quizId: 'quiz_identity_kyc',
        score: 4,
        totalQuestions: 5,
      );
      expect(higherBest, isTrue);
      expect(controller.quizzesPassedCount, 1);

      final lowerAttempt = await controller.saveAttempt(
        quizId: 'quiz_identity_kyc',
        score: 3,
        totalQuestions: 5,
      );
      expect(lowerAttempt, isFalse);

      final reloaded = QuizScoreController(prefs: prefs);
      await reloaded.load();
      final record = reloaded.recordFor('quiz_identity_kyc');
      expect(record, isNotNull);
      expect(record!.bestScore, 4);
      expect(record.latestScore, 3);
      expect(record.attempts, 3);
      expect(reloaded.totalAttempts, 3);

      await reloaded.resetAll();
      expect(reloaded.totalAttempts, 0);
      expect(reloaded.recordFor('quiz_identity_kyc'), isNull);
    });
  });
}
