import 'package:farmabook/core/network/api_client.dart';
import 'package:farmabook/core/network/json_enum.dart';

import '../models/answer.dart';

/// Questions about the farmer's own records. Errors are thrown as ApiException.
class AssistantService {
  const AssistantService(
      // The AI needs about a minute when it was not used for a while
      {this.api = const ApiClient(timeout: Duration(seconds: 110))});

  final ApiClient api;

  /// False when only topics can be asked. Also wakes up the AI.
  Future<bool> isReady() async =>
      (await api.get('/ai/status'))['ready'] == true;

  Future<Answer> ask(String question) async =>
      Answer.fromJson(await api.post('/ai/chat', body: {'question': question}));

  Future<Answer> askTopic(Topic topic) async =>
      Answer.fromJson(await api.post('/ai/chat', body: {'topic': topic.json}));
}
