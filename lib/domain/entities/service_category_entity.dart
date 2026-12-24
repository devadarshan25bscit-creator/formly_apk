import 'package:flutter/material.dart';

/// Domain entity describing a Formly service category card on the dashboard.
class ServiceCategoryEntity {
  const ServiceCategoryEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.commonForms,
    required this.requiredDocuments,
    required this.linkedTemplateId,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<String> commonForms;
  final List<String> requiredDocuments;
  final String linkedTemplateId;

  int get formCount => commonForms.length;
}
