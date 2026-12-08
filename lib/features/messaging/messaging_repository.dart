import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// docs/api-contract.md for the exact request/response shapes.
class MessagingRepository {
  MessagingRepository._();
  static final instance = MessagingRepository._();

  Future<List<MessageThread>> threads() async {
    final res = await ApiClient.instance.dio.get('/api/messages');
    return (res.data['threads'] as List<dynamic>)
        .map((t) => MessageThread.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  Future<({String jobTitle, List<ChatMessage> messages})> conversation(String recipientId) async {
    final res = await ApiClient.instance.dio.get('/api/hiring-requests/recipients/$recipientId/messages');
    final messages = (res.data['messages'] as List<dynamic>)
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList();
    return (jobTitle: res.data['jobTitle'] as String, messages: messages);
  }

  Future<ChatMessage> send(String recipientId, String body) async {
    final res = await ApiClient.instance.dio.post(
      '/api/hiring-requests/recipients/$recipientId/messages',
      data: {'body': body},
    );
    return ChatMessage.fromJson(res.data['message'] as Map<String, dynamic>);
  }
}
