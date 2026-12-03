# DOKUMENTASI — MBQ (My Belajar Quiz)

Aplikasi kuis interaktif bertema **Quiz Sejarah Umum** (Flutter, Android).

Kelompok:
1. Clarence Felix Suriano (825240006)
2. Daniel Revvelien (825240134)
3. Rafli Tri Ramadani (825240157)

## Fitur yang Ditambahkan

| No | Fitur | Teknologi | File Utama |
|---|---|---|---|
| 1 | **Penyimpanan sederhana**: nama user; tersimpan meski aplikasi ditutup (token JWT juga disimpan di tempat yang sama) | SharedPreferences | `lib/pages/settings_page.dart`, `lib/services/local_storage_service.dart` |
| 2 | **Tabel SQLite** kuis buatan user | sqflite — tabel `my_quizzes`, database `mbq.db` | `lib/services/database_service.dart` |
| 3 | **CRUD SQLite**: tambah (form), lihat daftar, ubah, hapus (dengan konfirmasi) | sqflite | `lib/pages/my_quizzes_page.dart`, `lib/pages/quiz_form_page.dart` |
| 4 | **REST API (GET)**: ambil & tampilkan soal sejarah online; ada indikator loading serta pesan kesalahan + tombol Coba Lagi | http | `lib/pages/online_quiz_page.dart`, `lib/services/api_service.dart` |
| 5 | **Model `fromJson`**: membaca respons JSON API menjadi objek Dart | Dart | `lib/models/trivia_question.dart`, `lib/models/user.dart` |
| 6 | **Login REST API**: halaman login mengirim POST ke API; ada loading di tombol dan pesan kesalahan bila gagal | http (POST) | `lib/pages/login_page.dart`, `lib/services/auth_service.dart` |
| 7 | **Token JWT & session**: token disimpan di SharedPreferences; akses data user dengan header **Bearer**; session tetap aktif saat aplikasi dibuka ulang; logout menghapus token | SharedPreferences + http | `lib/services/local_storage_service.dart`, `lib/pages/profile_page.dart` |
| 8 | **Registrasi akun lokal**: form pendaftaran disimpan di tabel `users` (SQLite); login mengecek akun API dulu lalu akun lokal (hibrid) | SQLite | `lib/pages/register_page.dart`, `lib/services/auth_service.dart` |

## Struktur Tabel SQLite

Database `mbq.db` berisi **dua tabel**.

**Tabel `my_quizzes`** (kuis buatan user; daftar soal disimpan sebagai teks JSON pada satu kolom):

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER PRIMARY KEY AUTOINCREMENT | id kuis |
| title | TEXT NOT NULL | judul kuis |
| description | TEXT NOT NULL | deskripsi singkat |
| category | TEXT NOT NULL | kategori (Umum / Indonesia / Dunia) |
| duration_minutes | INTEGER NOT NULL | durasi kuis (menit) |
| questions_json | TEXT NOT NULL | daftar soal dalam format JSON |
| created_at | TEXT NOT NULL | waktu dibuat (ISO 8601) |

**Tabel `users`** (akun registrasi lokal, versi 2 database):

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER PRIMARY KEY AUTOINCREMENT | id user |
| name | TEXT NOT NULL | nama lengkap |
| username | TEXT NOT NULL UNIQUE | username (unik, dipakai login) |
| password | TEXT NOT NULL | password (disederhanakan; aplikasi nyata: wajib di-hash) |

## Endpoint API

### 1. Open Trivia DB — soal kuis (GET)

```
GET https://opentdb.com/api.php?amount=5&category=23&type=multiple
```

Open Trivia DB (gratis, tanpa API key). `category=23` = History. Respons JSON dibaca oleh `TriviaQuestion.fromJson`, lalu soal dikerjakan [online_quiz_page.dart](lib/pages/online_quiz_page.dart) lalu dikerjakan di `QuestionPage` yang sama dengan kuis bawaan.

### 2. DummyJSON — autentikasi (Login + Bearer token)

| Aksi | Method & Endpoint | Keterangan |
|---|---|---|
| Login | `POST https://dummyjson.com/auth/login` | Body JSON `{"username": "emilys", "password": "emilyspass"}` → respons berisi `accessToken` (JWT). Token disimpan di SharedPreferences. |
| Profil | `GET https://dummyjson.com/auth/me` | Header `Authorization: Bearer <token>` → data profil user (username, email, foto). |
| Logout | tidak ada endpoint | Cukup hapus token dari SharedPreferences. |

**Akun registrasi lokal:** karena DummyJSON adalah API mock yang tidak menerima akun baru (terbukti `/users/add` "sukses" namun tetap tidak bisa login), akun hasil registrasi disimpan di tabel `users` (SQLite). Login bersifat **hibrid**: cek akun API terlebih dahulu, lalu akun lokal. Profil akun lokal dibaca dari SQLite (tokennya berawalan `local:`).

Catatan: token berlaku ±60 menit. Setelah itu profil menampilkan "Session tidak valid" → tekan **Logout** lalu login ulang.

## Alur Demo Cepat

1. **Login & session** — buka aplikasi → Login (`emilys` / `emilyspass`) → masuk Home. Tutup aplikasi → buka lagi → ketuk splash → **langsung masuk Home tanpa login ulang** (token tersimpan). Ikon 👤 (Profil) → data profil diambil dengan Bearer token → **Logout** → kembali ke halaman login.
2. **Registrasi** — di halaman Login tekan **"Belum punya akun? Daftar di sini"** → isi nama, username, password → Daftar → langsung masuk & profil tampil dari SQLite. Logout lalu login dengan akun baru itu juga berhasil.
3. **SharedPreferences** — ikon ⚙ di Home → isi nama → Simpan → tutup aplikasi → buka lagi: nama muncul di sapaan Home.

> **Catatan saat debug di Chrome:** jalankan dengan port tetap `flutter run -d chrome --web-port=9123`. Port yang berubah tiap run = "situs berbeda" bagi browser, sehingga penyimpanan (nama, token, kuis buatan) terlihat hilang. Dengan port tetap, semua data — termasuk **kuis buatan sendiri di SQLite** — tetap ada setelah stop-run ulang. Di emulator Android tidak ada masalah ini.
4. **SQLite CRUD** — Kuis Saya → tombol **+** isi form (judul, deskripsi, kategori, durasi, soal) → Simpan → **Main / Ubah / Hapus**.
5. **REST API (GET)** — Kuis Online → loading → daftar 5 soal → Mulai Kuis Online. (Matikan internet untuk melihat pesan kesalahan, lalu tekan Coba Lagi.)
