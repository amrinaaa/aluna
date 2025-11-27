class Journal {
  final String id;
  final String userId;
  final String? categoryId;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  Journal({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Journal.fromJson(Map<String, dynamic> json) {
    return Journal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json.containsKey('category_id') ? json['category_id'] as String? : null,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['update_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'update_at': updatedAt.toIso8601String(),
    };
  }
}