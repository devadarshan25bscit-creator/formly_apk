import '../../domain/entities/form_template_entity.dart';
import '../../domain/repositories/form_template_repository.dart';
import '../datasources/form_template_seed.dart';

/// Concrete implementation returning built-in offline form templates.
class FormTemplateRepositoryImpl implements FormTemplateRepository {
  const FormTemplateRepositoryImpl();

  @override
  Future<List<FormTemplateEntity>> getTemplates() async {
    return FormTemplateSeed.templates;
  }

  @override
  Future<FormTemplateEntity?> getTemplateById(String id) async {
    for (final template in FormTemplateSeed.templates) {
      if (template.id == id) return template;
    }
    return null;
  }
}
