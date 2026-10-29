// Model data respons REST API (Open Trivia DB).
// fromJson di class ini adalah syarat tugas: membaca JSON hasil GET
// dari API menjadi objek Dart.
import 'dart:math'; // Random untuk mengacak posisi opsi jawaban

import 'question.dart';

class TriviaQuestion {
  final String category; // kategori soal dari API, mis. "History"
  final String type; // "multiple" (pilihan ganda) / "boolean"
  final String difficulty; // "easy" / "medium" / "hard"
  final String question; // teks soal
  final String correctAnswer; // jawaban benar
  final List<String> incorrectAnswers; // daftar jawaban salah

  TriviaQuestion({
    required this.category,
    required this.type,
    required this.difficulty,
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
  });

  // Factory fromJson: ubah satu item JSON dari API menjadi objek Dart.
  // Nama key mengikuti respons asli API (snake_case).
  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    return TriviaQuestion(
      category: json['category'],
      type: json['type'],
      difficulty: json['difficulty'],
      question: json['question'],
      correctAnswer: json['correct_answer'],
      incorrectAnswers: List<String>.from(json['incorrect_answers']),
    );
  }

  // Ubah soal API menjadi class Question milik aplikasi supaya bisa
  // dikerjakan di QuestionPage yang sama seperti kuis bawaan
  // (integrasi fitur). Opsi diacak (shuffle) lalu index kunci
  // jawaban disesuaikan dengan posisi barunya.
  Question toQuestion() {
    final List<String> options = [...incorrectAnswers, correctAnswer];
    options.shuffle(Random());
    final int correctIndex = options.indexOf(correctAnswer);
    return Question(question, "mc", options, correctIndex);
  }
}
