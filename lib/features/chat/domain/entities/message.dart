/// Message — pure domain entity.
///
/// This class lives in the domain layer and has zero dependencies on Flutter,
/// HTTP libraries, or any external SDK. That is the entire point of clean
/// architecture: the inner core defines the rules; outer layers adapt.
library;

enum MessageRole { user, assistant, system }

class Message {
  final String id;
  final String content;
  final MessageRole role;
  final DateTime timestamp;

  /// True while the message is still being streamed from the model.
  final bool isStreaming;

  /// Non-null when the streamed message failed mid-flight.
  final String? error;

  const Message({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
    this.isStreaming = false,
    this.error,
  });

  Message copyWith({
    String? id,
    String? content,
    MessageRole? role,
    DateTime? timestamp,
    bool? isStreaming,
    String? error,
  }) {
    return Message(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      error: error,
    );
  }

  /// Append a streamed text delta to an existing message.
  Message appendDelta(String delta) =>
      copyWith(content: content + delta, isStreaming: true);

  /// Mark the message as fully received.
  Message complete() => copyWith(isStreaming: false);

  /// Mark the message as failed.
  Message fail(String reason) =>
      copyWith(isStreaming: false, error: reason);

  bool get isUser => role == MessageRole.user;
  bool get isAssistant => role == MessageRole.assistant;
  bool get hasError => error != null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Message &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
