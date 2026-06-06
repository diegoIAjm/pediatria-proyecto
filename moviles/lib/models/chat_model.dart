class ChatMessageModel {
  final int id;
  final String role;
  final String content;
  final String createdAt;

  ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'],
      role: json['role'],
      content: json['content'],
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}