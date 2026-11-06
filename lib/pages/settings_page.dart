// Halaman Pengaturan: penyimpanan data sederhana dengan SharedPreferences.
// Menyimpan nama user. Data tetap tersedia setelah aplikasi ditutup
// dan dibuka kembali (tersimpan di penyimpanan perangkat).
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

  // READ: baca kembali nama tersimpan saat halaman dibuka supaya form terisi.
  Future<void> _loadSettings() async {
    final String name = await LocalStorageService.getUserName();
    if (!mounted) return;
    setState(() {
      _nameController.text = name;
    });
  }

  // WRITE: simpan nama ke SharedPreferences (nilai lama otomatis ditimpa).
  Future<void> _saveSettings() async {
    await LocalStorageService.setUserName(_nameController.text.trim());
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

}
