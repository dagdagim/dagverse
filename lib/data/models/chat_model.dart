// lib/data/models/chat_model.dart
class ChatMessage {
  final String id;
  final String content;
  final DateTime timestamp;
  final bool isUser;

  ChatMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.isUser,
  });
}

class ChatSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });
}
