import 'package:flutter/foundation.dart';

import '../../domain/entities/form_submission_entity.dart';
import '../../domain/entities/form_template_entity.dart';
import '../../domain/usecases/clear_submissions.dart';
import '../../domain/usecases/delete_submission.dart';
import '../../domain/usecases/get_form_templates.dart';
import '../../domain/usecases/get_submissions.dart';
import '../../domain/usecases/save_submission.dart';

/// Coordinates templates, saved submissions, filters, and statistics.
class HomeController extends ChangeNotifier {
  HomeController({
    required this._getFormTemplates,
    required this._getSubmissions,
    required this._saveSubmission,
    required this._deleteSubmission,
    required this._clearSubmissions,
  });

  final GetFormTemplates _getFormTemplates;
  final GetSubmissions _getSubmissions;
  final SaveSubmission _saveSubmission;
  final DeleteSubmission _deleteSubmission;
  final ClearSubmissions _clearSubmissions;

  List<FormTemplateEntity> _templates = const [];
  List<FormSubmissionEntity> _submissions = const [];
  bool _isLoading = false;
  String? _errorMessage;

  FormCategory? _exploreFilter;
  FormCategory? _historyFilter;
  String _historyQuery = '';

  List<FormTemplateEntity> get templates => _templates;
  List<FormSubmissionEntity> get submissions => _submissions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  FormCategory? get exploreFilter => _exploreFilter;
  FormCategory? get historyFilter => _historyFilter;
  String get historyQuery => _historyQuery;

  List<FormTemplateEntity> get filteredTemplates {
    if (_exploreFilter == null) return _templates;
    return _templates.where((t) => t.category == _exploreFilter).toList();
  }

  List<FormSubmissionEntity> get filteredSubmissions {
    final query = _historyQuery.trim().toLowerCase();
    return _submissions.where((submission) {
      final matchesCategory =
          _historyFilter == null || submission.category == _historyFilter;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;
      return submission.templateTitle.toLowerCase().contains(query) ||
          submission.previewText.toLowerCase().contains(query) ||
          submission.category.displayName.toLowerCase().contains(query);
    }).toList();
  }

  int countForCategory(FormCategory category) =>
      _submissions.where((s) => s.category == category).length;

  FormTemplateEntity? findTemplateById(String id) {
    for (final template in _templates) {
      if (template.id == id) return template;
    }
    return null;
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _getFormTemplates(),
        _getSubmissions(),
      ]);
      _templates = results[0] as List<FormTemplateEntity>;
      _submissions = results[1] as List<FormSubmissionEntity>;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshSubmissions() async {
    try {
      _submissions = await _getSubmissions();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = error.toString();
    }
    notifyListeners();
  }

  void setExploreFilter(FormCategory? category) {
    if (_exploreFilter == category) return;
    _exploreFilter = category;
    notifyListeners();
  }

  void setHistoryFilter(FormCategory? category) {
    if (_historyFilter == category) return;
    _historyFilter = category;
    notifyListeners();
  }

  void setHistoryQuery(String query) {
    if (_historyQuery == query) return;
    _historyQuery = query;
    notifyListeners();
  }

  Future<void> addSubmission(FormSubmissionEntity submission) async {
    await _saveSubmission(submission);
    await refreshSubmissions();
  }

  Future<void> removeSubmission(String id) async {
    await _deleteSubmission(id);
    await refreshSubmissions();
  }

  Future<void> clearAllSubmissions() async {
    await _clearSubmissions();
    await refreshSubmissions();
  }
}
