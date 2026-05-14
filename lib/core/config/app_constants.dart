/// App-wide configuration constants.
///
/// Note: this app never embeds an API key. Users provide their own at runtime
/// via Settings; it's stored encrypted on-device with flutter_secure_storage.
class AppConstants {
  AppConstants._();

  static const String appName = 'Lumen';
  static const String appTagline = 'A Flutter chat client for Google Gemini';

  // Google Gemini API
  // Docs: https://ai.google.dev/gemini-api/docs
  static const String geminiApiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const int defaultMaxTokens = 2048;

  /// Free-tier Gemini models, current as of May 2026.
  /// Verify the live list at https://ai.google.dev/gemini-api/docs/models
  static const List<GeminiModel> availableModels = [
    GeminiModel(
      id: 'gemini-2.5-flash',
      label: 'Gemini 2.5 Flash',
      description: 'Balanced quality and speed · free tier',
    ),
    GeminiModel(
      id: 'gemini-2.5-flash-lite',
      label: 'Gemini 2.5 Flash-Lite',
      description: 'Highest throughput · free tier',
    ),
    GeminiModel(
      id: 'gemini-2.5-pro',
      label: 'Gemini 2.5 Pro',
      description: 'Most capable reasoning · paid tier',
    ),
  ];

  static const String defaultModelId = 'gemini-2.5-flash';

  // Storage keys
  static const String kApiKey = 'gemini_api_key';
  static const String kSelectedModel = 'selected_model';
  static const String kSystemPrompt = 'system_prompt';
}

class GeminiModel {
  final String id;
  final String label;
  final String description;

  const GeminiModel({
    required this.id,
    required this.label,
    required this.description,
  });
}
