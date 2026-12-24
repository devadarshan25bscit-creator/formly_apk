import '../../domain/entities/form_field_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../models/form_field_model.dart';
import '../models/form_step_model.dart';
import '../models/form_template_model.dart';

/// Built-in offline-first multi-step wizard definitions.
class FormTemplateSeed {
  FormTemplateSeed._();

  static const List<FormTemplateModel> templates = [
    FormTemplateModel(
      id: 'profile_setup',
      title: 'Profile Setup',
      subtitle: 'Build a complete member profile with role and preferences.',
      category: FormCategory.profile,
      estimatedMinutes: 3,
      steps: [
        FormStepModel(
          id: 'personal_info',
          title: 'Personal Info',
          description: 'Tell us how to identify and reach you.',
          fields: [
            FormFieldModel(
              id: 'full_name',
              label: 'Full Name',
              type: FormFieldType.text,
              hint: 'e.g. Jordan Patel',
              required: true,
              minLength: 2,
              maxLength: 60,
            ),
            FormFieldModel(
              id: 'email',
              label: 'Email Address',
              type: FormFieldType.email,
              hint: 'jordan@example.com',
              required: true,
            ),
            FormFieldModel(
              id: 'phone',
              label: 'Phone Number',
              type: FormFieldType.phone,
              hint: '+1 555 234 5678',
              helperText: 'Optional — used only for account recovery.',
            ),
            FormFieldModel(
              id: 'birth_date',
              label: 'Date of Birth',
              type: FormFieldType.date,
              hint: 'Select your date of birth',
            ),
          ],
        ),
        FormStepModel(
          id: 'role_background',
          title: 'Role & Experience',
          description: 'Share your background so we can tailor recommendations.',
          fields: [
            FormFieldModel(
              id: 'primary_role',
              label: 'Primary Role',
              type: FormFieldType.dropdown,
              hint: 'Choose your role',
              required: true,
              options: [
                'Student',
                'Software Developer',
                'Product Designer',
                'Project Manager',
                'Researcher',
                'Other',
              ],
            ),
            FormFieldModel(
              id: 'experience_level',
              label: 'Experience Level',
              type: FormFieldType.radio,
              required: true,
              options: ['Beginner', 'Intermediate', 'Senior', 'Lead'],
            ),
            FormFieldModel(
              id: 'years_experience',
              label: 'Years of Experience',
              type: FormFieldType.slider,
              minValue: 0,
              maxValue: 20,
              divisions: 20,
              unit: 'yrs',
              defaultValue: 2.0,
            ),
          ],
        ),
        FormStepModel(
          id: 'preferences',
          title: 'Preferences',
          description: 'Pick topics you care about and add a short bio.',
          fields: [
            FormFieldModel(
              id: 'interests',
              label: 'Areas of Interest',
              type: FormFieldType.checkboxGroup,
              required: true,
              minSelections: 1,
              helperText: 'Select at least one topic.',
              options: [
                'Mobile Development',
                'UI / UX Design',
                'Data & Analytics',
                'Cloud Architecture',
                'Product Strategy',
              ],
            ),
            FormFieldModel(
              id: 'short_bio',
              label: 'Short Bio',
              type: FormFieldType.multiline,
              hint: 'Write a quick introduction...',
              maxLength: 200,
              helperText: 'Optional (max 200 characters).',
            ),
            FormFieldModel(
              id: 'receive_updates',
              label: 'Receive product updates',
              type: FormFieldType.toggle,
              helperText: 'Get occasional release notes and tips.',
              defaultValue: true,
            ),
          ],
        ),
      ],
    ),
    FormTemplateModel(
      id: 'product_feedback',
      title: 'Product Feedback',
      subtitle: 'Rate your experience and share actionable improvements.',
      category: FormCategory.feedback,
      estimatedMinutes: 2,
      steps: [
        FormStepModel(
          id: 'experience_rating',
          title: 'Overall Experience',
          description: 'Help us understand how well the app works for you.',
          fields: [
            FormFieldModel(
              id: 'overall_rating',
              label: 'Overall Rating',
              type: FormFieldType.rating,
              required: true,
              helperText: 'Tap a star from 1 (poor) to 5 (excellent).',
            ),
            FormFieldModel(
              id: 'satisfaction',
              label: 'Satisfaction Level',
              type: FormFieldType.radio,
              required: true,
              options: [
                'Very Satisfied',
                'Satisfied',
                'Neutral',
                'Dissatisfied',
              ],
            ),
            FormFieldModel(
              id: 'top_feature',
              label: 'Most Used Feature',
              type: FormFieldType.dropdown,
              hint: 'Select a feature',
              options: [
                'Multi-Step Wizards',
                'Form Validation',
                'Submission History',
                'Dark Mode',
                'Offline Storage',
              ],
            ),
          ],
        ),
        FormStepModel(
          id: 'detailed_feedback',
          title: 'Suggestions',
          description: 'Tell us what stood out and what we should refine next.',
          fields: [
            FormFieldModel(
              id: 'highlights',
              label: 'What went well?',
              type: FormFieldType.multiline,
              hint: 'Share what you liked most...',
              required: true,
              minLength: 10,
              maxLength: 300,
            ),
            FormFieldModel(
              id: 'improvement_areas',
              label: 'Areas to Improve',
              type: FormFieldType.checkboxGroup,
              helperText: 'Pick any areas that need polish.',
              options: [
                'Speed & Performance',
                'Visual Layout',
                'Validation Messages',
                'Accessibility',
                'Export Options',
              ],
            ),
            FormFieldModel(
              id: 'would_recommend',
              label: 'Would you recommend Formly?',
              type: FormFieldType.toggle,
              helperText: 'Let us know if you would share it with a teammate.',
              defaultValue: true,
            ),
          ],
        ),
        FormStepModel(
          id: 'followup',
          title: 'Follow-up',
          description: 'Optional contact details if you would like a reply.',
          fields: [
            FormFieldModel(
              id: 'followup_email',
              label: 'Contact Email',
              type: FormFieldType.email,
              hint: 'you@example.com',
              helperText: 'Optional — leave blank to submit anonymously.',
            ),
            FormFieldModel(
              id: 'priority_score',
              label: 'Priority Score',
              type: FormFieldType.slider,
              minValue: 1,
              maxValue: 5,
              divisions: 4,
              unit: '/ 5',
              defaultValue: 3.0,
            ),
            FormFieldModel(
              id: 'extra_notes',
              label: 'Additional Notes',
              type: FormFieldType.multiline,
              hint: 'Anything else we should know?',
              maxLength: 250,
            ),
          ],
        ),
      ],
    ),
    FormTemplateModel(
      id: 'community_survey',
      title: 'Community Survey',
      subtitle: 'Quick multi-step pulse survey on habits and goals.',
      category: FormCategory.survey,
      estimatedMinutes: 2,
      steps: [
        FormStepModel(
          id: 'demographics',
          title: 'About You',
          description: 'Basic context to group survey responses accurately.',
          fields: [
            FormFieldModel(
              id: 'age_group',
              label: 'Age Group',
              type: FormFieldType.dropdown,
              hint: 'Select age range',
              required: true,
              options: ['18–24', '25–34', '35–44', '45–54', '55+'],
            ),
            FormFieldModel(
              id: 'region',
              label: 'City or Region',
              type: FormFieldType.text,
              hint: 'e.g. Bengaluru, London, Austin',
              required: true,
            ),
            FormFieldModel(
              id: 'primary_device',
              label: 'Primary Device',
              type: FormFieldType.radio,
              required: true,
              options: ['Android Phone', 'iPhone', 'Web Browser', 'Desktop App'],
            ),
          ],
        ),
        FormStepModel(
          id: 'usage_habits',
          title: 'Usage Habits',
          description: 'How frequently do you use digital forms and checklists?',
          fields: [
            FormFieldModel(
              id: 'usage_frequency',
              label: 'Usage Frequency',
              type: FormFieldType.radio,
              required: true,
              options: ['Daily', 'Weekly', 'Monthly', 'Rarely'],
            ),
            FormFieldModel(
              id: 'daily_hours',
              label: 'Daily Screen Time',
              type: FormFieldType.slider,
              minValue: 1,
              maxValue: 12,
              divisions: 11,
              unit: 'hrs',
              defaultValue: 4.0,
            ),
            FormFieldModel(
              id: 'top_goals',
              label: 'Primary Goals',
              type: FormFieldType.checkboxGroup,
              required: true,
              minSelections: 1,
              options: [
                'Save Time',
                'Reduce Errors',
                'Stay Organized',
                'Collect Insights',
                'Work Offline',
              ],
            ),
          ],
        ),
        FormStepModel(
          id: 'closing_thoughts',
          title: 'Closing Thoughts',
          description: 'Wrap up with your overall impression.',
          fields: [
            FormFieldModel(
              id: 'favorite_feature',
              label: 'Favorite Feature',
              type: FormFieldType.text,
              hint: 'Optional — what stands out?',
            ),
            FormFieldModel(
              id: 'share_rating',
              label: 'Likelihood to Share',
              type: FormFieldType.rating,
              required: true,
              helperText: 'Rate how likely you are to share this survey.',
            ),
            FormFieldModel(
              id: 'open_comments',
              label: 'Open Comments',
              type: FormFieldType.multiline,
              hint: 'Any suggestions for the community?',
              maxLength: 250,
            ),
          ],
        ),
      ],
    ),
  ];
}
