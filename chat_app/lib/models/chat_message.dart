class ChatMessage {
  final String text;
  final String role; // "user" or "model"
  final DateTime timestamp;


  ChatMessage({
    required this.text,
    required this.role,
    required this.timestamp,
  });


  bool get isUserMessage => role == "user";


  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'role': role,
      'timestamp': timestamp,
    };
  }


  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'] ?? '',
      role: map['role'] ?? 'user',
      timestamp: (map['timestamp'] as dynamic).toDate(),
    );
  }
}
