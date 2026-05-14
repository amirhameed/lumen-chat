import '../entities/message.dart';
import '../repositories/chat_repository.dart';

/// Single, intention-revealing application action.
///
/// Use cases are the business rules of the application. Each one represents
/// one thing a user can do. They orchestrate domain entities and repositories
/// without knowing anything about UI, frameworks, or transport.
class StreamMessageUseCase {
  final ChatRepository _repository;

  StreamMessageUseCase(this._repository);

  Stream<MessageChunk> call(StreamMessageParams params) {
    if (params.apiKey.trim().isEmpty) {
      return Stream.value(MessageChunk.failed('Missing API key. Open Settings and paste your Gemini API key.'));
    }
    if (params.conversation.isEmpty) {
      return Stream.value(MessageChunk.failed('Conversation is empty.'));
    }
    return _repository.streamCompletion(
      conversation: params.conversation,
      apiKey: params.apiKey,
      model: params.model,
      systemPrompt: params.systemPrompt,
    );
  }
}

class StreamMessageParams {
  final List<Message> conversation;
  final String apiKey;
  final String model;
  final String? systemPrompt;

  const StreamMessageParams({
    required this.conversation,
    required this.apiKey,
    required this.model,
    this.systemPrompt,
  });
}
