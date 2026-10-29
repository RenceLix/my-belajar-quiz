// Service database SQLite menggunakan package sqflite.
// Database: mbq.db, satu tabel: my_quizzes (kuis buatan user
// dari fitur "Kuis Saya"). Semua operasi CRUD ada di sini:
// Create  -> insertQuiz
// Read    -> getQuizzes
// Update  -> updateQuiz
// Delete  -> deleteQuiz
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/quiz.dart';

class DatabaseService {
  static Database?
      _database; // di-cache agar koneksi database hanya dibuat sekali

  // buka (atau buat pertama kali) database mbq.db di folder bawaan aplikasi
  static Future<Database> _openDatabase() async {
    final String databasesPath = await getDatabasesPath();
    final String path = join(databasesPath, 'mbq.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // dibuat sekali saat database pertama kali dibuat
        await db.execute('''
          CREATE TABLE my_quizzes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            questions_json TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  // CREATE — simpan kuis baru, kembalikan id baris yang baru dibuat
  static Future<int> insertQuiz(Quiz quiz) async {
    final Database db = await database;
    final Map<String, dynamic> row = quiz.toMap();
    row['created_at'] = DateTime.now().toIso8601String();
    return db.insert('my_quizzes', row);
  }

  // READ — ambil semua kuis buatan user (yang terbaru duluan)
  static Future<List<Map<String, dynamic>>> getQuizzes() async {
    final Database db = await database;
    return db.query('my_quizzes', orderBy: 'id DESC');
  }

  // UPDATE — ubah kuis berdasarkan id
  static Future<int> updateQuiz(int id, Quiz quiz) async {
    final Database db = await database;
    return db.update(
      'my_quizzes',
      quiz.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE — hapus kuis berdasarkan id
  static Future<int> deleteQuiz(int id) async {
    final Database db = await database;
    return db.delete(
      'my_quizzes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
