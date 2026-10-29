// Service penyimpanan sederhana menggunakan SharedPreferences.
// Menyimpan pengaturan user (nama & lama waktu per soal) sebagai
// key-value. Data tetap tersedia setelah aplikasi ditutup dan
// dibuka kembali karena tersimpan di penyimpanan perangkat.
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _keyUserName = 'user_name';
  static const String _keySecondsPerQuestion = 'seconds_per_question';

  // baca nama user; kembalikan string kosong bila belum pernah disimpan
  static Future<String> getUserName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? '';
  }

  static Future<void> setUserName(String name) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  // baca lama waktu per soal; default 20 detik bila belum pernah disimpan
  static Future<int> getSecondsPerQuestion() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keySecondsPerQuestion) ?? 20;
  }

  static Future<void> setSecondsPerQuestion(int seconds) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keySecondsPerQuestion, seconds);
  }
}
