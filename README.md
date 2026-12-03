## 🎓 Informasi Mata Kuliah & Kelompok

Mata Kuliah Mobile Programming (SI34006) 
Program Studi Sistem Informasi 
Universitas Universitas Tarumanagara (UNTAR) 
Anggota 1 [Clarence Felix Suriano - 825240006] 
Anggota 2 [Daniel Revvelien - 825240134] 
Anggota 3 [Rafli Tri Ramadani - 825240157] 
Dosen [Novario Jaya Perdana S.Kom M.T] 

##  Deskripsi Singkat MBQ - My Belajar Quiz

MBQ (My Belajar Quiz) adalah aplikasi kuis interaktif berbasis Flutter (Android) yang membantu dosen, pengajar, dan orang yang membutuhkan pembelajaran untuk membuat kuis untuk dipakai di kelas maupun sebagai latihan mandiri di luar jam kuliah. Aplikasi menyediakan daftar kuis per kategori, halaman pengerjaan soal (pilihan ganda, benar/salah, esai) dengan timer, serta hasil dan statistik kuis sebagai bahan evaluasi pembelajaran.

Fokus UTS ini adalah UI & layout + pemilihan widget yang tepat. Seluruh data bersifat statis (dummy) bertema Quiz Sejarah Umum; fitur tidak harus berjalan penuh, tetapi tombol harus berfungsi (navigasi antar halaman, notifikasi sederhana) dan ada minimal satu animasi sederhana.

## Design

Primary (AppBar, tombol, kartu terpilih) Biru tua navy (warna logo) #1A2B6D
Background kartu Navy muda #E8EAF4
Surface / teks di atas navy Putih #FFFFFF
Background SplashPage Biru tua navy penuh + teks putih
Status "Benar" => Hijau
Status "Salah" => Merah 

SplashPage (halaman pembuka) memakai gaya invert: background-nya justru biru tua navy (mbqNavy) dengan font putih senada dengan badge logo.. sementara halaman lain tetap memakai gaya normal (background terang, teks navy). Logo (assets/mbqlogo.png) ditampilkan di SplashPage dan juga di atas daftar kuis di HomePage.


## Fitur & Halaman

1. Buat kuis dengan 3 tipe soal (pilihan ganda, esai, benar/salah) QuestionPage (tampilan soal per tipe; kuis "Quiz Sejarah Umum" memuat ketiga tipe) UI + interaksi (pilih jawaban via GestureDetector); esai bisa diketik (TextField [Outside material]) 
2. Pengaturan timer kuis QuizDetailPage (info durasi) & QuestionPage (timer countdown berjalan) UI + interaksi (countdown 20 detik per soal via Timer, tanda merah pada 2 detik terakhir) [Outside material: Timer/initState] 
3. Penilaian otomatis pilihan ganda QuizResultPage (skor & jumlah benar/salah) UI + interaksi (perhitungan sederhana dengan loop dari data dummy) 
4. Statistik hasil kuis untuk evaluasi QuizResultPage (ringkasan mini) & StatistikPage (halaman tambahan) UI only 

## Fitur Tambahan: Autentikasi (Login REST API + JWT)

Aplikasi menambahkan alur login sederhana dengan REST API publik **DummyJSON** (gratis, tanpa API key):

1. **Login dengan REST API** — `LoginPage` mengirim `POST https://dummyjson.com/auth/login` (username & password). Gagal = pesan kesalahan; sukses = masuk HomePage.
2. **Penyimpanan token (JWT)** — `accessToken` (JWT) dari respons API disimpan di **SharedPreferences** (`lib/services/local_storage_service.dart`).
3. **Akses data dengan Bearer token** — `ProfilePage` memanggil `GET https://dummyjson.com/auth/me` dengan header `Authorization: Bearer <token>` untuk mengambil profil user.
4. **Session tetap aktif** — saat aplikasi dibuka kembali, SplashPage memeriksa token: ada token → langsung HomePage (tanpa login ulang), tidak ada → LoginPage.
5. **Logout** — tombol Logout di ProfilePage menghapus token dari SharedPreferences, lalu kembali ke LoginPage.
6. **Registrasi akun lokal** — "Belum punya akun? Daftar di sini" di LoginPage membuka form pendaftaran (nama, username, password). Akun disimpan di tabel `users` (SQLite) lalu langsung login. Saat login, akun API dicek lebih dulu, baru akun lokal (hibrid); profil akun lokal dibaca dari SQLite.

Akun demo DummyJSON: **emilys / emilyspass** (token berlaku ±60 menit; setelah itu profil menampilkan "Session tidak valid" → Logout lalu login ulang).

## Daftar Halaman

1. SplashPage (halaman pembuka) - hanya logo MBQ dan teks "Tekan dimana saja untuk lanjut kerjakan quiz"; menekan di mana saja pada layar masuk ke daftar kuis. Background biru tua-navy dengan teks putih (invert).
2. HomePage (Quiz List) - logo MBQ, daftar kuis beserta kategori, jumlah soal, dan durasi; ikon akses ke Statistik. Halaman wajib.
3. QuizDetailPage - judul, badge kategori, deskripsi, jumlah soal, durasi, dan tombol "Mulai Kuis". Halaman wajib.
4. QuestionPage - teks soal, kartu opsi jawaban (menyesuaikan 3 tipe soal), navigasi soal sebelumnya/berikutnya, dan timer countdown 20 detik per soal (merah + tebal pada 2 detik terakhir). Halaman wajib.
5. QuizResultPage - skor, jumlah benar/salah, ringkasan hasil, dan mini-statistik; tombol kembali ke beranda. Halaman wajib.
6. StatistikPage (halaman tambahan) - rekap nilai per kuis dalam bentuk bar sederhana untuk evaluasi belajar.
7. LoginPage - form username & password; login via REST API POST (DummyJSON); gagal = pesan kesalahan; sukses = token (JWT) disimpan lalu masuk HomePage.
8. ProfilePage - data profil user diambil dengan Bearer token (GET /auth/me); berisi tombol Logout yang menghapus token/session.

## Data Dummy (Tema: Quiz Sejarah Umum)

Seluruh data dummy bertema Quiz Sejarah Umum (tokoh, tempat, penemuan, dan peristiwa penting dalam sejarah dunia dan Indonesia).

Quiz Sejarah Umum Umum 10 menit 6 soal campuran: 4 pilihan ganda, 1 benar/salah, 1 esai Sejarah Indonesia Indonesia 
5 menit 5 soal benar/salah Sejarah Dunia Dunia 15 menit 3 soal esai

## Cara Menjalankan

```bash
flutter doctor                              # cek kesiapan lingkungan
flutter pub get                             # unduh dependency
flutter run                                 # jalankan di emulator/perangkat Android
flutter run -d chrome --web-port=9123       # atau di Chrome (pakai port tetap!)
```

> **Catatan Chrome:** gunakan `--web-port=9123` (port tetap). Port yang berubah tiap run membuat browser menganggapnya situs berbeda, sehingga penyimpanan (nama user, token login, kuis buatan sendiri) terlihat hilang saat debug dijalankan ulang. Di emulator Android data selalu tersimpan di perangkat.
