// Halaman Registrasi: membuat akun baru yang disimpan di tabel users
// (SQLite lokal). Setelah registrasi sukses, user langsung di-login
// (session lokal dibuat) dan dibawa ke HomePage.
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/mbq_colors.dart';
import 'home_page.dart';

// Halaman Registrasi (akun lokal di SQLite).
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false; // true saat menyimpan akun
  String _error = ''; // pesan kesalahan bila registrasi gagal

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // simpan akun baru ke SQLite lalu langsung masuk ke aplikasi
  Future<void> _register() async {
    final String name = _nameController.text.trim();
    final String username = _usernameController.text.trim();
    final String password = _passwordController.text;

    // validasi sederhana sebelum menyimpan
    if (name.isEmpty || username.isEmpty || password.length < 4) {
      setState(() {
        _error = 'Lengkapi semua data. Password minimal 4 karakter.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await AuthService.registerAndLogin(name, username, password);
      if (!mounted) return;
      // registrasi + login sukses: buka HomePage, bersihkan tumpukan halaman
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
        (route) => false,
      );
    } catch (e) {
      // umumnya: username sudah dipakai
      setState(() {
        _loading = false;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // [invert] latar navy senada dengan halaman Login
      backgroundColor: mbqNavy,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Text(
              "Buat Akun Baru",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            // input nama lengkap
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Nama Lengkap",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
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
                labelText: "Password (minimal 4 karakter)",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // pesan kesalahan bila registrasi gagal
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            // tombol daftar
            ElevatedButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Daftar"),
            ),
            const SizedBox(height: 16),
            // kembali ke halaman login
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Sudah punya akun? Kembali ke Login",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
