# Script Presentasi (VIDEO) MBQ — My Belajar Quiz (UTS Mobile Programming)

> Format: **video, maksimal 8 menit** | 3 pembicara | Gaya: santai tapi nyentuh kode
> Isi nama di bagian `[Nama]` sebelum latihan. Kata-katanya boleh diubah sesuai gaya masing-masing — yang penting poin teknisnya masuk.

---

## Rundown

| # | Bagian | Durasi | Siapa | Poin teknis utama |
|---|--------|--------|-------|-------------------|
| 1 | Pembukaan & struktur project | 1:00 | Anggota 1 | Struktur folder, tanpa package |
| 2 | Demo: Splash → Home → Detail | 2:00 | Anggota 1 | StatelessWidget, GestureDetector, Navigator.push, constructor posisional, Stack+Positioned |
| 3 | Demo: Halaman soal (bagian inti) | 2:30 | Anggota 2 | StatefulWidget, setState, Map jawaban, Timer, AnimatedContainer, widget reusable |
| 4 | Demo: Hasil + statistik | 1:30 | Anggota 3 | Loop hitung skor, kasus bagi nol, Stack+MediaQuery, tiga pop, Expanded(flex) |
| 5 | Pembagian tugas + penutup | 1:00 | Anggota 3 | — |

## Peta file kode yang ditunjuk per bagian

> Ini panduan **potongan kode apa yang muncul di layar** saat narasi sampai di poinnya. Rekam layar VS Code-nya, lalu sisipkan/cut singkat (10–15 detik) — nggak perlu baca baris per baris.

| Bagian | File | Bagian kodenya yang di-highlight |
|---|---|---|
| 1 | `lib/main.dart` + struktur folder `lib/` | `runApp` → `MaterialApp` + `ThemeData`; sekilas pohon folder (models, data, pages, widgets, theme) |
| 1 (fondasi) | `lib/models/quiz.dart`, `lib/data/dummy_data.dart`, `lib/theme/mbq_colors.dart` | Class `Quiz` + constructor posisional; satu objek dummy; `const Color mbqNavy` |
| 2 | `lib/pages/splash_page.dart` | `GestureDetector` yang membungkus seluruh body → `Navigator.push` ke HomePage |
| 2 | `lib/pages/home_page.dart` + `lib/widgets/quiz_card.dart` | Tiga `QuizCard` ditulis manual (tanpa ListView); `GestureDetector` di dalam QuizCard |
| 2 | `lib/pages/quiz_detail_page.dart` | Constructor `const QuizDetailPage(this.quiz, {super.key})`; `Stack` + `Positioned` badge kategori |
| 3 | `lib/pages/question_page.dart` | Field state (`_answers`, `_remainingSeconds`); `setState` di onTap kartu; `_startTimer()` + `cancel()` di `dispose()`; method `_buildAnswerArea()` |
| 3 | `lib/widgets/answer_option_card.dart` | `AnimatedContainer` + `Duration(milliseconds: 200)`; kartu murni tampilan tanpa callback |
| 4 | `lib/pages/quiz_result_page.dart` | Loop hitung skor + cek `graded == 0`; tiga `Navigator.pop` di tombol; `MediaQuery` diameter lingkaran |
| 4 | `lib/widgets/stat_bar.dart` | Dua `Expanded` dengan `flex: value` vs `flex: 100 - value` |

**Aturan main biar 8 menit kejam:**
- Nyebut kode **cukup sampai nama widget + alasannya**, jangan baca baris per baris.
- **Rekam per bagian** (bukan satu take) — salah ngomong tinggal ulang bagiannya, nggak ngulang dari awal.
- Sebelum rekam: buka duluan semua file yang mau ditunjuk di tab VS Code + emulator yang udah jalan — biar nggak buka-buka folder di rekaman.
- Latihan 2x pakai stopwatch. Kalau total lewat 8 menit, pangkas Bagian 4 dulu (statistik cukup disebut, nggak perlu dibuka).

---

