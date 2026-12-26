/// Categories of notifications and reminders surfaced in Formly.
enum NotificationType {
  checklist,
  savedGuide,
  announcement,
  customReminder,
}

extension NotificationTypeLabel on NotificationType {
  String get displayName => switch (this) {
        NotificationType.checklist => 'Checklist',
        NotificationType.savedGuide => 'Saved Guide',
        NotificationType.announcement => 'Verified',
        NotificationType.customReminder => 'Reminder',
      };
}

/// Unified notification item rendered inside the Notifications & Reminders feed.
class AppNotificationEntity {
  const AppNotificationEntity({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestampLabel,
    this.isVerified = false,
    this.isRead = false,
    this.linkedFormId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final String timestampLabel;
  final bool isVerified;
  final bool isRead;
  final String? linkedFormId;
}

/// User-created local reminder stored persistently via SharedPreferences.
class CustomReminderEntity {
  const CustomReminderEntity({
    required this.id,
    required this.title,
    required this.note,
    required this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String note;
  final DateTime dueDate;
  final bool isDone;

  CustomReminderEntity copyWith({bool? isDone}) => CustomReminderEntity(
        id: id,
        title: title,
        note: note,
        dueDate: dueDate,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'dueDate': dueDate.toIso8601String(),
        'isDone': isDone,
      };

  factory CustomReminderEntity.fromJson(Map<String, dynamic> json) {
    return CustomReminderEntity(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String? ?? '',
      dueDate: DateTime.parse(json['dueDate'] as String),
      isDone: json['isDone'] as bool? ?? false,
    );
  }
}
