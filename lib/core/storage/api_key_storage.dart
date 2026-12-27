import 'package:shared_preferences/shared_preferences.dart';

/// Where the Groq API key comes from: the key saved in the app wins, otherwise
/// the one passed with `--dart-define-from-file=keys.json` is used.
class ApiKeyStorage {
  static const String _storageKey = "groq_api_key";
  static const String _buildTimeKey = String.fromEnvironment('API_KEY');

  static Future<String> read() async {
    final prefs = await SharedPreferences.getInstance();
    final String saved = prefs.getString(_storageKey) ?? "";
    return saved.isNotEmpty ? saved : clean(_buildTimeKey);
  }

  static Future<void> save(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, clean(key));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  /// Removes the whitespace and quotes that often get copied with a key.
  static String clean(String key) => key.replaceAll(RegExp(r'''[\s"']'''), "");

  /// Returns an error message, or null if the key looks usable.
  static String? validate(String key) {
    final String cleaned = clean(key);
    if (cleaned.isEmpty) return "Введите ключ";
    if (!RegExp(r'^gsk_[A-Za-z0-9_-]+$').hasMatch(cleaned)) {
      return "Ключ Groq начинается с gsk_";
    }
    return null;
  }
}
