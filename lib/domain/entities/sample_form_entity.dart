import 'package:flutter/material.dart';

/// Domain entity describing one annotated field inside a sample application form.
class SampleFieldEntity {
  const SampleFieldEntity({
    required this.label,
    required this.sampleValue,
    required this.explanation,
    required this.correctExample,
    required this.commonMistake,
    this.isRequired = true,
  });

  final String label;
  final String sampleValue;
  final String explanation;
  final String correctExample;
  final String commonMistake;
  final bool isRequired;
}

/// Domain entity representing a complete annotated sample application form.
class SampleFormEntity {
  const SampleFormEntity({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.summary,
    required this.icon,
    required this.accentColor,
    required this.linkedDirectoryFormId,
    required this.fields,
  });

  final String id;
  final String title;
  final String categoryLabel;
  final String summary;
  final IconData icon;
  final Color accentColor;
  final String linkedDirectoryFormId;
  final List<SampleFieldEntity> fields;

  int get fieldCount => fields.length;
}
