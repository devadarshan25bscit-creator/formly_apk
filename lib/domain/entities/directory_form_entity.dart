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
  final List<String> tags;

  bool get isPopular => popularityScore >= 90;
}
