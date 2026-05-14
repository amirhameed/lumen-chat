import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/gemini_api_datasource.dart';

/// Thin wrapper that adapts the Gemini data source to the domain contract.
///
/// In small apps this might look redundant — the datasource already
/// implements [ChatRepository]. But keeping a separate impl class leaves a
/// clean seam: tomorrow we can add caching, retry-with-backoff, fallback to
/// a different provider, or compose multiple sources without touching the
/// domain layer.
class ChatRepositoryImpl implements ChatRepository {
  final GeminiApiDataSource _remoteDataSource;

  ChatRepositoryImpl(this._remoteDataSource);

  @override
  Stream<MessageChunk> streamCompletion({
    required List<Message> conversation,
    required String apiKey,
    required String model,
    String? systemPrompt,
  }) {
    return _remoteDataSource.streamCompletion(
      conversation: conversation,
      apiKey: apiKey,
      model: model,
      systemPrompt: systemPrompt,
    );
  }
}
