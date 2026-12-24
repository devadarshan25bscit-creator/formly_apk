import 'package:flutter/material.dart';

/// Difficulty label for completing a directory form.
enum FormDifficulty {
  easy,
  standard,
  detailed,
}

extension FormDifficultyLabel on FormDifficulty {
  String get displayName => switch (this) {
        FormDifficulty.easy => 'Easy',
        FormDifficulty.standard => 'Standard',
        FormDifficulty.detailed => 'Detailed',
      };
}

/// Official reference or application portal link for a directory form.
class OfficialLinkEntity {
  const OfficialLinkEntity({
    required this.label,
    required this.url,
    this.note,
  });

  final String label;
  final String url;
  final String? note;
}

/// Domain entity representing an entry in the searchable Form Directory.
class DirectoryFormEntity {
  const DirectoryFormEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.categoryLabel,
    required this.icon,
    required this.accentColor,
    required this.estimatedMinutes,
    required this.difficulty,
    required this.popularityScore,
    required this.stepCount,
    required this.requiredDocuments,
    required this.linkedTemplateId,
    required this.purpose,
    required this.eligibility,
    required this.feeAmount,
    required this.feeNote,
    required this.processingTime,
    required this.instructions,
    required this.officialLinks,
    this.tags = const [],
  });

  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String categoryLabel;
  final IconData icon;
  final Color accentColor;
  final int estimatedMinutes;
  final FormDifficulty difficulty;
  final int popularityScore;
  final int stepCount;
  final List<String> requiredDocuments;
  final String linkedTemplateId;
  final String purpose;
  final List<String> eligibility;
  final String feeAmount;
  final String feeNote;
  final String processingTime;
  final List<String> instructions;
  final List<OfficialLinkEntity> officialLinks;
  final List<String> tags;

  bool get isPopular => popularityScore >= 90;
}