## BAGIAN 1 — Pembukaan & Struktur Project (Anggota 1, ±1 menit)

> **Kode di layar:** struktur folder `lib/` di VS Code, lalu cut singkat ke `main.dart`.

Assalamualaikum, selamat pagi Pak/Bu. Kami dari kelompok [nomor kelompok]. Saya **[Nama Anggota 1]**, terus teman saya **[Nama Anggota 2]** dan **[Nama Anggota 3]**.

Buat UTS Mobile Programming, kami bikin aplikasi kuis bernama **MBQ** — *My Belajar Quiz*. Datanya bertema sejarah umum, ada enam halaman, dan fokus pembangunannya di **UI, layout, dan pemilihan widget** dari materi pertemuan 1 sampai 4.

Sedikit soal struktur project-nya.

*(tunjuk pohon folder `lib/` di VS Code)*

Kami pisah per folder biar gampang dikerjakan bertiga: ada folder **`models`** berisi class `Quiz` dan `Question`, folder **`data`** berisi dummy datanya, folder **`pages`** untuk enam halamannya, folder **`widgets`** untuk komponen yang dipakai ulang, dan **`theme`** untuk konstanta warna.

*(cut singkat ke `main.dart`, tunjuk `MaterialApp` + `ThemeData`)*

Titik masuknya di `main.dart` — di situ tema globalnya di-set, dan semua warna diambil dari satu file konstanta di folder theme.

Satu hal yang mau kami tekankan: aplikasinya **tanpa package tambahan sama sekali** — murni widget bawaan Flutter dari materi — jadi kodenya bisa langsung jalan di mana saja.

Oke, langsung kami demokan ya.

---

## BAGIAN 2 — Splash → Home → Detail (Anggota 1, ±2 menit)

> **Kode di layar:** `splash_page.dart` → `home_page.dart` + `quiz_card.dart` → `quiz_detail_page.dart`, diselingi tampilan emulator.

Ini **SplashPage** — dia `StatelessWidget`, karena nggak punya data yang berubah.

*(cut singkat ke `splash_page.dart`, tunjuk GestureDetector yang bungkus body)*

Tapi lihat di kodenya, seluruh layarnya dibungkus **`GestureDetector`** — makanya teksnya beneran laperatan: tekan *di mana saja* langsung pindah. Aksi ketuknya menjalankan **`Navigator.push`** ke HomePage — navigasi standar dari pertemuan 4.

*(balik ke emulator, tap layar)*

Ini **HomePage**. Datanya diambil dari `dummyQuizzes` di folder data, lalu tiga kartu ini ditulis **manual satu-satu** — sengaja nggak pakai `ListView`, karena dummy-nya memang cuma tiga dan datanya tetap. Tiap kartu itu widget reusable bernama **`QuizCard`**, yang di dalamnya ada `GestureDetector` untuk pindah halaman.

*(tap kartu "Quiz Sejarah Umum")*

Nah, ini halaman **Detail Kuis** — di sini ada konsep penting: **kirim data antar halaman lewat constructor posisional**
*(cut singkat ke `quiz_detail_page.dart`, tunjuk baris constructor)*

Jadi HomePage nggak cuma buka halaman, tapi **ngasih objek `Quiz` utuh**: `QuizDetailPage(quiz)`. Halaman detail tinggal pakai datanya — judul, deskripsi, jumlah soal — tanpa ambil ulang dari mana-mana.

*(balik ke emulator, tunjuk badge)*

Perhatikan juga badge "Umum" di pojok kanan atas kartu biru. Itu dibikin pakai **`Stack` + `Positioned`** — kartunya jadi tumpukan, dan badge ditempel pakai koordinat `top: 0, right: 0`.

Kalau udah mantap, tinggal tekan **Mulai Kuis** — dan halaman berikutnya adalah jantung aplikasi kami. Saya serahkan ke Daniel

---

## BAGIAN 3 — Halaman Soal (Anggota 2, ±2.5 menit)

