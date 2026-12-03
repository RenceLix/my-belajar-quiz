// Service autentikasi. Mendukung dua jenis akun:
// 1) Akun REST API (DummyJSON)  -> login POST /auth/login menerima JWT,
//    profil diambil via GET /auth/me dengan BEARER token.
// 2) Akun hasil registrasi lokal -> disimpan di tabel users (SQLite),
//    tokennya diberi awalan "local:" dan profil dibaca dari SQLite.
// LOGOUT: hapus token dari SharedPreferences (session berakhir).
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';
import 'database_service.dart';
import 'local_storage_service.dart';

class AuthService {
  static const String _baseUrl = 'https://dummyjson.com';
  static const String _localPrefix = 'local:'; // penanda token akun lokal

  // LOGIN (hibrid): coba akun REST API terlebih dahulu; bila ditolak
  // (atau internet tidak terjangkau), cek akun hasil registrasi lokal.
  static Future<User> login(String username, String password) async {
    try {
      return await _loginApi(username, password);
    } catch (_) {
      final User? localUser = await _loginLocal(username, password);
      if (localUser != null) return localUser;
      rethrow; // bukan akun lokal juga -> error asli ditampilkan LoginPage
    }
  }

  // --- jalur 1: login akun API (POST /auth/login) ---
  // Melempar Exception bila kredensial salah / jaringan gagal.
  static Future<User> _loginApi(String username, String password) async {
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

  // --- jalur 2: login akun lokal dari tabel users (SQLite) ---
  // Mengembalikan null bila username/password tidak cocok.
  static Future<User?> _loginLocal(String username, String password) async {
    final Map<String, dynamic>? row = await DatabaseService.getUserByUsername(
      username,
    );
    if (row == null || row['password'] != password) return null;
    // session lokal: token diberi awalan 'local:' supaya fetchProfile
    // tahu bahwa profil user ini ada di SQLite, bukan di API
    await LocalStorageService.setToken('$_localPrefix$username');
    await LocalStorageService.setUserName(row['name']);
    return _userFromLocalRow(row);
  }

  // REGISTRASI akun baru (disimpan di tabel users SQLite) lalu langsung
  // login (session lokal dibuat). Melempar Exception bila username sudah dipakai.
  static Future<User> registerAndLogin(
    String name,
    String username,
    String password,
  ) async {
    final Map<String, dynamic>? existing = await DatabaseService
        .getUserByUsername(username);
    if (existing != null) {
      throw Exception('Username "$username" sudah dipakai, gunakan yang lain');
    }
    await DatabaseService.insertUser(name, username, password);
    final User? user = await _loginLocal(username, password);
    return user!; // pasti berhasil karena barisnya baru saja dibuat
  }

  // Ambil profil user untuk halaman Profil.
  static Future<User> fetchProfile() async {
    final String token = await LocalStorageService.getToken();

    // akun lokal: profil dibaca dari SQLite (tanpa memanggil API)
    if (token.startsWith(_localPrefix)) {
      final String username = token.substring(_localPrefix.length);
      final Map<String, dynamic>? row = await DatabaseService.getUserByUsername(
        username,
      );
      if (row == null) throw Exception('Akun lokal tidak ditemukan');
      return _userFromLocalRow(row);
    }

    // akun API: GET /auth/me dengan BEARER TOKEN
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

  // ubah satu baris tabel users menjadi objek User
  static User _userFromLocalRow(Map<String, dynamic> row) {
    return User(
      id: row['id'],
      username: row['username'],
      email: '', // akun lokal tidak memakai email
      firstName: row['name'],
      lastName: '',
      image: '',
    );
  }
}
