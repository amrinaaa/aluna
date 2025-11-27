class JournalCategory {
  final String id;
  final String name;
  final String? coverUrl;
  final String userId;
  final DateTime createdAt;

  JournalCategory({
    required this.id,
    required this.name,
    this.coverUrl,
    required this.userId,
    required this.createdAt,
  });

  factory JournalCategory.fromJson(Map<String, dynamic> json) {
    return JournalCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      coverUrl: json.containsKey('cover_url') ? json['cover_url'] as String? : null,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cover_url': coverUrl,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}