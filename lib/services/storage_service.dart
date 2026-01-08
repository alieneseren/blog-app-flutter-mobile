import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/user.dart';

class StorageService {
  static SharedPreferences? _preferences;

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // User Authentication
  static Future<bool> saveUser(User user, String token) async {
    try {
      await _preferences?.setString(AppConstants.tokenKey, token);
      await _preferences?.setString(AppConstants.userIdKey, user.id);
      await _preferences?.setString(AppConstants.userNameKey, user.userName);
      await _preferences?.setString(AppConstants.userEmailKey, user.email);
      await _preferences?.setString(AppConstants.userFullNameKey, user.fullName);
      return true;
    } catch (e) {
      return false;
    }
  }

  static String? getToken() {
    return _preferences?.getString(AppConstants.tokenKey);
  }

  static String? getUserId() {
    return _preferences?.getString(AppConstants.userIdKey);
  }

  static String? getUserName() {
    return _preferences?.getString(AppConstants.userNameKey);
  }

  static String? getUserEmail() {
    return _preferences?.getString(AppConstants.userEmailKey);
  }

  static String? getUserFullName() {
    return _preferences?.getString(AppConstants.userFullNameKey);
  }

  static bool isLoggedIn() {
    return getToken() != null && getUserId() != null;
  }

  static Future<bool> logout() async {
    try {
      await _preferences?.remove(AppConstants.tokenKey);
      await _preferences?.remove(AppConstants.userIdKey);
      await _preferences?.remove(AppConstants.userNameKey);
      await _preferences?.remove(AppConstants.userEmailKey);
      await _preferences?.remove(AppConstants.userFullNameKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Generic storage methods
  static Future<bool> setString(String key, String value) async {
    return await _preferences?.setString(key, value) ?? false;
  }

  static String? getString(String key) {
    return _preferences?.getString(key);
  }

  static Future<bool> setBool(String key, bool value) async {
    return await _preferences?.setBool(key, value) ?? false;
  }

  static bool? getBool(String key) {
    return _preferences?.getBool(key);
  }

  static Future<bool> remove(String key) async {
    return await _preferences?.remove(key) ?? false;
  }

  static Future<bool> clear() async {
    return await _preferences?.clear() ?? false;
  }
}
