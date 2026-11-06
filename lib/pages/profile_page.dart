// Halaman Profil: mengambil data user dari REST API menggunakan
// BEARER TOKEN (GET /auth/me). Halaman ini membuktikan session
// login masih aktif. Tombol Logout menghapus token dari
// SharedPreferences sehingga session berakhir.
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/mbq_colors.dart';
import 'login_page.dart';

// Halaman Profil (akses data dengan Bearer token + Logout).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Future disimpan di state supaya tombol Coba Lagi bisa memuat ulang
  late Future<User> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = AuthService.fetchProfile(); // GET /auth/me (Bearer)
  }

  // panggil ulang API dengan token yang sama
  void _reload() {
    setState(() {
      _profileFuture = AuthService.fetchProfile();
    });
  }

  // LOGOUT: hapus token dari SharedPreferences lalu buka halaman login.
  // pushAndRemoveUntil menghapus seluruh tumpukan halaman sebelumnya.
  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Saya")),
      body: SafeArea(
        child: FutureBuilder<User>(
          future: _profileFuture,
          builder: (context, AsyncSnapshot<User> snapshot) {
            // ---------- kondisi 1: LOADING ----------
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: mbqNavy),
                    SizedBox(height: 16),
                    Text("Memuat profil..."),
                  ],
                ),
              );
            }
            // ---------- kondisi 2: GAGAL (token tidak valid / internet mati) ----------
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text(
                        "Session tidak valid",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${snapshot.error}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: _reload,
                            child: const Text("Coba Lagi"),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: _logout,
                            child: const Text("Logout"),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }
            // ---------- kondisi 3: SUKSES ----------
            final User user = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                // foto profil dari URL API (Image.network)
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundImage: user.image.isEmpty
                        ? null
                        : NetworkImage(user.image),
                    child: user.image.isEmpty
                        ? const Icon(Icons.person, size: 48)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: mbqNavy,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // kartu detail profil: data hasil akses Bearer token
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _profileRow("Username", user.username),
                      _profileRow("Email", user.email),
                      _profileRow("User ID", "${user.id}"),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Logout"),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // satu baris label-nilai pada kartu profil
  Widget _profileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
