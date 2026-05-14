import '../entities/message.dart';

/// Contract that any chat data source must satisfy.
///
/// The domain layer declares *what* it needs. The data layer (Gemini API,
/// mock, local LLM, anything) decides *how* to fulfil that need.
///
/// Why a Stream of [MessageChunk] rather than [String]? Streaming responses
/// produce text deltas, but eventually the stream completes (or errors).
/// A typed chunk lets us model both in one channel.
abstract class ChatRepository {
  /// Streams the assistant's response for the given conversation.
  ///
  /// Yields one [MessageChunk] per token/delta from the model, plus a final
  /// [MessageChunk] with [MessageChunk.isFinal] set to true when complete.
  Stream<MessageChunk> streamCompletion({
    required List<Message> conversation,
    required String apiKey,
    required String model,
    String? systemPrompt,
  });
}

/// A single piece of a streamed response — either a text delta or a marker.
class MessageChunk {
  final String text;
  final bool isFinal;
  final String? error;

  const MessageChunk._({
    required this.text,
    this.isFinal = false,
    this.error,
  });

  factory MessageChunk.delta(String text) => MessageChunk._(text: text);
  factory MessageChunk.finished() =>
      const MessageChunk._(text: '', isFinal: true);
  factory MessageChunk.failed(String reason) =>
      MessageChunk._(text: '', isFinal: true, error: reason);

  bool get isError => error != null;
}
