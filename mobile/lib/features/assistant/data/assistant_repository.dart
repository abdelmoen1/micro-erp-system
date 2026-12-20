import '../../../core/api/api_client.dart';
import '../domain/assistant.dart';

/// GET /assistant, POST /assistant/messages, DELETE /assistant/conversations/{id} (2.0).
class AssistantRepository {
  AssistantRepository(this._api);

  final ApiClient _api;

  /// The assistant may call Gemini several times for one message (look up, then answer).
  static const _thinkingTime = Duration(seconds: 75);

  Future<AssistantStatus> status() async {
    final body = await _api.get('/assistant');
    return AssistantStatus.fromJson(Map<String, dynamic>.from(body['data'] as Map? ?? const {}));
  }

  /// [events] tell the assistant what became of the cards it proposed before.
  Future<AssistantReply> send(String message, {String? conversationId, List<Map<String, Object?>> events = const []}) async {
    final body = await _api.post(
      '/assistant/messages',
      body: {
        'message': message,
        'conversation_id': ?conversationId,
        if (events.isNotEmpty) 'events': events,
      },
      receiveTimeout: _thinkingTime,
    );
    return AssistantReply.fromJson(Map<String, dynamic>.from(body['data'] as Map));
  }

  Future<void> forget(String conversationId) => _api.delete('/assistant/conversations/$conversationId');
}
