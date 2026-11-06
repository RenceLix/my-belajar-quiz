// Service penyimpanan sederhana menggunakan SharedPreferences.
// Menyimpan nama user & token login (JWT) sebagai key-value. Data
// tetap tersedia setelah aplikasi ditutup dan dibuka kembali karena
// tersimpan di penyimpanan perangkat.
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _keyUserName = 'user_name';
  static const String _keyToken = 'auth_token'; // JWT hasil login

  // ---- token login (JWT) untuk session ----

  // baca token; string kosong berarti belum login / sudah logout
  static Future<String> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken) ?? '';
  }

  static Future<void> setToken(String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  // logout: hapus token -> session berakhir
  static Future<void> clearToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
  }

  // baca nama user; kembalikan string kosong bila belum pernah disimpan
  static Future<String> getUserName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? '';
  }

  static Future<void> setUserName(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }
}
