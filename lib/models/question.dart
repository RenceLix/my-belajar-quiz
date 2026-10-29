// Class Question: data satu soal kuis.
// type = "mc" (pilihan ganda) / "tf" (benar-salah) / "essay";
// esai tidak dinilai otomatis, jadi correctIndex-nya -1.
class Question {
  String questionText; // teks soal
  String type; // "mc" / "tf" / "essay"
  List<String> options; // opsi jawaban; [] untuk esai, ["Benar", "Salah"] untuk tf
  int correctIndex; // index kunci jawaban; -1 untuk esai

  Question(this.questionText, this.type, this.options, this.correctIndex);

  // Konversi objek ke Map agar bisa disimpan sebagai baris SQLite
  // (dipakai oleh Quiz.toMap lewat services/database_service.dart).
  Map<String, dynamic> toMap() {
    return {
      'questionText': questionText,
      'type': type,
      'options': options,
      'correctIndex': correctIndex,
    };
  }

  // Konversi Map (hasil baca dari SQLite) kembali menjadi objek Question.
  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      map['questionText'],
      map['type'],
      List<String>.from(map['options']),
      map['correctIndex'],
    );
  }
}
