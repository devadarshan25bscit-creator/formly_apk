/// Domain entity representing the active signed-in or guest user.
class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.isGuest,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final bool isGuest;
  final DateTime createdAt;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return isGuest ? 'G' : 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'isGuest': isGuest,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthUserEntity.fromJson(Map<String, dynamic> json) {
    return AuthUserEntity(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      isGuest: json['isGuest'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
