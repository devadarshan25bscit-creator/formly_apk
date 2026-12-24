/// Annual family income brackets for preliminary eligibility checks.
enum IncomeBracket {
  below1L,
  from1LTo25L,
  from25LTo5L,
  from5LTo8L,
  above8L,
}

extension IncomeBracketLabel on IncomeBracket {
  String get displayName => switch (this) {
        IncomeBracket.below1L => 'Below ₹1L',
        IncomeBracket.from1LTo25L => '₹1L – ₹2.5L',
        IncomeBracket.from25LTo5L => '₹2.5L – ₹5L',
        IncomeBracket.from5LTo8L => '₹5L – ₹8L',
        IncomeBracket.above8L => 'Above ₹8L',
      };

  /// Approximate upper bound in lakhs used by preliminary checks.
  double get upperLakhs => switch (this) {
        IncomeBracket.below1L => 1.0,
        IncomeBracket.from1LTo25L => 2.5,
        IncomeBracket.from25LTo5L => 5.0,
        IncomeBracket.from5LTo8L => 8.0,
        IncomeBracket.above8L => 12.0,
      };
}

/// Residence area classification.
enum ResidenceType {
  urban,
  semiUrban,
  rural,
}

extension ResidenceTypeLabel on ResidenceType {
  String get displayName => switch (this) {
        ResidenceType.urban => 'Urban',
        ResidenceType.semiUrban => 'Semi-Urban',
        ResidenceType.rural => 'Rural',
      };
}

/// Simple answers gathered from the Eligibility Checker form.
class EligibilityInput {
  const EligibilityInput({
    required this.age,
    required this.incomeBracket,
    required this.residenceType,
    required this.isLocalResident,
    required this.isStudent,
  });

  final int age;
  final IncomeBracket incomeBracket;
  final ResidenceType residenceType;
  final bool isLocalResident;
  final bool isStudent;
}

/// Preliminary match classification for a form or scheme.
enum EligibilityMatchStatus {
  eligible,
  likely,
  notMatched,
}

extension EligibilityMatchStatusLabel on EligibilityMatchStatus {
  String get displayName => switch (this) {
        EligibilityMatchStatus.eligible => 'Eligible',
        EligibilityMatchStatus.likely => 'Check Criteria',
        EligibilityMatchStatus.notMatched => 'Not Matched',
      };
}

/// Evaluated preliminary eligibility result linked to a directory form.
class EligibilityResultItem {
  const EligibilityResultItem({
    required this.directoryFormId,
    required this.title,
    required this.categoryLabel,
    required this.status,
    required this.reason,
  });

  final String directoryFormId;
  final String title;
  final String categoryLabel;
  final EligibilityMatchStatus status;
  final String reason;
}
