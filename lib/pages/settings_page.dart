// Halaman Pengaturan: penyimpanan data sederhana dengan SharedPreferences.
// Menyimpan nama user & lama waktu per soal. Data tetap tersedia setelah
// aplikasi ditutup dan dibuka kembali (tersimpan di penyimpanan perangkat).
import 'package:flutter/material.dart';

import '../services/local_storage_service.dart';
import '../theme/mbq_colors.dart';

// Halaman Pengaturan (SharedPreferences).
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _nameController = TextEditingController();
  int _secondsPerQuestion = 20; // default; diperbarui dari SharedPreferences

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // READ: baca kembali data tersimpan saat halaman dibuka supaya form terisi.
  Future<void> _loadSettings() async {
    final String name = await LocalStorageService.getUserName();
    final int seconds = await LocalStorageService.getSecondsPerQuestion();
    if (!mounted) return;
    setState(() {
      _nameController.text = name;
      _secondsPerQuestion = seconds;
    });
  }

  // WRITE: simpan pengaturan ke SharedPreferences (nilai lama otomatis ditimpa).
  Future<void> _saveSettings() async {
    await LocalStorageService.setUserName(_nameController.text.trim());
    await LocalStorageService.setSecondsPerQuestion(_secondsPerQuestion);
    if (!mounted) return;
    // [Outside material] SnackBar: konfirmasi bahwa pengaturan tersimpan
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Pengaturan disimpan")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Nama Pengguna ----------
            const Text("Nama Pengguna", style: headingStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: "Tulis namamu di sini",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ---------- Waktu per Soal ----------
            const Text("Waktu per Soal", style: headingStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildDurationChip(10)),
                const SizedBox(width: 8),
                Expanded(child: _buildDurationChip(20)),
                const SizedBox(width: 8),
                Expanded(child: _buildDurationChip(30)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveSettings,
              child: const Text("Simpan Pengaturan"),
            ),
            const SizedBox(height: 16),
            Text(
              "Data disimpan di penyimpanan perangkat (SharedPreferences) "
              "dan tetap ada setelah aplikasi ditutup dan dibuka kembali.",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  // satu kotak pilihan durasi (10/20/30 detik).
  // Terpilih: latar navy & teks putih; tidak terpilih: putih & teks navy.
  Widget _buildDurationChip(int value) {
    final bool isSelected = _secondsPerQuestion == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _secondsPerQuestion = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? mbqNavy : Colors.white,
          border: Border.all(
            color: isSelected ? mbqNavy : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.timer,
              size: 20,
              color: isSelected ? Colors.white : mbqNavy,
            ),
            const SizedBox(height: 4),
            Text(
              "$value detik",
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
