import '../../domain/entities/message.dart';

/// Serializes domain [Message] objects into the JSON shape Gemini expects.
///
/// Why a separate model? Domain entities should be free of transport concerns.
/// If Google changes the API tomorrow, only this file changes.
///
/// Gemini's wire format differs from Anthropic's in three important ways:
///   1. Roles are 'user' and 'model' (not 'assistant')
///   2. Content is wrapped in a `parts` array, supporting multimodal input
///   3. System prompts live in a top-level `system_instruction` field
extension MessageApiX on Message {
  Map<String, dynamic> toApiJson() {
    final geminiRole = switch (role) {
      MessageRole.user => 'user',
      MessageRole.assistant => 'model',  // Gemini uses 'model', not 'assistant'
      MessageRole.system => 'user',      // system goes in top-level field; skip in messages
    };
    return {
      'role': geminiRole,
      'parts': [
        {'text': content},
      ],
    };
  }
}

/// Build the JSON body for a streaming :streamGenerateContent request.
Map<String, dynamic> buildRequestBody({
  required List<Message> conversation,
  required int maxTokens,
  String? systemPrompt,
}) {
  // System messages aren't allowed in the contents array — they live at the
  // top level via system_instruction.
  final contents = conversation
      .where((m) => m.role != MessageRole.system)
      .map((m) => m.toApiJson())
      .toList();

  final body = <String, dynamic>{
    'contents': contents,
    'generationConfig': {
      'maxOutputTokens': maxTokens,
    },
  };

  if (systemPrompt != null && systemPrompt.trim().isNotEmpty) {
    body['system_instruction'] = {
      'parts': [
        {'text': systemPrompt.trim()},
      ],
    };
  }

  return body;
}