> **Kode di layar:** `question_page.dart` (banyak dipakai di sini) + `answer_option_card.dart`. Ini bagian paling teknis — boleh lebih sering cut ke kode.

Makasih [Nama]. Jadi ini halaman pengerjaan soal — dan halaman ini **satu-satunya `StatefulWidget`** di aplikasi kami. Kenapa? Karena cuma di sini ada data yang berubah terus: soal yang lagi aktif, jawaban yang dipilih, dan sisa waktu.

*(cut ke `question_page.dart`, tunjuk daftar field state)*

Prinsipnya gini: tiap kali data itu berubah, kami bungkus perubahannya dengan **`setState`**, biar Flutter merender ulang tampilannya.

Yang pertama — **jawaban tersimpan per soal**. Kami pakai satu `Map`: kuncinya nomor soal, nilainya pilihan user — `_answers[indexSoal] = pilihan`.

*(balik ke emulator, tekan "Sebelumnya")*

Jadi coba kalau saya mundur ke soal sebelumnya... lihat, pilihan tadi masih kecentang — karena datanya diambil lagi dari Map itu, bukan disimpan di satu variabel yang ke-reset. User bebas bolak-balik.

*(cut ke `question_page.dart`, tunjuk struktur onTap di halaman vs kartu)*

Soal kartu jawabannya: **`AnswerOptionCard` itu widget reusable yang isinya tampilan doang** — nggak pegang logika. `GestureDetector`-nya dipasang di halaman, siapa punya state. Kenapa dipisah? Karena parameter fungsi di widget belum diajarkan di materi, jadi pola kami: *pemilik state yang nanggepin ketukan, kartu cuma menggambar*.

*(cut ke `answer_option_card.dart`, tunjuk AnimatedContainer)*

Nah, animasinya: kartu itu pakai **`AnimatedContainer`** dengan durasi 200 milidetik —

*(balik ke emulator, tap opsi lain — tunjuk perubahan warna yang halus)*

— jadi ganti warna sama munculnya centang itu mulus, bukan nyantol langsung. Ini di luar materi kami, tapi masih widget inti Flutter tanpa package — dan kami kasih label plus alasan di komentar kodenya.

Kedua, **timer 20 detik per soal**. Ini pakai `Timer.periodic` — tiap detik, `setState` ngurangin satu angka.

*(cut singkat ke `_startTimer()` + `dispose()` di `question_page.dart`)*

Tiap pindah soal dia di-reset ke 20, dan yang penting: di `dispose()` timer-nya di-**`cancel`** — biar nggak ngitung diam-diam setelah halaman ditinggal. Kalau waktu udah mau habis, angkanya berubah merah.

*(tunjuk timer di emulator)*

Ketiga, **tiga tipe soal di satu halaman**. Triknya cuma satu method helper `_buildAnswerArea()`: kalau tipenya pilihan ganda atau benar-salah, render kartu; kalau esai, render `TextField` buat ngetik. Esai sengaja nggak dinilai otomatis — penilaiannya manual.

Terakhir, di soal paling akhir, tombolnya ganti jadi **"Selesai"** — dan itu manggil `Navigator.push` sambil **ngebawa dua data**: objek quiz-nya dan Map jawabannya. Saya tekan sekalian ya...

*(tekan Selesai, lempar ke Anggota 3)*

Inilah hasilnya — selanjutnya [Nama Anggota 3].

---

## BAGIAN 4 — Hasil + Statistik (Anggota 3, ±1.5 menit)

> **Kode di layar:** `quiz_result_page.dart` → `stat_bar.dart`.

Makasih [Nama]. Jadi ini **QuizResultPage** — dia balik lagi ke `StatelessWidget`, karena semua nilainya bisa dihitung dari data yang dikirim tadi.

*(cut ke `quiz_result_page.dart`, tunjuk loop skor)*

Logika hitung skornya sederhana tapi ada poinnya: satu **loop biasa** yang mengecek, jawaban user sama nggak sama kunci jawaban. Yang benar dijumlah, terus skor = benar dibagi jumlah soal yang bisa dinilai, kali seratus.

