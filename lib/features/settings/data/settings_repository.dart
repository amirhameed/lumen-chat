import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/app_constants.dart';

/// Manages persisted settings. Splits storage by sensitivity:
///   - API key  → flutter_secure_storage (encrypted)
///   - Other    → shared_preferences (fine for non-secrets)
class SettingsRepository {
  final FlutterSecureStorage _secure;
  final SharedPreferences _prefs;

  SettingsRepository(this._secure, this._prefs);

  static Future<SettingsRepository> create() async {
    const secure = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    final prefs = await SharedPreferences.getInstance();
    return SettingsRepository(secure, prefs);
  }

  // ── API key ───────────────────────────────────────────────────────────
  Future<String?> getApiKey() => _secure.read(key: AppConstants.kApiKey);

  Future<void> setApiKey(String key) =>
      _secure.write(key: AppConstants.kApiKey, value: key);

  Future<void> clearApiKey() => _secure.delete(key: AppConstants.kApiKey);

  // ── Model selection ───────────────────────────────────────────────────
  String getSelectedModel() =>
      _prefs.getString(AppConstants.kSelectedModel) ?? AppConstants.defaultModelId;

  Future<void> setSelectedModel(String id) =>
      _prefs.setString(AppConstants.kSelectedModel, id);

  // ── System prompt ─────────────────────────────────────────────────────
  String? getSystemPrompt() => _prefs.getString(AppConstants.kSystemPrompt);

  Future<void> setSystemPrompt(String prompt) =>
      _prefs.setString(AppConstants.kSystemPrompt, prompt);
}
