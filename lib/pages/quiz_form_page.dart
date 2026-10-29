// Form tambah/ubah kuis untuk fitur "Kuis Saya" (SQLite).
// id == null -> mode tambah (Create): data disimpan dengan insertQuiz.
// id != null -> mode ubah (Update): form diisi data lama, disimpan dengan updateQuiz.
// Soal kuis buatan user berupa pilihan ganda saja agar form sederhana.
import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/quiz.dart';
import '../services/database_service.dart';
import '../theme/mbq_colors.dart';

// huruf untuk label opsi jawaban pada dropdown kunci jawaban
const List<String> _optionLetters = ["A", "B", "C", "D", "E", "F"];

// Class kecil pegangan state form untuk satu soal (bukan model database).
class _QuestionDraft {
  final TextEditingController textController = TextEditingController();
  final TextEditingController optionsController = TextEditingController();
  int correctIndex = 0; // index opsi kunci jawaban

  void dispose() {
    textController.dispose();
    optionsController.dispose();
  }
}

// Form Tambah/Ubah Kuis (Create & Update SQLite).
class QuizFormPage extends StatefulWidget {
  final int? id; // id baris SQLite; null = mode tambah
  final Quiz? quiz; // data lama; hanya terisi saat mode ubah

  const QuizFormPage({this.id, this.quiz, super.key});

  @override
  State<QuizFormPage> createState() => _QuizFormPageState();
}

