class ChatThread {
  final String id;
  final String userAName;
  final String userBName;
  final List<ChatMessage> messages;

  const ChatThread({
    required this.id,
    required this.userAName,
    required this.userBName,
    required this.messages,
  });
}

class ChatMessage {
  final String id;
  final String senderName;
  final String content;
  final DateTime sentAt;

  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.content,
    required this.sentAt,
  });
}


