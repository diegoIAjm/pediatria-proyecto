class Message {
  final int? id;
  final String role;
  final String content;
  Message({this.id, required this.role, required this.content});
  Map<String, dynamic> toMap() {
    return {'id': id, 'role': role, 'content': content};
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(id: map['id'], role: map['role'], content: map['content']);
  }
}
