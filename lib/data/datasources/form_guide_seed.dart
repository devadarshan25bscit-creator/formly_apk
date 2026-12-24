import '../../domain/entities/form_guide_entity.dart';
import '../../domain/entities/form_template_entity.dart';

/// Built-in offline-first preparation guides displayed on the dashboard.
class FormGuideSeed {
  FormGuideSeed._();

  static const List<FormGuideEntity> guides = [
    FormGuideEntity(
      id: 'guide_profile_prep',
      title: 'Preparing Your Profile Details',
      summary: 'Everything to keep handy before starting the Profile Setup wizard.',
      category: FormCategory.profile,
      readMinutes: 2,
      updatedLabel: 'Updated today',
      linkedTemplateId: 'profile_setup',
      checklist: [
        'Keep your preferred full name and active email address ready.',
        'Optional: phone number with country code for recovery.',
        'Choose your primary role, experience level, and core interests.',
        'Draft a crisp 1–2 sentence bio (max 200 characters).',
      ],
    ),
    FormGuideEntity(
      id: 'guide_feedback_tips',
      title: 'Writing Helpful Product Feedback',
      summary: 'Structure clear ratings and actionable suggestions in under 2 minutes.',
      category: FormCategory.feedback,
      readMinutes: 2,
      updatedLabel: '2 days ago',
      linkedTemplateId: 'product_feedback',
      checklist: [
        'Start with an honest 1–5 star rating for overall experience.',
        'Highlight specific features that worked well for your workflow.',
        'Select improvement areas so priorities stay focused.',
        'Leave your contact email blank if you prefer anonymous feedback.',
      ],
    ),
    FormGuideEntity(
      id: 'guide_survey_fast',
      title: 'Quick Checklist for Community Surveys',
      summary: 'How to move through demographics and usage habit steps effortlessly.',
      category: FormCategory.survey,
      readMinutes: 1,
      updatedLabel: '4 days ago',
      linkedTemplateId: 'community_survey',
      checklist: [
        'Pick your age group, city or region, and primary device.',
        'Use the slider to estimate average daily screen time.',
        'Select at least one primary goal before advancing.',
        'Use the Review step to double-check answers before submitting.',
      ],
    ),
  ];
}
