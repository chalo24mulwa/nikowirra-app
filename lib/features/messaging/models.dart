class MessageThread {
  final String recipientId;
  final String jobTitle;
  final String otherParty;
  final String? lastMessage;
  final DateTime lastMessageAt;
  final int unread;

  MessageThread({
    required this.recipientId,
    required this.jobTitle,
    required this.otherParty,
    this.lastMessage,
    required this.lastMessageAt,
    required this.unread,
  });

  factory MessageThread.fromJson(Map<String, dynamic> json) => MessageThread(
        recipientId: json['recipientId'] as String,
        jobTitle: json['jobTitle'] as String,
        otherParty: json['otherParty'] as String,
        lastMessage: json['lastMessage'] as String?,
        lastMessageAt: DateTime.parse(json['lastMessageAt'] as String),
        unread: json['unread'] as int,
      );
}

class ChatMessage {
  final String id;
  final String senderId;
  final String body;
  final DateTime createdAt;

  ChatMessage({required this.id, required this.senderId, required this.body, required this.createdAt});

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        senderId: json['senderId'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
