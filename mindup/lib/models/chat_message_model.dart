enum ChatRole { user, assistant }

class ChatMessage {
  final ChatRole role;
  final String text;
  final DateTime time;
  final bool isError;
  final bool isMock;

  ChatMessage({
    required this.role,
    required this.text,
    this.isError = false,
    this.isMock = false,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'role': role == ChatRole.user ? 'user' : 'assistant',
        'content': text,
      };
}
