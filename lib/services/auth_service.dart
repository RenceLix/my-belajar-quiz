// Service autentikasi menggunakan REST API publik dummyjson.com.
// - login : POST /auth/login -> menerima JWT (accessToken) + profil user
// - profil: GET  /auth/me    -> data user, diakses dengan BEARER TOKEN
// - logout: hapus token dari SharedPreferences (session berakhir)
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'local_storage_service.dart';

class AuthService {
  static const String _baseUrl = 'https://dummyjson.com';

  // LOGIN (POST): kirim username & password, terima JWT + profil user.
  // Melempar Exception bila kredensial salah / jaringan gagal,
  // supaya LoginPage bisa menampilkan pesan kesalahan.
  static Future<User> login(String username, String password) async {
    final http.Response response = await http
        .post(
          Uri.parse('$_baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Username atau password salah');
    }

    final Map<String, dynamic> body = jsonDecode(response.body);
    // simpan JWT ke SharedPreferences -> session tetap ada walau
    // aplikasi ditutup dan dibuka kembali
    await LocalStorageService.setToken(body['accessToken']);
    // format respons API: data user ada di field "user" (format lama)
    // atau langsung digabung di level atas (format baru) -> dua-duanya ditangani
    return User.fromJson(body['user'] ?? body);
  }

  // Ambil profil user menggunakan BEARER TOKEN (GET /auth/me).
  // Header "Authorization: Bearer <token>" membuktikan kita sudah login.
  static Future<User> fetchProfile() async {
    final String token = await LocalStorageService.getToken();
    final http.Response response = await http
        .get(
          Uri.parse('$_baseUrl/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Session tidak valid (kode ${response.statusCode})');
    }

    return User.fromJson(jsonDecode(response.body));
  }

  // LOGOUT: hapus token dari SharedPreferences
  static Future<void> logout() async {
    await LocalStorageService.clearToken();
  }
}
