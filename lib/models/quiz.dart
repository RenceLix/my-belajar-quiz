// Class Quiz: data satu kuis lengkap dengan daftar soalnya.
import 'dart:convert'; // jsonEncode/jsonDecode: soal disimpan sebagai teks JSON

import 'question.dart';

class Quiz {
  String title; // judul kuis
  String description; // deskripsi singkat kuis
  String category; // kategori: "Umum" / "Indonesia" / "Dunia"
  int durationMinutes; // durasi pengerjaan dalam menit
  List<Question> questions; // daftar soal

  Quiz(this.title, this.description, this.category, this.durationMinutes,
      this.questions);

  // Konversi ke Map untuk satu baris tabel SQLite my_quizzes.
  // Daftar soal tidak punya kolom sendiri, jadi dirangkai jadi satu
  // kolom teks JSON (questions_json) lalu didecode ulang saat dibaca.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'duration_minutes': durationMinutes,
      'questions_json': jsonEncode(questions.map((q) => q.toMap()).toList()),
    };
  }

  // Konversi satu baris SQLite menjadi objek Quiz:
  // decode teks JSON soal kembali menjadi List<Question>.
  factory Quiz.fromMap(Map<String, dynamic> map) {
    final List<dynamic> questionMaps = jsonDecode(map['questions_json']);
    final List<Question> questions =
        questionMaps.map((q) => Question.fromMap(q)).toList();
    return Quiz(map['title'], map['description'], map['category'],
        map['duration_minutes'], questions);
  }
}
