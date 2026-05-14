import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/app_constants.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/message_model.dart';

/// Talks to Google's Gemini API using Server-Sent Events (SSE).
///
/// Endpoint:
///   POST https://generativelanguage.googleapis.com/v1beta/models/{model}:streamGenerateContent?alt=sse
///   Header: x-goog-api-key: <your key>
///
/// SSE quirks worth knowing (same as any provider):
///   - The server sends events separated by blank lines.
///   - Each event has zero or more `field: value` lines.
///   - The `data:` field carries a JSON payload.
///   - Network chunks do NOT respect event boundaries — a single TCP packet
///     may contain half an event, or two and a half events. We buffer.
///
/// Gemini response shape — each event is a JSON object like:
///   {
///     "candidates": [{
///       "content": {"parts": [{"text": "Hello"}], "role": "model"},
///       "finishReason": "STOP"  // only on final event
///     }]
///   }
///
/// Reference:
///   https://ai.google.dev/gemini-api/docs/text-generation#stream
class GeminiApiDataSource implements ChatRepository {
  final http.Client _client;

  GeminiApiDataSource({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Stream<MessageChunk> streamCompletion({
    required List<Message> conversation,
    required String apiKey,
    required String model,
    String? systemPrompt,
  }) async* {
    final uri = Uri.parse(
      '${AppConstants.geminiApiBaseUrl}/models/$model:streamGenerateContent?alt=sse',
    );

    final request = http.Request('POST', uri)
      ..headers.addAll({
        'x-goog-api-key': apiKey,
        'content-type': 'application/json',
        'accept': 'text/event-stream',
      })
      ..body = jsonEncode(buildRequestBody(
        conversation: conversation,
        maxTokens: AppConstants.defaultMaxTokens,
        systemPrompt: systemPrompt,
      ));

    http.StreamedResponse response;
    try {
      response = await _client.send(request);
    } catch (e) {
      yield MessageChunk.failed('Network error: ${e.toString()}');
      return;
    }

    if (response.statusCode != 200) {
      final body = await response.stream.bytesToString();
      yield MessageChunk.failed(_mapErrorMessage(response.statusCode, body));
      return;
    }

    // Decode the streamed bytes as UTF-8 text, then process as SSE.
    final lineStream = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    final dataBuffer = StringBuffer();

    try {
      await for (final line in lineStream) {
        // Blank line = end of event. Process buffered data.
        if (line.isEmpty) {
          if (dataBuffer.isNotEmpty) {
            final chunk = _handleEvent(dataBuffer.toString());
            if (chunk != null) yield chunk;
          }
          dataBuffer.clear();
          continue;
        }

        if (line.startsWith(':')) continue; // SSE comment
        if (line.startsWith('data:')) {
          if (dataBuffer.isNotEmpty) dataBuffer.write('\n');
          dataBuffer.write(line.substring(5).trim());
        }
        // Gemini doesn't use named events, only `data:` lines.
      }
    } catch (e) {
      yield MessageChunk.failed('Stream interrupted: ${e.toString()}');
      return;
    }

    yield MessageChunk.finished();
  }

  /// Extract a chunk from one SSE event's JSON payload.
  MessageChunk? _handleEvent(String data) {
    if (data.isEmpty || data == '[DONE]') return null;

    Map<String, dynamic> json;
    try {
      json = jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }

    // Check for an error-shaped response embedded in the stream.
    if (json['error'] != null) {
      final err = json['error'] as Map<String, dynamic>;
      return MessageChunk.failed(err['message'] as String? ?? 'Unknown API error');
    }

    final candidates = json['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) return null;

    final candidate = candidates.first as Map<String, dynamic>;
    final content = candidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;

    String text = '';
    if (parts != null) {
      for (final part in parts) {
        final partMap = part as Map<String, dynamic>;
        final t = partMap['text'] as String?;
        if (t != null) text += t;
      }
    }

    final finishReason = candidate['finishReason'] as String?;

    if (text.isEmpty && finishReason == null) return null;

    if (text.isNotEmpty) return MessageChunk.delta(text);

    // text empty but finishReason present — let the outer loop emit finished()
    return null;
  }

  String _mapErrorMessage(int status, String body) {
    String? apiMessage;
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      apiMessage = (decoded['error'] as Map<String, dynamic>?)?['message'] as String?;
    } catch (_) {}

    final prefix = switch (status) {
      400 => 'Bad request',
      401 || 403 => 'Invalid API key or permission denied',
      404 => 'Model not found — check the model id in Settings',
      429 => 'Rate limit exceeded — free tier allows 10 req/min on Flash, 15/min on Flash-Lite',
      500 || 502 || 503 || 504 => 'Google server error — try again in a moment',
      _ => 'HTTP $status',
    };

    return apiMessage == null ? prefix : '$prefix: $apiMessage';
  }

  void dispose() => _client.close();
}
