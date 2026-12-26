/// Single FAQ entry displayed inside the searchable Help Centre.
class FaqItemEntity {
  const FaqItemEntity({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final String category;
  final String question;
  final String answer;
}

/// Kind of ticket submitted through Contact Support, Feedback, or Report Info.
enum HelpTicketType {
  support,
  feedback,
  reportInfo,
}

extension HelpTicketTypeLabel on HelpTicketType {
  String get displayName => switch (this) {
        HelpTicketType.support => 'Support Request',
        HelpTicketType.feedback => 'Feedback',
        HelpTicketType.reportInfo => 'Info Report',
      };
}

/// Persisted record of a user's support message, feedback, or info report.
class HelpTicketEntity {
  const HelpTicketEntity({
    required this.id,
    required this.type,
    required this.subject,
    required this.message,
    required this.createdAt,
    this.tag,
    this.rating,
  });

  final String id;
  final HelpTicketType type;
  final String subject;
  final String message;
  final DateTime createdAt;
  final String? tag;
  final int? rating;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'subject': subject,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        if (tag != null) 'tag': tag,
        if (rating != null) 'rating': rating,
      };

  factory HelpTicketEntity.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'support';
    final type = HelpTicketType.values.firstWhere(
      (item) => item.name == typeName,
      orElse: () => HelpTicketType.support,
    );
    return HelpTicketEntity(
      id: json['id'] as String,
      type: type,
      subject: json['subject'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      tag: json['tag'] as String?,
      rating: (json['rating'] as num?)?.toInt(),
    );
  }
}