Nah di sini ada kasus khusus yang kami tangani: kuis **Sejarah Dunia isinya esai semua** — artinya jumlah soal yang bisa dinilai itu **nol**. Kalau langsung dibagi, hasilnya NaN dan aplikasi error. Jadi dicek dulu: kalau nol, tampilnya tanda strip, plus tulisan "dinilai manual". Aplikasi tetap aman.

*(balik ke emulator, tunjuk lingkaran nilai)*

Lingkaran nilai ini dibikin pakai **`Stack`** — teks di atas lingkaran — dan diameternya diambil dari **`MediaQuery`**, jadi proporsional di layar besar maupun kecil.

Tombol **"Kembali ke Beranda"** ini juga ada ceritanya: tumpukan halaman kita sekarang Home → Detail → Soal → Hasil, jadi balik ke Home harus **tiga `Navigator.pop`** berturut-turut. Kodenya kami tulis eksplisit tiga kali, sesuai materi.

*(tap tombol — balik ke Home, terus tap ikon statistik)*

Terakhir, halaman statistik. Bar-nya nggak pakai library chart —

*(cut singkat ke `stat_bar.dart`, tunjuk dua Expanded)*

— murni **dua `Expanded` dengan `flex` yang mengikuti nilai**: nilai 80 berarti flex 80 lawan flex 20. Jadi panjang barnya otomatis proporsional.

Nah terakhir, kami ceritain pembagiannya.

---

## BAGIAN 5 — Pembagian Tugas + Penutup (Anggota 3, ±1 menit)

Kami bertiga bagi tugas per bagian aplikasi — satu file satu penanggung jawab, biar nggak ada konflik:

- **Saya [Nama Anggota 3]** pegang halaman hasil beserta logika skornya, plus jadi quality control seluruh aplikasi: cek overflow di layar kecil, konsistensi warna, sampai screenshot buat laporan.
- **[Nama Anggota 1]** pegang fondasi: model `Quiz` dan `Question`, dummy data, tema warna, terus halaman Splash dan Home.
- **[Nama Anggota 2]** pegang halaman detail dan halaman soal — paling kompleks, karena di situ semua state, timer, dan animasinya.

Penutup: MBQ adalah aplikasi kuis 6 halaman dengan alur satu arah — splash, home, detail, soal, hasil — dibangun murni dari materi pertemuan 1 sampai 4: `Navigator` untuk pindah halaman, constructor untuk kirim data, satu `StatefulWidget` untuk semua interaksi. Beberapa hal di luar materi seperti `Timer` dan `AnimatedContainer` kami pakai seperlunya dan kami tandai di kode lengkap dengan alasannya.

Sekian presentasi dari kami. Terima kasih Pak/Bu, terima kasih sudah menonton.

---

## Tips Rekaman

**Persiapan:**
- [ ] Isi semua `[Nama]` dan nomor kelompok
- [ ] VS Code: buka duluan semua file dari tabel "Peta file kode" di tab terpisah, urutkan sesuai urutan pemaparan
- [ ] Emulator udah jalan & aplikasi dibuka duluan (biar nggak merekam loading)
- [ ] Font emulator & VS Code diperbesar biar kebaca di video
- [ ] Siapkan screenshot cadangan kalau emulator macet pas take

**Pas merekam:**
- [ ] Rekam **per bagian**, satu file video per bagian — gampang diulang kalau salah
- [ ] Bagian yang tampilannya mirip (Splash→Home→Detail vs demo soal) jangan direkam ulang cuma karena salah ucap satu kata — cut di edit aja
- [ ] Cek audio dulu 30 detik sebelum rekam serius (mic nyala, nggak berisik)
- [ ] Jangan nengok teks kata per kata — hafalkan alurnya, teks cuma jaring pengaman

**Pas ngecut/montase:**
- [ ] Sisipkan potongan kode 10–15 detik pas narasi nyebutnya (panduannya di tabel "Peta file kode")
- [ ] Cek durasi total hasil gabungan ≤ 8 menit
