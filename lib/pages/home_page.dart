import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../pages/my_quizzes_page.dart';
import '../pages/online_quiz_page.dart';
import '../pages/profile_page.dart';
import '../pages/settings_page.dart';
import '../pages/statistik_page.dart';
import '../services/local_storage_service.dart';
import '../theme/mbq_colors.dart';
import '../widgets/quiz_card.dart';

// Halaman 1: daftar kuis + menu fitur baru:
// - Kuis Saya  : CRUD kuis buatan user (SQLite)
// - Kuis Online: soal sejarah dari REST API (Open Trivia DB)
// - Pengaturan : SharedPreferences (nama user & detik per soal)
// - Statistik  : rekap nilai (ikon di AppBar)
// Sekarang StatefulWidget karena nama user dibaca dari SharedPreferences.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _userName = ""; // dibaca dari SharedPreferences saat halaman dibuka

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  // baca nama user dari SharedPreferences (penyimpanan sederhana)
  Future<void> _loadUserName() async {
    final String name = await LocalStorageService.getUserName();
    if (!mounted) return;
    setState(() {
      _userName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MBQ | My Belajar Quiz"),
        actions: [
          // ikon profil: ambil data user dengan Bearer token + tombol logout
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.person),
            ),
          ),
          // ikon pengaturan (SharedPreferences); muat ulang nama setelah kembali
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
              _loadUserName();
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.settings),
            ),
          ),
          // ikon statistik; GestureDetector dipakai (bukan IconButton)
          // agar konsisten dengan gaya halaman lain
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatistikPage()),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Icon(Icons.bar_chart),
            ),
          ),
        ],
      ),
      body: SafeArea(
        // ListView supaya seluruh isi bisa digulir bila layar kecil
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // logo MBQ di atas daftar kuis
            Row(
              children: [
                const Image(
                  image: AssetImage('assets/mbqlogo.png'),
                  height: 56,
                ),
                const SizedBox(width: 12),
                const Text("Pilih Kuis", style: headingStyle),
              ],
            ),
            const SizedBox(height: 8),
            // sapaan dari SharedPreferences: bukti data tetap ada
            // setelah aplikasi ditutup dan dibuka kembali
            Text(
              _userName.isEmpty
                  ? "Selamat datang! Atur namamu di halaman Pengaturan."
                  : "Halo, $_userName! Siap kuis hari ini?",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            // ---------- menu 2 fitur baru ----------
            Row(
              children: [
                Expanded(
                  child: _buildMenuCard(
                    icon: Icons.library_add,
                    title: "Kuis Saya",
                    subtitle: "Buat & simpan kuis sendiri (SQLite)",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyQuizzesPage(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMenuCard(
                    icon: Icons.cloud_download,
                    title: "Kuis Online",
                    subtitle: "Soal sejarah dari REST API",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OnlineQuizPage(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Kuis Bawaan", style: headingStyle),
            const SizedBox(height: 8),
            // 3 kartu kuis bawaan (data dummy)
            QuizCard(dummyQuizzes[0]),
            const SizedBox(height: 8),
            QuizCard(dummyQuizzes[1]),
            const SizedBox(height: 8),
            QuizCard(dummyQuizzes[2]),
          ],
        ),
      ),
    );
  }

  // satu kartu menu (Kuis Saya / Kuis Online)
  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // kotak ikon navy muda senada dengan kartu kuis
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: mbqNavyLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: mbqNavy),
            ),
            const SizedBox(height: 12),
            Text(title, style: questionStyle),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
