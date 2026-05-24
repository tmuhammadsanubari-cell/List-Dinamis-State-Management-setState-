// lib/services/session_service.dart

import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyLogin = 'isLoggedIn';
  static const String _keyNim = 'nim';

  // Menyimpan sesi login beserta NIM
  static Future<void> saveLogin(String nim) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLogin, true);
    await prefs.setString(_keyNim, nim);
  }

  // Mengecek apakah sudah login
  static Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLogin) ?? false;
  }

  // Mengambil NIM yang tersimpan
  static Future<String> getNim() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNim) ?? '';
  }

  // Menghapus sesi login (Logout)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLogin);
    await prefs.remove(_keyNim);
  }
}
