import '../core/constants/app_constants.dart';
import '../models/chat_message_model.dart';
import 'api_service.dart';

class ChatReply {
  final String text;
  final bool isMock;
  const ChatReply(this.text, {this.isMock = false});
}

class ChatbotService {
  ChatbotService(this._api);
  final ApiService _api;

  /// Request: { message, history: [{role, content}], context: {...} }
  /// Response: { reply: string }
  Future<ChatReply> send({
    required String message,
    required List<ChatMessage> history,
    required Map<String, dynamic> context,
  }) async {
    if (AppConfig.useMockBackend) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      return const ChatReply(
        'Mock mode: this is a placeholder, not a response from the MindUp LLM. '
        'Connect the FastAPI chat endpoint to chat for real.',
        isMock: true,
      );
    }
    final data = await _api.postJson(Endpoints.chat, {
      'message': message,
      'history': history.where((m) => !m.isError).map((m) => m.toJson()).toList(),
      'context': context,
    });
    if (data is Map<String, dynamic>) {
      final reply = data['reply'];
      if (reply is String && reply.trim().isNotEmpty) return ChatReply(reply);
    }
    throw const ApiException('The chatbot returned an unexpected response.');
  }
}
