# DOKUMENTASI — MBQ (My Belajar Quiz)

Aplikasi kuis interaktif bertema **Quiz Sejarah Umum** (Flutter, Android).

Kelompok:
1. Clarence Felix Suriano (825240006)
2. Daniel Revvelien (825240134)
3. Rafli Tri Ramadani (825240157)

## Fitur yang Ditambahkan

| No | Fitur | Teknologi | File Utama |
|---|---|---|---|
| 1 | **Penyimpanan sederhana**: nama user & lama waktu per soal; tersimpan meski aplikasi ditutup | SharedPreferences | `lib/pages/settings_page.dart`, `lib/services/local_storage_service.dart` |
| 2 | **Tabel SQLite** kuis buatan user | sqflite — tabel `my_quizzes`, database `mbq.db` | `lib/services/database_service.dart` |
| 3 | **CRUD SQLite**: tambah (form), lihat daftar, ubah, hapus (dengan konfirmasi) | sqflite | `lib/pages/my_quizzes_page.dart`, `lib/pages/quiz_form_page.dart` |
| 4 | **REST API (GET)**: ambil & tampilkan soal sejarah online; ada indikator loading serta pesan kesalahan + tombol Coba Lagi | http | `lib/pages/online_quiz_page.dart`, `lib/services/api_service.dart` |
| 5 | **Model `fromJson`**: membaca respons JSON API menjadi objek Dart | Dart | `lib/models/trivia_question.dart` |

## Struktur Tabel SQLite

Database `mbq.db` → tabel **`my_quizzes`** (kuis buatan user; daftar soal disimpan sebagai teks JSON pada satu kolom).

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER PRIMARY KEY AUTOINCREMENT | id kuis |
| title | TEXT NOT NULL | judul kuis |
| description | TEXT NOT NULL | deskripsi singkat |
| category | TEXT NOT NULL | kategori (Umum / Indonesia / Dunia) |
| duration_minutes | INTEGER NOT NULL | durasi kuis (menit) |
| questions_json | TEXT NOT NULL | daftar soal dalam format JSON |
| created_at | TEXT NOT NULL | waktu dibuat (ISO 8601) |

## Endpoint API

```
GET https://opentdb.com/api.php?amount=5&category=23&type=multiple
```

Open Trivia DB (gratis, tanpa API key). `category=23` = History. Respons JSON dibaca oleh `TriviaQuestion.fromJson`, lalu soal dikerjakan di `QuestionPage` yang sama dengan kuis bawaan.

## Alur Demo Cepat

1. **SharedPreferences** — ikon ⚙ di Home → isi nama, pilih detik/soal → Simpan → tutup aplikasi → buka lagi: nama muncul di sapaan Home, timer soal mengikuti pilihan.
2. **SQLite CRUD** — Kuis Saya → tombol **+** isi form (judul, deskripsi, kategori, durasi, soal) → Simpan → **Main / Ubah / Hapus**.
3. **REST API** — Kuis Online → loading → daftar 5 soal → Mulai Kuis Online. (Matikan internet untuk melihat pesan kesalahan, lalu tekan Coba Lagi.)
