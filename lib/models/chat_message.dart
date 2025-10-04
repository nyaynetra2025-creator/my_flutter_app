class ChatMessage {
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final bool isError;
  final bool isFile;
  final bool isLoading;

  ChatMessage({
    required this.text,
    required this.isBot,
    required this.timestamp,
    this.isError = false,
    this.isFile = false,
    this.isLoading = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isBot': isBot,
      'timestamp': timestamp,
      'isError': isError,
      'isFile': isFile,
      'isLoading': isLoading,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'] ?? '',
      isBot: map['isBot'] ?? false,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'].toString())
          : DateTime.now(),
      isError: map['isError'] ?? false,
      isFile: map['isFile'] ?? false,
      isLoading: map['isLoading'] ?? false,
    );
  }

  @override
  String toString() {
    return 'ChatMessage(text: $text, isBot: $isBot, timestamp: $timestamp, isError: $isError, isFile: $isFile, isLoading: $isLoading)';
  }
}
