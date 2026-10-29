// Service REST API dengan method GET menggunakan package http.
// Sumber data: Open Trivia DB (API publik gratis, tanpa API key).
// category=23 adalah kategori "History", senada dengan tema
// kuis sejarah MBQ.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/trivia_question.dart';

class ApiService {
  // endpoint GET: ambil 5 soal sejarah pilihan ganda
  static const String _endpoint =
      'https://opentdb.com/api.php?amount=5&category=23&type=multiple';

  // GET: ambil daftar soal dari API.
  // Melempar Exception bila jaringan gagal / respons tidak normal,
  // supaya halaman pemanggil (OnlineQuizPage) bisa menampilkan
  // pesan kesalahan dan tombol coba lagi.
  static Future<List<TriviaQuestion>> fetchHistoryQuestions() async {
    final http.Response response = await http
        .get(Uri.parse(_endpoint))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Server merespons dengan kode ${response.statusCode}');
    }

    final Map<String, dynamic> body = jsonDecode(response.body);
    // response_code 0 berarti permintaan sukses menurut Open Trivia DB
    if (body['response_code'] != 0) {
      throw Exception(
        'API tidak mengembalikan soal (response_code ${body['response_code']})',
      );
    }

    final List<dynamic> results = body['results'];
    return results.map((dynamic item) {
      // syarat tugas: baca JSON lewat fromJson
      final TriviaQuestion triviaQuestion = TriviaQuestion.fromJson(item);
      // bersihkan HTML entity dari API agar teks tampil rapi
      return TriviaQuestion(
        category: _decodeEntities(triviaQuestion.category),
        type: triviaQuestion.type,
        difficulty: triviaQuestion.difficulty,
        question: _decodeEntities(triviaQuestion.question),
        correctAnswer: _decodeEntities(triviaQuestion.correctAnswer),
        incorrectAnswers: triviaQuestion.incorrectAnswers
            .map(_decodeEntities)
            .toList(),
      );
    }).toList();
  }

  // Sebagian teks dari API dikodekan sebagai HTML entity
  // (mis. &quot; untuk tanda petik), jadi dikembalikan ke karakter aslinya.
  static String _decodeEntities(String text) {
    return text
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&hellip;', '...')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
  }
}
