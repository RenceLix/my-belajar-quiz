// Halaman Login: username & password dikirim ke REST API (POST /auth/login).
// Bila sukses, JWT disimpan di SharedPreferences (session) lalu user
// dibawa ke HomePage. Bila gagal, tampilkan pesan kesalahan.
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import '../theme/mbq_colors.dart';
import 'home_page.dart';
import 'register_page.dart';

// Halaman Login (REST API POST).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false; // true saat menunggu respons API
  String _error = ''; // pesan kesalahan bila login gagal

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // kirim login ke REST API
  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final User user = await AuthService.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      // simpan juga nama untuk sapaan di HomePage (SharedPreferences)
      await LocalStorageService.setUserName(user.fullName);
      if (!mounted) return;
      // buka HomePage dan hapus LoginPage dari tumpukan navigasi
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
        (route) => false,
      );
    } catch (e) {
      // gagal (password salah / tidak ada internet): tampilkan pesan
      setState(() {
        _loading = false;
        _error = 'Login gagal. Periksa username, password, dan koneksi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // [invert] latar navy senada dengan SplashPage
      backgroundColor: mbqNavy,
      body: SafeArea(
        // ListView supaya tidak overflow saat keyboard muncul
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            // logo MBQ dalam kartu putih, senada dengan splash
            Container(
              padding: const EdgeInsets.all(12),
              child: const Image(
                image: AssetImage('assets/mbqlogo.png'),
                width: 140,
              ),
            ),
            const SizedBox(height: 32),
            // input username
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: "Username",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // input password (disamarkan)
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // pesan kesalahan bila login gagal
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            // tombol login
            ElevatedButton(
              // nonaktif saat menunggu respons API
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Login"),
            ),
            const SizedBox(height: 16),
            // pindah ke halaman registrasi (akun lokal SQLite)
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterPage(),
                  ),
                );
              },
              child: const Text(
                "Belum punya akun? Daftar di sini",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