class _QuizFormPageState extends State<QuizFormPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  String _category = "Umum"; // kategori terpilih
  final List<_QuestionDraft> _drafts = [_QuestionDraft()]; // daftar soal di form

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    _fillFormIfEdit();
  }

  // mode ubah: isi seluruh form dengan data kuis lama dari SQLite
  void _fillFormIfEdit() {
    final Quiz? oldQuiz = widget.quiz;
    if (oldQuiz == null) return;
    _titleController.text = oldQuiz.title;
    _descriptionController.text = oldQuiz.description;
    _durationController.text = "${oldQuiz.durationMinutes}";
    _category = oldQuiz.category;
    _drafts.clear();
    for (Question q in oldQuiz.questions) {
      final _QuestionDraft draft = _QuestionDraft();
      draft.textController.text = q.questionText;
      draft.optionsController.text = q.options.join(", ");
      draft.correctIndex = q.correctIndex;
      _drafts.add(draft);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    for (_QuestionDraft draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  // CREATE (insertQuiz) atau UPDATE (updateQuiz) ke tabel my_quizzes.
  Future<void> _saveQuiz() async {
    // ---- validasi sederhana sebelum menyimpan ----
    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final int? duration = int.tryParse(_durationController.text.trim());
    if (title.isEmpty) {
      _showError("Judul kuis tidak boleh kosong");
      return;
    }
    if (duration == null || duration <= 0) {
      _showError("Durasi harus angka lebih dari 0");
      return;
    }

    final List<Question> questions = [];
    for (int i = 0; i < _drafts.length; i++) {
      final _QuestionDraft draft = _drafts[i];
      final String text = draft.textController.text.trim();
      if (text.isEmpty) {
        _showError("Teks soal ${i + 1} masih kosong");
        return;
      }
      // opsi diketik dipisah koma, lalu dibersihkan
      final List<String> options = draft.optionsController.text
          .split(',')
          .map((o) => o.trim())
          .where((o) => o.isNotEmpty)
          .toList();
      if (options.length < 2) {
        _showError(
          "Soal ${i + 1} butuh minimal 2 opsi (pisahkan dengan koma)",
        );
        return;
      }
      if (draft.correctIndex >= options.length) {
        _showError("Kunci jawaban soal ${i + 1} tidak valid");
        return;
      }
      questions.add(Question(text, "mc", options, draft.correctIndex));
    }

    final Quiz quiz = Quiz(
      title,
      description.isEmpty ? "Kuis buatan sendiri." : description,
      _category,
      duration,
      questions,
    );

    // Create bila mode tambah, Update bila mode ubah
    if (_isEdit) {
      await DatabaseService.updateQuiz(widget.id!, quiz);
    } else {
      await DatabaseService.insertQuiz(quiz);
    }
    if (mounted) Navigator.pop(context);
  }

  // [Outside material] SnackBar: pesan kesalahan validasi form
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // tambah satu soal baru ke form
  void _addQuestion() {
    setState(() {
      _drafts.add(_QuestionDraft());
    });
  }

  // hapus satu soal dari form (kartu terakhir tidak bisa dihapus)
  void _removeQuestion(int index) {
    setState(() {
      _drafts.removeAt(index).dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? "Ubah Kuis" : "Tambah Kuis")),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text("Info Kuis", style: headingStyle),
            const SizedBox(height: 8),
            // judul kuis
            TextField(
              controller: _titleController,
              decoration: _inputDecoration("Judul kuis"),
            ),
            const SizedBox(height: 8),
            // deskripsi kuis
            TextField(
              controller: _descriptionController,
              decoration: _inputDecoration("Deskripsi singkat"),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                // pilih kategori
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: _inputDecoration("Kategori"),
                    items: const [
                      DropdownMenuItem<String>(
                          value: "Umum", child: Text("Umum")),
                      DropdownMenuItem<String>(
                          value: "Indonesia", child: Text("Indonesia")),
                      DropdownMenuItem<String>(
                          value: "Dunia", child: Text("Dunia")),
                    ],
                    onChanged: (String? value) {
                      setState(() {
                        _category = value ?? "Umum";
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // durasi dalam menit
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration("Durasi (menit)"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ---------- Daftar Soal ----------
            Row(
              children: [
                const Text("Daftar Soal", style: headingStyle),
                const Spacer(),
                // tombol tambah soal
                GestureDetector(
                  onTap: _addQuestion,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: mbqNavyLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: mbqNavy),
                        SizedBox(width: 4),
                        Text(
                          "Tambah Soal",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: mbqNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // kartu form per soal
            for (int i = 0; i < _drafts.length; i++) ...[
              _buildQuestionCard(i),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _saveQuiz,
              child: Text(_isEdit ? "Simpan Perubahan" : "Simpan Kuis"),
            ),
          ],
        ),
      ),
    );
  }

  // satu kartu form soal pilihan ganda: teks soal, opsi, dan kunci jawaban
  Widget _buildQuestionCard(int index) {
    final _QuestionDraft draft = _drafts[index];
    // opsi di-split langsung dari isi TextField supaya dropdown
    // kunci jawaban selalu mengikuti teks terbaru
    final List<String> options = draft.optionsController.text
        .split(',')
        .map((o) => o.trim())
        .where((o) => o.isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header kartu: "Soal n" + tombol hapus soal
          Row(
            children: [
              Text("Soal ${index + 1}", style: questionStyle),
              const Spacer(),
              // tombol hapus soal (tidak tampil bila soal cuma satu)
              if (_drafts.length > 1)
                GestureDetector(
                  onTap: () => _removeQuestion(index),
                  child: const Icon(Icons.delete_outline, color: Colors.red),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // teks soal
          TextField(
            controller: draft.textController,
            decoration: _inputDecoration("Tulis soalnya di sini"),
          ),
          const SizedBox(height: 8),
          // opsi jawaban diketik dipisah koma
          TextField(
            controller: draft.optionsController,
            onChanged: (_) => setState(() {}),
            maxLines: 2,
            decoration: _inputDecoration(
              "Opsi jawaban, pisahkan dengan koma.\nContoh: Jakarta, Bandung, Surabaya, Medan",
            ),
          ),
          const SizedBox(height: 8),
          // kunci jawaban dipilih dari opsi yang sudah diketik
          Row(
            children: [
              const Text("Kunci jawaban: "),
              Expanded(
                child: options.isEmpty
                    ? Text(
                        "Ketik dulu opsi jawabannya",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      )
                    : DropdownButton<int>(
                        value: draft.correctIndex < options.length
                            ? draft.correctIndex
                            : 0,
                        isExpanded: true,
                        items: List<DropdownMenuItem<int>>.generate(
                          options.length,
                          (int i) {
                            return DropdownMenuItem<int>(
                              value: i,
                              child: Text(
                                "${_optionLetters[i]}. ${options[i]}",
                              ),
                            );
                          },
                        ),
                        onChanged: (int? value) {
                          setState(() {
                            draft.correctIndex = value ?? 0;
                          });
                        },
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // gaya input yang dipakai berulang di seluruh form
  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      isDense: true,
    );
  }
}
