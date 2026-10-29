// Halaman "Kuis Saya": daftar kuis buatan user dari tabel SQLite my_quizzes.
// Halaman ini bagian Read dari CRUD; tambah/ubah lewat QuizFormPage
// (tombol +), hapus lewat tombol hapus dengan konfirmasi dialog.
import 'package:flutter/material.dart';

import '../models/quiz.dart';
import '../pages/quiz_detail_page.dart';
import '../pages/quiz_form_page.dart';
import '../services/database_service.dart';
import '../theme/mbq_colors.dart';

// Halaman Kuis Saya (SQLite CRUD).
class MyQuizzesPage extends StatefulWidget {
  const MyQuizzesPage({super.key});

  @override
  State<MyQuizzesPage> createState() => _MyQuizzesPageState();
}

class _MyQuizzesPageState extends State<MyQuizzesPage> {
  // baris mentah dari SQLite (id + data kuis + created_at)
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  // READ: ambil semua kuis dari SQLite lalu perbarui tampilan
  Future<void> _loadQuizzes() async {
    final List<Map<String, dynamic>> rows = await DatabaseService.getQuizzes();
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _loading = false;
    });
  }

  // buka form kosong (tambah) atau terisi data lama (ubah).
  // Setelah form ditutup, daftar dimuat ulang dari SQLite.
  Future<void> _openForm({int? id, Quiz? quiz}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QuizFormPage(id: id, quiz: quiz)),
    );
    _loadQuizzes();
  }

  // DELETE: konfirmasi dulu sebelum menghapus baris dari SQLite
  Future<void> _confirmDelete(Map<String, dynamic> row) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text("Hapus Kuis"),
        content: Text("Yakin ingin menghapus kuis \"${row['title']}\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await DatabaseService.deleteQuiz(row['id']);
      _loadQuizzes();
      if (!mounted) return;
      // [Outside material] SnackBar: konfirmasi kuis sudah dihapus
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Kuis \"${row['title']}\" dihapus")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kuis Saya")),
      body: SafeArea(child: _buildBody()),
      // tombol + untuk membuat kuis baru (Create)
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    // loading singkat saat membaca database
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    // tampilan kosong bila belum ada kuis buatan user
    if (_rows.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.library_books, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text("Belum ada kuis buatanmu"),
            const SizedBox(height: 8),
            Text(
              "Tekan tombol + untuk membuat kuis pertamamu",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _rows.length,
      itemBuilder: (context, index) {
        final Map<String, dynamic> row = _rows[index];
        final Quiz quiz = Quiz.fromMap(row); // decode baris jadi objek Quiz
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildQuizRow(row, quiz),
        );
      },
    );
  }

  Widget _buildQuizRow(Map<String, dynamic> row, Quiz quiz) {
    return GestureDetector(
      onTap: () {
        // main kuis lewat halaman detail yang sama dengan kuis bawaan
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => QuizDetailPage(quiz)),
        );
      },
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: mbqNavyLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.handyman, color: mbqNavy),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quiz.title, style: questionStyle),
                      const SizedBox(height: 4),
                      Text(
                        "${quiz.category} • ${quiz.questions.length} soal • ${quiz.durationMinutes} menit",
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Dibuat: ${row['created_at'].toString().substring(0, 10)}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // tombol aksi per kuis: Main / Ubah / Hapus
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(Icons.play_arrow, "Main", mbqNavy, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizDetailPage(quiz),
                    ),
                  );
                }),
                _buildActionButton(Icons.edit, "Ubah", mbqNavy, () {
                  _openForm(id: row['id'], quiz: quiz);
                }),
                _buildActionButton(Icons.delete, "Hapus", Colors.red, () {
                  _confirmDelete(row);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // satu tombol aksi kecil (ikon + label) di bawah kartu kuis
  Widget _buildActionButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}
