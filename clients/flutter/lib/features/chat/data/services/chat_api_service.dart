import '../../../../core/network/nez_api_client.dart';
import '../models/chat_request.dart';
import '../models/chat_response.dart';

abstract interface class ChatService {
  Future<bool> checkConnection();

  Future<ChatResponse> sendMessage(String message);
}

class ChatApiService implements ChatService {
  const ChatApiService(this._client);

  final NezApiClient _client;

  @override
  Future<bool> checkConnection() async {
    final result = await _client.get('/health');
    return result['status'] == 'ok';
  }

  @override
  Future<ChatResponse> sendMessage(String message) async {
    final request = ChatRequest(message: message);

    final result = await _client.post('/api/v1/chat', request.toJson());

    return ChatResponse.fromJson(result);
  }
}
