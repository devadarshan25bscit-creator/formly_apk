import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/datasources/directory_form_seed.dart';
import '../../data/datasources/verified_announcements_seed.dart';
import '../../domain/entities/notification_entity.dart';
import 'document_checklist_controller.dart';
import 'saved_guides_controller.dart';

/// Manages read/dismissed notifications, reminder preferences, and user-created reminders.
class NotificationsController extends ChangeNotifier {
  NotificationsController({this._prefs});

  final SharedPreferences? _prefs;

  final Set<String> _readIds = {};
  final Set<String> _dismissedIds = {};
  final List<CustomReminderEntity> _customReminders = [];

  bool _checklistAlertsEnabled = true;
  bool _savedGuideAlertsEnabled = true;
  bool _announcementsEnabled = true;

  bool get checklistAlertsEnabled => _checklistAlertsEnabled;
  bool get savedGuideAlertsEnabled => _savedGuideAlertsEnabled;
  bool get announcementsEnabled => _announcementsEnabled;

  List<CustomReminderEntity> get customReminders =>
      List.unmodifiable(_customReminders);

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.notificationsStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _readIds
        ..clear()
        ..addAll(
          (decoded['readIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString()),
        );
      _dismissedIds
        ..clear()
        ..addAll(
          (decoded['dismissedIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString()),
        );
      _customReminders
        ..clear()
        ..addAll(
          (decoded['reminders'] as List<dynamic>? ?? const []).map(
            (e) => CustomReminderEntity.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          ),
        );
      _checklistAlertsEnabled = decoded['checklistAlerts'] as bool? ?? true;
      _savedGuideAlertsEnabled = decoded['savedAlerts'] as bool? ?? true;
      _announcementsEnabled = decoded['announcements'] as bool? ?? true;
    } catch (_) {
      // Keep clean defaults if storage payload is malformed.
    }
    notifyListeners();
  }

  /// Dynamically builds the live notification & reminder feed.
  List<AppNotificationEntity> buildFeed({
    required DocumentChecklistController checklistController,
    required SavedGuidesController savedGuidesController,
  }) {
    final items = <AppNotificationEntity>[];

    // 1. User-created custom reminders
    for (final reminder in _customReminders) {
      if (reminder.isDone) continue;
      final id = 'rem_${reminder.id}';
      if (_dismissedIds.contains(id)) continue;
      items.add(
        AppNotificationEntity(
          id: id,
          type: NotificationType.customReminder,
          title: reminder.title,
          body: reminder.note.isEmpty
              ? 'Personal reminder scheduled for ${DateFormatter.formatDate(reminder.dueDate)}.'
              : reminder.note,
          timestampLabel: 'Due ${DateFormatter.formatDate(reminder.dueDate)}',
          isRead: _readIds.contains(id),
        ),
      );
    }

    // 2. Incomplete document checklist alerts
    if (_checklistAlertsEnabled) {
      for (final form in DirectoryFormSeed.forms) {
        final total = form.requiredDocuments.length;
        final done = checklistController.checkedCount(form.id, total);
        if (done > 0 && done < total) {
          final remaining = total - done;
          final id = 'chk_${form.id}_${done}_$total';
          if (_dismissedIds.contains(id)) continue;
          items.add(
            AppNotificationEntity(
              id: id,
              type: NotificationType.checklist,
              title: 'Incomplete Checklist: ${form.title}',
              body:
                  '$done of $total documents ready — check off $remaining remaining item${remaining == 1 ? '' : 's'}.',
              timestampLabel: 'Action needed',
              isRead: _readIds.contains(id),
              linkedFormId: form.id,
            ),
          );
        }
      }
    }

    // 3. Saved guides reminders
    if (_savedGuideAlertsEnabled) {
      for (final formId in savedGuidesController.savedFormIds) {
        final form = DirectoryFormSeed.forms
            .where((f) => f.id == formId)
            .firstOrNull;
        if (form == null) continue;
        final collection = savedGuidesController.collectionFor(formId);
        if (collection == 'Completed') continue;

        final id = 'sav_$formId';
        if (_dismissedIds.contains(id)) continue;
        items.add(
          AppNotificationEntity(
            id: id,
            type: NotificationType.savedGuide,
            title: 'Saved Guide Reminder: ${form.title}',
            body:
                'Still filed in "$collection". Open anytime to review requirements or continue preparing.',
            timestampLabel: collection,
            isRead: _readIds.contains(id),
            linkedFormId: form.id,
          ),
        );
      }
    }

    // 4. Verified announcements
    if (_announcementsEnabled) {
      for (final announcement in VerifiedAnnouncementsSeed.announcements) {
        if (_dismissedIds.contains(announcement.id)) continue;
        items.add(
          AppNotificationEntity(
            id: announcement.id,
            type: announcement.type,
            title: announcement.title,
            body: announcement.body,
            timestampLabel: announcement.timestampLabel,
            isVerified: true,
            isRead: _readIds.contains(announcement.id),
            linkedFormId: announcement.linkedFormId,
          ),
        );
      }
    }

    return items;
  }

  int unreadCount({
    required DocumentChecklistController checklistController,
    required SavedGuidesController savedGuidesController,
  }) {
    return buildFeed(
      checklistController: checklistController,
      savedGuidesController: savedGuidesController,
    ).where((item) => !item.isRead).length;
  }

  Future<void> markRead(String id) async {
    if (_readIds.add(id)) {
      notifyListeners();
      await _save();
    }
  }

  Future<void> markAllRead(Iterable<String> ids) async {
    var changed = false;
    for (final id in ids) {
      if (_readIds.add(id)) changed = true;
    }
    if (changed) {
      notifyListeners();
      await _save();
    }
  }

  Future<void> dismiss(String id) async {
    if (_dismissedIds.add(id)) {
      _readIds.add(id);
      notifyListeners();
      await _save();
    }
  }

  Future<void> addReminder({
    required String title,
    required String note,
    required DateTime dueDate,
  }) async {
    final cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty) return;

    final reminder = CustomReminderEntity(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: cleanedTitle,
      note: note.trim(),
      dueDate: dueDate,
    );
    _customReminders.insert(0, reminder);
    notifyListeners();
    await _save();
  }

  Future<void> setChecklistAlertsEnabled(bool value) async {
    if (_checklistAlertsEnabled == value) return;
    _checklistAlertsEnabled = value;
    notifyListeners();
    await _save();
  }

  Future<void> setSavedGuideAlertsEnabled(bool value) async {
    if (_savedGuideAlertsEnabled == value) return;
    _savedGuideAlertsEnabled = value;
    notifyListeners();
    await _save();
  }

  Future<void> setAnnouncementsEnabled(bool value) async {
    if (_announcementsEnabled == value) return;
    _announcementsEnabled = value;
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await _instance;
    final payload = {
      'readIds': _readIds.toList(),
      'dismissedIds': _dismissedIds.toList(),
      'reminders': _customReminders.map((r) => r.toJson()).toList(),
      'checklistAlerts': _checklistAlertsEnabled,
      'savedAlerts': _savedGuideAlertsEnabled,
      'announcements': _announcementsEnabled,
    };
    await prefs.setString(
      AppConstants.notificationsStorageKey,
      jsonEncode(payload),
    );
  }
}
