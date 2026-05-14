import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/gemini_api_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/stream_message_usecase.dart';
import '../../../settings/presentation/providers/settings_providers.dart';

// ── Dependency wiring ───────────────────────────────────────────────────

final _geminiDataSourceProvider = Provider<GeminiApiDataSource>((ref) {
  final ds = GeminiApiDataSource();
  ref.onDispose(ds.dispose);
  return ds;
});

final _chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepositoryImpl(ref.read(_geminiDataSourceProvider)),
);

final streamMessageUseCaseProvider = Provider<StreamMessageUseCase>(
  (ref) => StreamMessageUseCase(ref.read(_chatRepositoryProvider)),
);

// ── Chat state ──────────────────────────────────────────────────────────

class ChatState {
  final List<Message> messages;
  final bool isGenerating;

  const ChatState({this.messages = const [], this.isGenerating = false});

  ChatState copyWith({List<Message>? messages, bool? isGenerating}) =>
      ChatState(
        messages: messages ?? this.messages,
        isGenerating: isGenerating ?? this.isGenerating,
      );
}

final chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);

class ChatController extends Notifier<ChatState> {
  final _uuid = const Uuid();
  StreamSubscription<MessageChunk>? _activeStream;

  @override
  ChatState build() {
    ref.onDispose(() => _activeStream?.cancel());
    return const ChatState();
  }

  /// Send a user message and stream the assistant's reply.
  Future<void> send(String text) async {
    if (text.trim().isEmpty || state.isGenerating) return;

    final apiKey = ref.read(apiKeyProvider).valueOrNull ?? '';
    final model = ref.read(selectedModelProvider);
    final systemPrompt = ref.read(systemPromptProvider);

    final userMsg = Message(
      id: _uuid.v4(),
      content: text.trim(),
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );

    final assistantMsg = Message(
      id: _uuid.v4(),
      content: '',
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg, assistantMsg],
      isGenerating: true,
    );

    final useCase = ref.read(streamMessageUseCaseProvider);
    final stream = useCase(StreamMessageParams(
      conversation: [...state.messages.where((m) => m.id != assistantMsg.id)],
      apiKey: apiKey,
      model: model,
      systemPrompt: systemPrompt.isEmpty ? null : systemPrompt,
    ));

    _activeStream?.cancel();
    _activeStream = stream.listen(
      (chunk) {
        if (chunk.isError) {
          _updateAssistant((m) => m.fail(chunk.error!));
          state = state.copyWith(isGenerating: false);
          return;
        }
        if (chunk.isFinal) {
          _updateAssistant((m) => m.complete());
          state = state.copyWith(isGenerating: false);
          return;
        }
        _updateAssistant((m) => m.appendDelta(chunk.text));
      },
      onError: (e) {
        _updateAssistant((m) => m.fail('Unexpected error: $e'));
        state = state.copyWith(isGenerating: false);
      },
      onDone: () {
        state = state.copyWith(isGenerating: false);
      },
    );
  }

  void stop() {
    _activeStream?.cancel();
    _updateAssistant((m) =>
        m.complete().copyWith(content: m.content + '\n\n_[stopped by user]_'));
    state = state.copyWith(isGenerating: false);
  }

  void clear() {
    _activeStream?.cancel();
    state = const ChatState();
  }

  /// Apply [update] to the trailing assistant message.
  void _updateAssistant(Message Function(Message current) update) {
    final messages = [...state.messages];
    final idx = messages.lastIndexWhere((m) => m.isAssistant);
    if (idx == -1) return;
    messages[idx] = update(messages[idx]);
    state = state.copyWith(messages: messages);
  }
}
