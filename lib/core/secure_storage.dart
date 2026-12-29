import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyUrl = 'immich_url';
  static const _keyApiKey = 'immich_api_key';

  static Future<void> saveCredentials(String url, String apiKey) async {
    await _storage.write(key: _keyUrl, value: url);
    await _storage.write(key: _keyApiKey, value: apiKey);
  }

  static Future<({String url, String apiKey})?> loadCredentials() async {
    final url = await _storage.read(key: _keyUrl);
    final apiKey = await _storage.read(key: _keyApiKey);
    if (url == null || apiKey == null) return null;
    return (url: url, apiKey: apiKey);
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }
}
