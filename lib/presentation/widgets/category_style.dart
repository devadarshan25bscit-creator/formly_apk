import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/form_template_entity.dart';

/// Maps each [FormCategory] to its Material icon and navy-harmonized accent.
class CategoryStyle {
  CategoryStyle._();

  static Color colorFor(FormCategory category) => switch (category) {
        FormCategory.profile => AppColors.profileAccent,
        FormCategory.feedback => AppColors.feedbackAccent,
        FormCategory.survey => AppColors.surveyAccent,
      };

  static IconData iconFor(FormCategory category) => switch (category) {
        FormCategory.profile => Icons.person_outline_rounded,
        FormCategory.feedback => Icons.rate_review_outlined,
        FormCategory.survey => Icons.poll_outlined,
      };
}
