import '../entities/eligibility_entity.dart';

/// Pure deterministic evaluator computing preliminary eligibility results
/// from age, annual family income, and residence inputs.
class EvaluateEligibility {
  const EvaluateEligibility();

  List<EligibilityResultItem> call(EligibilityInput input) {
    final incomeLakhs = input.incomeBracket.upperLakhs;
    final results = <EligibilityResultItem>[];

    // 1. PAN Card Application
    results.add(
      EligibilityResultItem(
        directoryFormId: 'dir_pan_application',
        title: 'PAN Card Application',
        categoryLabel: 'Identity',
        status: input.age >= 18
            ? EligibilityMatchStatus.eligible
            : EligibilityMatchStatus.likely,
        reason: input.age >= 18
            ? 'Age ${input.age} qualifies for a standard individual PAN card.'
            : 'Applicants under 18 may apply through a parent or legal guardian.',
      ),
    );

    // 2. Aadhaar Address Update
    results.add(
      EligibilityResultItem(
        directoryFormId: 'dir_aadhaar_update',
        title: 'Aadhaar Address Update',
        categoryLabel: 'Identity',
        status: EligibilityMatchStatus.eligible,
        reason:
            'Available to all ${input.residenceType.displayName.toLowerCase()} residents with valid address proof.',
      ),
    );

    // 3. Scholarship Application
    if (input.isStudent && input.age <= 30 && incomeLakhs <= 5.0) {
      results.add(
        EligibilityResultItem(
          directoryFormId: 'dir_scholarship',
          title: 'Scholarship Application',
          categoryLabel: 'Education',
          status: EligibilityMatchStatus.eligible,
          reason:
              'Matches student status, age (${input.age}), and income (${input.incomeBracket.displayName}).',
        ),
      );
    } else if (input.isStudent && incomeLakhs <= 8.0) {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_scholarship',
          title: 'Scholarship Application',
          categoryLabel: 'Education',
          status: EligibilityMatchStatus.likely,
          reason:
              'Merit-based scholarships may still apply; verify scheme income limits.',
        ),
      );
    } else {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_scholarship',
          title: 'Scholarship Application',
          categoryLabel: 'Education',
          status: EligibilityMatchStatus.notMatched,
          reason: 'Primarily intended for enrolled students under income caps.',
        ),
      );
    }

    // 4. Income Certificate Form
    if (input.isLocalResident && incomeLakhs <= 8.0) {
      results.add(
        EligibilityResultItem(
          directoryFormId: 'dir_income_cert',
          title: 'Income Certificate Form',
          categoryLabel: 'Income',
          status: EligibilityMatchStatus.eligible,
          reason:
              'Local residence and income (${input.incomeBracket.displayName}) commonly qualify for EWS/fee concessions.',
        ),
      );
    } else if (input.isLocalResident) {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_income_cert',
          title: 'Income Certificate Form',
          categoryLabel: 'Income',
          status: EligibilityMatchStatus.likely,
          reason:
              'You can request one for official proof, though concession caps may not apply.',
        ),
      );
    } else {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_income_cert',
          title: 'Income Certificate Form',
          categoryLabel: 'Income',
          status: EligibilityMatchStatus.likely,
          reason:
              'Usually issued in the state where you hold permanent residency.',
        ),
      );
    }

    // 5. Domicile Certificate
    results.add(
      EligibilityResultItem(
        directoryFormId: 'dir_domicile',
        title: 'Domicile Certificate',
        categoryLabel: 'Residence',
        status: input.isLocalResident
            ? EligibilityMatchStatus.eligible
            : EligibilityMatchStatus.notMatched,
        reason: input.isLocalResident
            ? 'Long-term local residency generally satisfies state domicile rules.'
            : 'Most states require continuous local residence (typically 3–5+ years).',
      ),
    );

    // 6. Health Insurance Enrollment
    if (incomeLakhs <= 2.5 ||
        input.age >= 60 ||
        (input.residenceType == ResidenceType.rural && incomeLakhs <= 5.0)) {
      results.add(
        EligibilityResultItem(
          directoryFormId: 'dir_health_scheme',
          title: 'Health Insurance Enrollment',
          categoryLabel: 'Government Schemes',
          status: EligibilityMatchStatus.eligible,
          reason: input.age >= 60
              ? 'Senior citizens (60+) qualify for priority health coverage checks.'
              : 'Matches ${input.residenceType.displayName.toLowerCase()} residence and income bracket.',
        ),
      );
    } else if (incomeLakhs <= 5.0) {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_health_scheme',
          title: 'Health Insurance Enrollment',
          categoryLabel: 'Government Schemes',
          status: EligibilityMatchStatus.likely,
          reason:
              'Check state-specific family health card eligibility on the official portal.',
        ),
      );
    } else {
      results.add(
        const EligibilityResultItem(
          directoryFormId: 'dir_health_scheme',
          title: 'Health Insurance Enrollment',
          categoryLabel: 'Government Schemes',
          status: EligibilityMatchStatus.notMatched,
          reason:
              'Public subsidized schemes usually target lower income groups or seniors.',
        ),
      );
    }

    // Sort Eligible -> Likely -> Not Matched
    results.sort((a, b) => a.status.index.compareTo(b.status.index));
    return results;
  }
}
