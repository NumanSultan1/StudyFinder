class ChatMessage {
  final String id;
  final String chatId;
  final String text;
  final String sender; // 'me' or 'other'
  final String time;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.text,
    required this.sender,
    required this.time,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime parsedTime = DateTime.now();
    if (map['timestamp'] != null) {
      if (map['timestamp'] is int) {
        parsedTime = DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int);
      } else {
        try {
          parsedTime = (map['timestamp'] as dynamic).toDate();
        } catch (_) {
          try {
            parsedTime = DateTime.parse(map['timestamp'].toString());
          } catch (__) {
            parsedTime = DateTime.now();
          }
        }
      }
    }
    
    return ChatMessage(
      id: docId ?? map['id'] as String? ?? '',
      chatId: map['chatId'] as String? ?? '1', // default to Sarah Johnson (chat '1') for compatibility
      text: map['text'] as String? ?? '',
      sender: map['sender'] as String? ?? 'other',
      time: map['time'] as String? ?? '',
      timestamp: parsedTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'text': text,
      'sender': sender,
      'time': time,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
