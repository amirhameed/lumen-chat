import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_repository.dart';

/// Settings repository — initialized at app start via override in main().
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('Override in main()'),
);

/// API key — null until loaded; null after [setApiKey] is cleared.
final apiKeyProvider = AsyncNotifierProvider<ApiKeyNotifier, String?>(
  ApiKeyNotifier.new,
);

class ApiKeyNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    return ref.read(settingsRepositoryProvider).getApiKey();
  }

  Future<void> setKey(String key) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setApiKey(key);
    state = AsyncData(key);
  }

  Future<void> clear() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.clearApiKey();
    state = const AsyncData(null);
  }
}

/// Selected model id (sync — backed by SharedPreferences).
final selectedModelProvider = NotifierProvider<SelectedModelNotifier, String>(
  SelectedModelNotifier.new,
);

class SelectedModelNotifier extends Notifier<String> {
  @override
  String build() => ref.read(settingsRepositoryProvider).getSelectedModel();

  Future<void> select(String id) async {
    await ref.read(settingsRepositoryProvider).setSelectedModel(id);
    state = id;
  }
}

/// Optional system prompt the user has stored.
final systemPromptProvider = NotifierProvider<SystemPromptNotifier, String>(
  SystemPromptNotifier.new,
);

class SystemPromptNotifier extends Notifier<String> {
  @override
  String build() =>
      ref.read(settingsRepositoryProvider).getSystemPrompt() ?? '';

  Future<void> update(String value) async {
    await ref.read(settingsRepositoryProvider).setSystemPrompt(value);
    state = value;
  }
}
