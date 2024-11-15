import 'package:shared_preferences/shared_preferences.dart';
class PreferenceRepository {
  final SharedPreferences prefs; // Make this public
  PreferenceRepository(this.prefs);
  Future<bool> setString(String key, String value) async {
    return await prefs.setString(key, value);
  }
  String? getString(String key) {
    return prefs.getString(key);
  }
  Future<bool> setBool(String key, bool value) async {
    return await prefs.setBool(key, value);
  }
  bool? getBool(String key) {
    return prefs.getBool(key);
  }
}