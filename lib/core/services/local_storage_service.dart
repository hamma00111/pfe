import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Méthodes pour l'authentification
  Future<void> saveUserSession(String userJson) async {
    await _prefs?.setString('user_session', userJson);
  }

  String? getUserSession() {
    return _prefs?.getString('user_session');
  }

  Future<void> clearUserSession() async {
    await _prefs?.remove('user_session');
  }

  // Méthodes pour d'autres préférences si nécessaire
  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }
}
