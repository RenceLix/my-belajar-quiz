// Halaman "Kuis Online": ambil soal sejarah dari REST API Open Trivia DB
// dengan method GET (package http) lalu tampilkan. Tampilan mengikuti
// 3 kondisi sesuai syarat tugas:
// 1. loading -> indikator CircularProgressIndicator
// 2. gagal   -> pesan kesalahan + tombol Coba Lagi
// 3. sukses  -> daftar soal hasil API + tombol mulai kuis
import 'package:flutter/material.dart';

import '../models/question.dart';
import '../models/quiz.dart';
import '../models/trivia_question.dart';
import '../pages/question_page.dart';
import '../services/api_service.dart';
import '../theme/mbq_colors.dart';

// Halaman Kuis Online (REST API GET).
class OnlineQuizPage extends StatefulWidget {
  const OnlineQuizPage({super.key});

  @override
  State<OnlineQuizPage> createState() => _OnlineQuizPageState();
}

class _OnlineQuizPageState extends State<OnlineQuizPage> {
  // Future disimpan di state supaya tombol "Coba Lagi" bisa memuat ulang
  // dengan setState tanpa membuka halaman baru.
  late Future<List<TriviaQuestion>> _questionsFuture;

  @override
  void initState() {
    super.initState();
    _questionsFuture = ApiService.fetchHistoryQuestions();
  }

  // panggil ulang API (GET) -> FutureBuilder kembali menampilkan loading
  void _reload() {
    setState(() {
      _questionsFuture = ApiService.fetchHistoryQuestions();
    });
  }

  // rakit kuis dari soal API lalu kerjakan di QuestionPage yang sama
  // dengan kuis bawaan (integrasi seluruh fitur dalam satu alur)
  void _startQuiz(List<TriviaQuestion> triviaQuestions) {
    final List<Question> questions =
        triviaQuestions.map((t) => t.toQuestion()).toList();
    final Quiz quiz = Quiz(
      "Kuis Sejarah Online",
      "5 soal sejarah dunia dari Open Trivia DB (butuh internet).",
      "Dunia",
      5,
      questions,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QuestionPage(quiz)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kuis Online")),
      body: SafeArea(
        child: FutureBuilder<List<TriviaQuestion>>(
          future: _questionsFuture,
          builder: (context, AsyncSnapshot<List<TriviaQuestion>> snapshot) {
            // ---------- kondisi 1: LOADING ----------
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: mbqNavy),
                    const SizedBox(height: 16),
                    const Text("Mengambil soal dari internet..."),
                  ],
                ),
              );
            }
            // ---------- kondisi 2: GAGAL ----------
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text("Gagal mengambil soal", style: headingStyle),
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
                      ElevatedButton(
                        onPressed: _reload,
                        child: const Text("Coba Lagi"),
                      ),
                    ],
                  ),
                ),
              );
            }
            // ---------- kondisi 3: SUKSES ----------
            final List<TriviaQuestion> questions = snapshot.data ?? [];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // header: info sumber data dari API
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: mbqNavyLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_done, color: mbqNavy),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Soal dari REST API",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "Open Trivia DB • ${questions.length} soal sejarah",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // kartu pratinjau tiap soal hasil GET
                for (int i = 0; i < questions.length; i++) ...[
                  _buildPreviewCard(i + 1, questions[i]),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: questions.isEmpty
                      ? null
                      : () => _startQuiz(questions),
                  child: const Text("Mulai Kuis Online"),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // kartu pratinjau satu soal dari API (hanya tampilan, belum dijawab)
  Widget _buildPreviewCard(int number, TriviaQuestion triviaQuestion) {
    // warna badge tingkat kesulitan sesuai nilai dari API
    Color difficultyColor = Colors.green;
    Color difficultyBackground = Colors.green.shade100;
    if (triviaQuestion.difficulty == "medium") {
      difficultyColor = Colors.orange;
      difficultyBackground = Colors.orange.shade100;
    } else if (triviaQuestion.difficulty == "hard") {
      difficultyColor = Colors.red;
      difficultyBackground = Colors.red.shade100;
    }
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
          Row(
            children: [
              Text("Soal $number", style: questionStyle),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: difficultyBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  triviaQuestion.difficulty,
                  style: TextStyle(fontSize: 11, color: difficultyColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(triviaQuestion.question),
        ],
      ),
    );
  }
}
