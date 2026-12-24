import '../entities/form_template_entity.dart';

/// Repository contract for fetching available multi-step form templates.
abstract interface class FormTemplateRepository {
  Future<List<FormTemplateEntity>> getTemplates();
  Future<FormTemplateEntity?> getTemplateById(String id);
}
