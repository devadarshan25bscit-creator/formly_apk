import 'package:flutter_test/flutter_test.dart';
import 'package:formly/domain/entities/eligibility_entity.dart';
import 'package:formly/domain/usecases/evaluate_eligibility.dart';

void main() {
  group('EvaluateEligibility', () {
    const evaluator = EvaluateEligibility();

    test('marks student with modest income and local residence eligible', () {
      const input = EligibilityInput(
        age: 21,
        incomeBracket: IncomeBracket.from1LTo25L,
        residenceType: ResidenceType.rural,
        isLocalResident: true,
        isStudent: true,
      );

      final results = evaluator(input);
      final byId = {for (final item in results) item.directoryFormId: item};

      expect(
        byId['dir_scholarship']?.status,
        EligibilityMatchStatus.eligible,
      );
      expect(
        byId['dir_domicile']?.status,
        EligibilityMatchStatus.eligible,
      );
      expect(
        byId['dir_health_scheme']?.status,
        EligibilityMatchStatus.eligible,
      );
      expect(
        byId['dir_pan_application']?.status,
        EligibilityMatchStatus.eligible,
      );
    });

    test('marks high-income non-student non-local appropriately', () {
      const input = EligibilityInput(
        age: 35,
        incomeBracket: IncomeBracket.above8L,
        residenceType: ResidenceType.urban,
        isLocalResident: false,
        isStudent: false,
      );

      final results = evaluator(input);
      final byId = {for (final item in results) item.directoryFormId: item};

      expect(
        byId['dir_scholarship']?.status,
        EligibilityMatchStatus.notMatched,
      );
      expect(
        byId['dir_domicile']?.status,
        EligibilityMatchStatus.notMatched,
      );
      expect(
        byId['dir_health_scheme']?.status,
        EligibilityMatchStatus.notMatched,
      );
      expect(
        byId['dir_pan_application']?.status,
        EligibilityMatchStatus.eligible,
      );
    });

    test('prioritizes senior citizens (60+) for health coverage', () {
      const input = EligibilityInput(
        age: 65,
        incomeBracket: IncomeBracket.from5LTo8L,
        residenceType: ResidenceType.urban,
        isLocalResident: true,
        isStudent: false,
      );

      final results = evaluator(input);
      final health =
          results.firstWhere((r) => r.directoryFormId == 'dir_health_scheme');
      expect(health.status, EligibilityMatchStatus.eligible);
    });
  });
}
