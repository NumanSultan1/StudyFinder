class SessionCommand {
  final String id;
  final String action; // e.g., 'navigate', 'alert'
  final Map<String, dynamic> payload;
  final String status; // 'pending', 'processing', 'completed', 'failed'
  final DateTime timestamp;

  const SessionCommand({
    required this.id,
    required this.action,
    required this.payload,
    required this.status,
    required this.timestamp,
  });

  factory SessionCommand.fromMap(Map<String, dynamic> map, {String? docId}) {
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

    return SessionCommand(
      id: docId ?? map['id'] as String? ?? '',
      action: map['action'] as String? ?? '',
      payload: Map<String, dynamic>.from(map['payload'] as Map? ?? {}),
      status: map['status'] as String? ?? 'pending',
      timestamp: parsedTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'action': action,
      'payload': payload,
      'status': status,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
