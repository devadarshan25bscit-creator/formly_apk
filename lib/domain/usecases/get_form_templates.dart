import '../entities/form_template_entity.dart';
import '../repositories/form_template_repository.dart';

/// Retrieves all available multi-step form templates.
class GetFormTemplates {
  const GetFormTemplates(this._repository);

  final FormTemplateRepository _repository;

  Future<List<FormTemplateEntity>> call() => _repository.getTemplates();
}
