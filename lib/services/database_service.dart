// Service database SQLite menggunakan package sqflite.
// Database: mbq.db, dua tabel:
// - my_quizzes : kuis buatan user (fitur "Kuis Saya") + operasi CRUD
// - users      : akun hasil registrasi lokal (fitur Registrasi)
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
      version: 2,
      onCreate: (Database db, int version) async {
        // dibuat sekali saat database pertama kali dibuat
        await db.execute('''
          CREATE TABLE IF NOT EXISTS my_quizzes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL,
            duration_minutes INTEGER NOT NULL,
            questions_json TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
      },
      // dijalankan saat versi database naik (aplikasi di-update).
      // versi 1 -> 2: menambah tabel users untuk registrasi lokal,
      // sehingga data kuis lama di perangkat user tidak hilang
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              username TEXT NOT NULL UNIQUE,
              password TEXT NOT NULL
            )
          ''');
        }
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

  // ---- tabel users (fitur registrasi lokal) ----

  // READ: ambil satu user berdasarkan username; null bila tidak ada
  static Future<Map<String, dynamic>?> getUserByUsername(
    String username,
  ) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  // CREATE: simpan akun registrasi baru.
  // Catatan pembelajaran: di aplikasi nyata password WAJIB di-hash
  // (mis. bcrypt) sebelum disimpan; di sini disederhanakan agar mudah dipelajari.
  static Future<void> insertUser(
    String name,
    String username,
    String password,
  ) async {
    final Database db = await database;
    await db.insert('users', {
      'name': name,
      'username': username,
      'password': password,
    });
  }
}
