# Pemetaan Octalysis Gamification Framework — MIRAIku

Dokumen ini memetakan seluruh fitur gamifikasi pada aplikasi pembelajaran bahasa Jepang **MIRAIku (JLPT N5)** ke dalam **8 Core Drives Octalysis Framework** (Yu-kai Chou). Dokumentasi ini menjadi landasan teoritis untuk Tugas Akhir serta acuan pengembangan fitur baru.

---

## Ringkasan Keseimbangan Octalysis (White Hat vs. Black Hat & Left Brain vs. Right Brain)

- **White Hat Gamification (Core Drives 1, 2, 3):** Menjadi **fondasi utama** aplikasi MIRAIku. Pengguna dimotivasi oleh makna perjalanan belajar menuju JLPT N5, rasa pencapaian saat menguasai karakter/level baru, dan umpan balik interaktif yang memberdayakan.
- **Black Hat Gamification (Core Drives 6, 7, 8):** Digunakan **secara terukur dan etis** hanya untuk membangun disiplin belajar harian (seperti pengingat streak dan batas nyawa agar pengguna tidak asal menebak), dilengkapi mekanisme pemulihan (beli nyawa dengan XP & perlindungan streak) agar pengguna tidak merasa tertekan.
- **Left Brain / Extrinsic (Core Drives 2, 4, 6):** XP, bintang, koleksi karakter Kana/Kanji, badge, dan syarat buka kunci simulasi.
- **Right Brain / Intrinsic (Core Drives 3, 5, 7):** Latihan menulis coretan (*stroke drawing*), papan peringkat komunitas, dan kejutan hadiah/kuis acak.

---

## Pemetaan Detail 8 Core Drives

### 1. Epic Meaning & Calling (Makna Epik & Panggilan Jiwa)
*Keyakinan bahwa pengguna sedang melakukan sesuatu yang lebih besar dari dirinya atau menjalani misi bermakna menuju kefasihan bahasa Jepang.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Maskot Mochi & Narasi Sambutan (*Okaeri*)** | `lib/features/common/screen_greeting_overlay.dart` | Menyambut pembelajar setiap membuka aplikasi dengan sapaan budaya Jepang (*"Okaeri! Ready to learn?"*, *"Ganbatte!"*) untuk membangun ikatan emosional dalam perjalanan belajar. | Aktif |
| **Dialog Motivasi Pra-Latihan** | `lib/features/learn/screen_learn.dart` | Menampilkan kutipan perjalanan (*"Satu langkah lebih dekat ke Jepang! 🎌"*, *"Perjalanan seribu mil dimulai dengan satu langkah!"*) sebelum memulai kuis. | Aktif |
| **Pencapaian Puncak "Mirai (未来)"** | `lib/features/profile/screen_profile.dart` | Badge pamungkas setelah menamatkan seluruh Unit 1–4 yang memberikan hadiah eksklusif **Avatar Maskot Tingkat Mirai** (*Shogun Mochi* / `premium1.png`) sebagai simbol kelulusan pembelajaran N5. | Aktif |
| **Visi Misi Belajar Harian / Onboarding Goal** | `lib/features/login/screen_welcome.dart` | Mengajak pengguna menetapkan komitmen sebagai pembelajar mandiri menuju kelulusan JLPT N5. | Aktif |
| **Sambutan Budaya Jepang & Identitas Merek pada Gerbang Autentikasi (*Okaerinasai & Hajimemashite*)** | `lib/features/login/screen_auth.dart`, `lib/features/login/widgets/japanese_auth_ornaments.dart`, `lib/core/widgets/miraiku_logo.dart` | Menyambut pengguna sejak layar Masuk (`おかえりなさい` $\leftrightarrow$ `Okaerinasai`) dan Daftar (`はじめまして` $\leftrightarrow$ `Hajimemashite`) dengan chip sapaan bergantian otomatis yang lembut, logo bersama `MiraikuLogo`, maskot Mochi, latar pola gelombang tradisional *Seigaiha (青海波)*, serta stempel Hanko `未来` (*Mirai*), sehingga proses masuk terasa sebagai awal perjalanan budaya yang bermakna tanpa bahasa yang menekan. | Aktif |
| **Kurikulum Unit 1–4 Selaras Format JLPT N5 (*Scaffolded Path to N5*)** | `lib/data/lessons/lesson_models.dart`, `lib/data/lessons/unit1/`–`unit4/` | Menyelaraskan latihan harian Unit 1–4 langsung dengan jenis soal Simulasi JLPT N5 (baca kanji, penulisan, kosakata konteks, tata bahasa, susun kalimat ★, bacaan pendek, dan cari informasi) agar setiap sesi belajar terasa langsung membekali perjalanan menuju kelulusan N5. | Aktif (Unit 1–4) |

---

### 2. Development & Accomplishment (Perkembangan & Pencapaian)
*Dorongan internal untuk membuat kemajuan, mengembangkan keterampilan, mencapai penguasaan (*mastery*), dan mengatasi tantangan.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Experience Points (XP)** | `lib/core/game_manager.dart`, `lib/widgets/top_status_bar.dart` | Pengguna memperoleh +25 XP untuk setiap jawaban benar, +50 XP klaim harian, +200 XP klaim 9 badge pencapaian, dan +500 XP bonus streak 7 hari. | Aktif |
| **Sistem Bintang Bertingkat (1–3 Stars), Kuis Unit, & Layar Ringkasan Pelajaran** | `lib/features/learn/screen_learn.dart`, `lib/features/learn/widgets/structured_lesson_body.dart`, `lib/features/learn/widgets/lesson_summary_view.dart`, `lib/data/lessons/lesson_session_controller.dart`, `lib/data/lessons/unit_quiz_session_controller.dart` | Setiap pelajaran non-kana memiliki 3 sesi bintang bertingkat (*kartu pengantar kosakata + tips tata bahasa + 10–12 latihan berselang-seling*), bilah progres monotonik, Kuis Unit 10 soal campuran berformat Simulasi JLPT N5 tanpa batas waktu dengan umpan balik instan, serta layar ringkasan yang menampilkan perolehan XP, persentase akurasi, streak, dan pencapaian bintang/trofi. | Aktif (Unit 1–4) |
| **10 Achievement Badges** | `lib/features/profile/screen_profile.dart` | Penghargaan visual (+200 XP untuk 9 badge: *Hiragana Master, Katakana Master, Kanji Learner, Alphabet Master, Simulator Pro, Streak 3/7/14/30 Hari*, serta hadiah eksklusif **Avatar Tingkat Mirai** untuk badge puncak *Mirai*). | Aktif |
| **JLPT N5 Readiness Tracker** | `lib/features/tracker/screen_jlpt_tracker.dart` | *Circular progress gauge* (0%–100%) yang menghitung kesiapan ujian N5 secara berbobot (Hiragana 20%, Katakana 20%, Kanji 30%, Unit 1–4 30%). | Aktif |
| **Rapor Hasil Ujian (*Exam Report*: Cincin Target 54/120, Breakdown 2 Bagian, & Delta Skor)** | `lib/features/simulation/simulation_result_screen.dart` (`ScoreRingHero`, `SectionScoreTile`, `ExamActionBar`) | Menampilkan cincin skor kustom dengan penanda batas lulus `54/120` (Bagian 1 Kosakata `/50` & Bagian 2 Tata Bahasa & Membaca `/70`, tanpa Listening), selisih poin ke target, catatan perkiraan skor simulasi, perbandingan skor dengan sesi sebelumnya (`+6` / `-4`), pesan semangat maskot Mochi (*Core Drive 1*), identifikasi otomatis bagian *Terkuat* vs *Perlu latihan*, serta tombol aksi langsung *Tinjau Jawaban* (*Core Drive 2 & 3*). | Aktif |
| **Dashboard Riwayat Ujian & Delta Antar Sesi** | `lib/features/simulation/screen_simulation_history.dart` (`PerformanceSummaryCard`, `ExamHistoryTile`) | Menampilkan skor terbaik dengan penanda target lulus `54/120` (serta dukungan kompatibilitas mundur lencana `Format lama` untuk riwayat v1 `/180`), jumlah sesi selesai, badge level performa suportif (*Perlu Latihan / Hampir Lulus / Lulus Standar / Siap Ujian / Sangat Mahir*), indikator perubahan skor antar sesi berformat sama, penanda sesi terbaik, serta pesan motivasi kontekstual (menggabungkan *Core Drive 2*, *Core Drive 1*, dan *Core Drive 8* secara ringan tanpa tekanan merah berlebihan). | Aktif |
| **Progresi Koleksi Avatar Mochi Bertingkat** | `lib/core/models/avatar_item.dart`, `lib/features/profile/screen_avatar_gallery.dart` | Enam avatar maskot bertingkat dalam 4 rarity (*Umum / Common* 0 & 100 XP, *Langka / Rare* 250 XP, *Epik / Epic* 500 XP, dan *Mirai* eksklusif tamat Unit 1–4) menjadi penanda visual pencapaian belajar yang nyata. | Aktif |
| **Hadiah XP Harian Roda Omikuji** | `lib/features/profile/widgets/omikuji_wheel_sheet.dart`, `lib/features/profile/widgets/omikuji_result_dialog.dart` | Menjamin tambahan +50 hingga +100 XP (rata-rata 70 XP/hari) melalui putaran roda yang diaudit server, disertai animasi hitung naik XP dan sinkronisasi saldo XP di header sebagai dorongan progres harian. | Aktif |
| **Dorongan Konsistensi Belajar Harian (*Random Study Reminders*: 少しずつ)** | `lib/core/random_reminder_scheduler.dart`, `lib/core/localization/app_localizations.dart` | Mengajak pengguna menjaga kebiasaan belajar langkah demi langkah (*"少しずつ • Sedikit demi sedikit"*, *"Uji ingatanmu"*, *"Kosakata baru menunggu"*) melalui satu pengingat singkat per hari yang langsung membuka tab **Belajar** saat diketuk. | Aktif |

---

### 3. Empowerment of Creativity & Feedback (Pemberdayaan Kreativitas & Umpan Balik)
*Ketika pengguna terlibat dalam proses kreatif, mencoba berbagai kombinasi, memilih jalur belajar, dan langsung melihat hasil/umpan balik dari tindakan mereka.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Kanvas Latihan Menulis Aksara (*Stroke Drawing Canvas*)** | `lib/features/kana/kana_stroke_practice_sheet.dart`, `lib/features/kana/screen_kana.dart` | *Pop-up mengambang* studio latihan coretan dengan header ringkas & bilah progres posisi bagian (*Core Drive 2*), kartu referensi editorial horizontal (animasi GIF urutan guratan atau karakter statis tanpa duplikasi, lengkap dengan **Furigana** + Romaji + arti untuk Kanji N5), serta kanvas persegi *genkouyoushi* 1:1 dengan pen *bold* responsif (`14 px`, langsung membentuk garis sejak goresan pertama), garis panduan putus-putus, *toggle* panduan bayangan (*ghost trace*), tombol *Hapus (Clear)* berlabel, dan *haptic feedback* ringan. | Aktif |
| **Umpan Balik Instan Multi-Sensorik & Panel Geser (*Slide-Up Feedback Panel*)** | `lib/features/learn/screen_exercise.dart`, `lib/features/learn/widgets/lesson_feedback_panel.dart`, `lib/core/sound_manager.dart`, `lib/widgets/shake_widget.dart` | Panel umpan balik geser ke atas langsung setelah menekan *Periksa* atau *Lompati* (warna semantik hijau/kuning/merah sesuai token desain), menampilkan jawaban benar dan penjelasan 1 baris dalam bahasa aplikasi, disertai suara (`benar.mp3`/`salah.mp3`/`victory.mp3`) dan *haptic feedback*. | Aktif |
| **11 Jenis Latihan Interaktif, Kartu Balik, & Kontrol Romaji Bertahap** | `lib/features/learn/widgets/`, `lib/data/lessons/romaji_policy.dart`, `lib/features/profile/screen_settings.dart` | Mendukung interaksi ketuk-saja yang variatif (*kartu balik kosakata baru*, *tips tata bahasa*, *pilih arti*, *baca kanji*, *penulisan*, *rumpang*, *susun kalimat / penanda ★*, *cocokkan pasangan*, *dialog rumpang*, *bacaan singkat*, dan *cari informasi*), serta kebijakan romaji bertahap per unit (`tapToPeek` di Unit 3–4 dan sakelar global *Tampilkan romaji* di Pengaturan) yang memberdayakan pembelajar pemula tanpa menghambat kemandirian baca aksara Jepang. | Aktif (Unit 1–4) |
| **Pilihan Replay Tahapan Bintang, Tandai Ragu, & Review Pembahasan Per Bagian** | `lib/widgets/path_node.dart`, `lib/features/simulation/screen_simulation_test.dart`, `lib/features/simulation/simulation_review_screen.dart` | Pengguna bebas memilih tahapan bintang (1, 2, atau 3), menandai soal ragu-ragu (ikon bendera) pada strip nomor selama simulasi, serta meninjau pembahasan dwibahasa (ID/EN) dikelompokkan per bagian (*Bagian 1 Kosakata* & *Bagian 2 Tata Bahasa & Membaca*) dengan filter Semua/Salah/Benar. | Aktif |
| **Ekspresi Identitas & Umpan Balik Buka Kunci Avatar** | `lib/features/profile/screen_avatar_gallery.dart`, `lib/core/widgets/user_avatar.dart` | Pengguna bebas berekspresi dengan memilih avatar Mochi yang telah dimiliki atau kembali ke inisial nama kapan saja, dilengkapi pratinjau besar, animasi kilau buka kunci (*reduce-motion aware*), dan umpan balik suara instan (`victory.mp3` / `benar.mp3`). | Aktif |
| **Umpan Balik Validasi Real-Time & Checklist Kata Sandi Interaktif** | `lib/features/login/screen_auth.dart`, `lib/features/profile/screen_change_password.dart`, `lib/core/widgets/password_rules_checklist.dart` | Memberikan umpan balik visual langsung saat pengguna menyusun akun/kata sandi baru (indikator kekuatan 3 bar, centang syarat real-time, dan penjelasan inline ramah saat karakter terlarang ditolak) sehingga pengguna merasa terbantu dan memegang kendali penuh tanpa frustrasi. | Aktif |

---

### 4. Ownership & Possession (Kepemilikan & Penguasaan Koleksi)
*Dorongan di mana pengguna merasa memiliki sesuatu, sehingga secara alami ingin meningkatkan, melindungi, dan melengkapi koleksinya.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Koleksi Kartu Aksara (Hiragana, Katakana, Kanji)** | `lib/features/kana/screen_kana.dart`, `lib/core/game_manager.dart` | Grid karakter (104 Hiragana, 104 Katakana, 68 Kanji N5) yang berubah warna dan status menjadi *"LEARNED / SELESAI"* saat dipelajari, memicu efek *collection completion*. | Aktif |
| **Ekonomi XP (*Virtual Currency*)** | `lib/core/game_manager.dart`, `lib/core/repository/avatar_repository.dart`, `lib/features/simulation/screen_simulation.dart`, `lib/features/profile/screen_profile.dart` | XP yang dikumpulkan menjadi aset milik pengguna yang dapat dibelanjakan untuk membeli Nyawa (150 XP), **Streak Shield / Omamori** (300 XP), membuka kunci & tiket ujian Simulasi JLPT N5 (1.500 XP / 100 XP), serta mengoleksi **Avatar Maskot Mochi** (100–500 XP, divalidasi atomik di server). | Aktif |
| **Koleksi Avatar Maskot Mochi (*Collectible Avatars*)** | `lib/features/profile/screen_avatar_gallery.dart`, `lib/core/widgets/user_avatar.dart`, `supabase/migrations/20261123_avatars.sql`, `supabase/migrations/20261125_avatars_fix_and_tiers.sql` | Akun baru mulai dengan fallback inisial nama (tanpa avatar bawaan). Pengguna dapat mengklaim *Matcha Mochi* (`common`) secara gratis sekali per akun, membuka 4 avatar berbayar permanen lintas 3 tingkat (`Onsen Mochi` 100 XP, `Gold Mochi` 250 XP, `Sakura Mochi` & `Ninja Mochi` 500 XP) dengan XP yang divalidasi atomik di server, serta membuka *Shogun Mochi* (`mirai`) secara eksklusif dari Pencapaian Mirai. Avatar yang dipakai tampil konsisten di Profil, Edit Profil, Pengaturan, dan Papan Peringkat. | Aktif |
| **Personalisasi Profil & Riwayat Ujian** | `lib/features/profile/screen_edit_profile.dart`, `lib/features/profile/screen_settings.dart`, `lib/features/simulation/screen_simulation_history.dart` | Kepemilikan identitas pembelajar melalui avatar Mochi koleksi / inisial nama, nama tampilan, bio, serta arsip 10 riwayat skor simulasi terakhir. | Aktif |
| **Daftar "Kata Baru Dipelajari" pada Ringkasan Pelajaran** | `lib/features/learn/widgets/lesson_summary_view.dart`, `lib/data/lessons/lesson_session_controller.dart` | Menampilkan chip kosakata Jepang (kanji/kana + arti) yang baru saja dikuasai dalam sesi pelajaran pada layar ringkasan agar pembelajar merasakan kepemilikan kosa kata baru secara nyata. | Aktif (Unit 1–4) |

---

### 5. Social Influence & Relatedness (Pengaruh Sosial & Keterkaitan)
*Elemen sosial yang mencakup perbandingan kemampuan, kompetisi sehat, apresiasi, dan rasa kebersamaan dengan pembelajar lain.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Peringkat Global (*Global Leaderboard*)** | `lib/features/leaderboard/screen_leaderboard.dart` | Menampilkan Top 20 pembelajar berdasarkan XP dan hari streak, lengkap dengan Podium Top 3 (Emas, Perak, Perunggu) untuk memicu kompetisi sehat. | Aktif |
| **Sticky User Rank Banner** | `lib/features/leaderboard/screen_leaderboard.dart` | Banner tetap di bagian bawah layar peringkat yang menunjukkan posisi, XP, dan streak pengguna saat ini dibandingkan komunitas. | Aktif |

---

### 6. Scarcity & Impatience (Kelangkaan & Ketidaksabaran)
*Dorongan menginginkan sesuatu karena jumlahnya terbatas, eksklusif, atau belum dapat diakses saat ini.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Sistem Nyawa (*Hearts*) & Cooldown Regenerasi** | `lib/core/game_manager.dart`, `lib/widgets/top_status_bar.dart` | Maksimal 5 nyawa dengan waktu pemulihan 20 menit per 1 nyawa. Membuat setiap kesempatan menjawab menjadi berharga dan mencegah *brute-force guessing*. | Aktif |
| **Pembukaan Konten Bertahap (*Progressive Unlocking*)** | `lib/features/learn/screen_learn.dart` | Level berikutnya dan Unit 2, 3, 4 terkunci (`NodeStatus.locked`) hingga pengguna menuntaskan syarat bintang dan Ujian Unit sebelumnya. | Aktif |
| **Gerbang Eksklusif Simulasi JLPT N5 (1.500 XP)** | `lib/features/simulation/screen_simulation.dart` | Mode Simulasi JLPT N5 dikunci di awal dan membutuhkan 1.500 XP untuk dibuka, menjadikannya *milestone* bergengsi yang dinanti pengguna. | Aktif |
| **Tingkatan Kelangkaan Avatar Mochi (*Ethical 4-Tier Rarity*)** | `lib/core/models/avatar_item.dart`, `lib/features/profile/screen_avatar_gallery.dart` | Avatar dikelompokkan dalam 4 tingkat kelangkaan: **Umum / Common** (hijau lembut: `free1.png` Gratis, `premium5.png` 100 XP), **Langka / Rare** (biru indigo: `premium3.png` 250 XP), **Epik / Epic** (ungu: `premium2.png` & `premium4.png` masing-masing 500 XP), dan tingkat puncak khas merek **Mirai** (oranye-emas bergradasi: `premium1.png`, tidak bisa dibeli dengan XP dan hanya terbuka setelah menamatkan seluruh Unit 1–4 Learning Path / klaim Pencapaian Mirai). | Aktif |
| **Batas Putaran Harian Roda Omikuji (1x/Hari UTC & Hitung Mundur 00:00 UTC)** | `supabase/migrations/20261129_daily_omikuji_utc.sql`, `lib/core/repository/omikuji_repository.dart`, `lib/features/profile/widgets/daily_omikuji_card.dart` | Jatah putaran dibatasi secara ringan 1x per tanggal UTC server (`(NOW() AT TIME ZONE 'UTC')::DATE`, constraint `UNIQUE(user_id, claim_date)`), dilengkapi hitung mundur *real-time* tabular (`Reset dalam HH:MM:SS`) berbasis offset waktu server (`server_now`) menuju `00:00 UTC` yang otomatis membuka kembali kartu saat mencapai nol (*appointment dynamic* yang sehat dan tahan manipulasi jam perangkat). | Aktif |

---

### 7. Unpredictability & Curiosity (Ketidakpastian & Rasa Ingin Tahu)
*Dorongan untuk terus terlibat karena penasaran terhadap apa yang akan terjadi selanjutnya.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Pengacakan Soal Anti-Repeat & Opsi (*Dynamic Shuffling*)** | `lib/features/learn/screen_exercise.dart`, `lib/data/simulation/simulation_exam_generator.dart`, `lib/features/simulation/screen_simulation_test.dart` | Urutan soal dan pilihan opsi diacak setiap sesi; generator simulasi JLPT N5 memilih 60 soal sesuai komposisi resmi (25 Kosakata + 35 Tata Bahasa & Membaca) sambil memprioritaskan soal yang belum muncul pada percobaan sebelumnya serta menjaga kelompok soal wacana tetap berurutan. | Aktif |
| **Variasi Sapaan Maskot (*Okaeri Greeting*)** | `lib/features/common/screen_greeting_overlay.dart` | Ilustrasi ekspresi Mochi dan pesan sapaan pembuka dipilih secara variatif saat membuka aplikasi. | Aktif |
| **Notifikasi Pengingat Belajar Acak (*Random Study Reminders — Shuffle Bag & Jam Acak*)** | `lib/core/random_reminder_scheduler.dart`, `lib/core/notification_service.dart`, `lib/main.dart` | Aktif secara otomatis selama pengguna memberikan izin notifikasi perangkat (*Allow Notifications*). Menjadwalkan maksimal 1 notifikasi kejutan ramah per hari untuk 7 hari ke depan pada jam acak zona waktu lokal (`09.00–20.00`, berjarak $\ge 90$ menit dari Pengingat Harian) menggunakan mode hemat baterai (`inexactAllowWhileIdle`) dan channel terpisah (`random_study_reminder_channel`) agar tetap dapat diatur lewat pengaturan sistem perangkat. Lima variasi pesan bilingual (ID/EN) diputar dengan pola **Shuffle Bag** (semua 5 pesan muncul sekali sebelum diulang dan tidak pernah muncul dua hari berturut-turut). | Aktif |
| **Roda Omikuji Harian (おみくじ)** | `lib/features/profile/widgets/omikuji_wheel.dart`, `lib/features/profile/widgets/omikuji_wheel_sheet.dart`, `lib/features/profile/widgets/omikuji_result_dialog.dart`, `lib/core/repository/omikuji_repository.dart`, `supabase/migrations/20261129_daily_omikuji_utc.sql` | Mini-game roda 8 irisan bergradasi warna tradisional Jepang (*Kin Gold, Shu-iro Vermilion, Ai-iro Indigo, Hisui Jade, Sakura*) di atas latar gelombang *Seigaiha* dan watermark `運`. Dilengkapi lampu rim yang berkejaran saat berputar, hub tengah bercincin ganda dengan denyut lembut (*idle pulse*), penunjuk bergoyang (*pointer tick*) selaras *haptic*, sorotan irisan pemenang saat berhenti, undian berbobot atomik di server (`claim_daily_omikuji`), serta dialog hasil bergradasi: **大吉 Dai-kichi** (+100 XP + kilau irisan & confetti), **中吉 Chū-kichi** (+85 XP), **小吉 Shō-kichi** (+70 XP), dan **末吉 Sue-kichi** (+50 XP; nilai harapan **70,0 XP/hari**). Bebas hasil negatif/sial (*ethical White-Hat aligned variable reward*). | Aktif |

---

### 8. Loss & Avoidance (Kehilangan & Penghindaran)
*Motivasi untuk bertindak guna menghindari konsekuensi negatif, seperti kehilangan progres atau runtutan belajar yang telah dibangun.*

| Fitur di MIRAIku | Lokasi Implementasi | Penjelasan Mekanisme & Landasan Teori | Status |
| :--- | :--- | :--- | :--- |
| **Streak Shield / Omamori (お守り)** | `lib/core/game_manager.dart` (`buyStreakShieldWithXP`, `_checkDailyStreak`), `lib/features/profile/screen_profile.dart` (`_buyStreakShield`) | Pengguna dapat menyimpan hingga 3 **Streak Shield (Omamori)** seharga 300 XP/shield (1 gratis untuk akun baru). Saat pengguna absen belajar, shield otomatis dikonsumsi untuk melindungi streak agar tidak hangus menjadi 1, menyeimbangkan *Core Drive 8* secara etis tanpa memicu demotivasi (*churn*). | Aktif |
| **Mekanisme Reset Streak Harian** | `lib/core/game_manager.dart` (`_checkDailyStreak`) | Jika pengguna melewatkan hari tanpa membuka aplikasi dan tidak memiliki *Streak Shield* yang cukup, streak harian kembali ke 1 (*sunk-cost loss avoidance*). | Aktif |
| **Home Screen Streak Widget, Pengingat Harian, & Pengingat Acak Etis** | `lib/core/widget_service.dart`, `lib/core/notification_service.dart`, `lib/core/random_reminder_scheduler.dart` | Widget layar utama ponsel, Pengingat Harian di jam pilihan pengguna, serta Pengingat Acak opsional (*"Jaga streak-mu"*) mengingatkan pengguna secara suportif tanpa nada menyalahkan. Jika pengguna sudah menyelesaikan pelajaran/kuis hari itu, pengingat acak untuk sisa hari tersebut otomatis dibatalkan (`markStudiedTodayAndCancelTodayRandomReminder`), dan jadwal otomatis berhenti setelah 7 hari jika aplikasi tidak dibuka (*ethical White-Hat guardrail*). | Aktif |
| **Penalti Pengurangan Nyawa, Remedial Terbatas (Maks 1×), & Tombol Lompati Aman** | `lib/features/learn/screen_exercise.dart`, `lib/data/lessons/lesson_session_controller.dart` | Jawaban salah mengurangi 1 nyawa dan mengulang soal di akhir sesi maksimal 1 kali agar pembelajar tetap belajar tanpa terjebak pengulangan tanpa akhir; tombol *Lompati* menandai soal sebagai salah dan memasukkannya ke remedial akhir **tanpa mengurangi nyawa** sebagai katup pengaman etis untuk soal yang benar-benar belum diketahui. | Aktif |
| **Timer Ujian Berbasis Tenggat (15 Menit Unit Test & 20 + 40 Menit Simulasi)** | `lib/features/learn/screen_exercise.dart`, `lib/features/simulation/simulation_session_engine.dart`, `lib/features/simulation/screen_simulation_test.dart` | Simulasi JLPT N5 menggunakan dua timer tenggat terpisah (20 menit Bagian 1 lalu 40 menit Bagian 2 tanpa akumulasi sisa waktu) yang tetap akurat saat aplikasi di latar belakang, berubah warna peringatan saat mendekati batas, dan mengirim jawaban otomatis bila waktu habis. | Aktif |
| **Peringatan Keluar, Kunci Satu Arah, & Pemulihan Sesi** | `lib/features/learn/screen_exercise.dart`, `lib/features/simulation/screen_simulation_test.dart`, `lib/features/simulation/simulation_session_storage.dart` | Dialog konfirmasi menampilkan jumlah soal kosong sebelum mengunci Bagian 1 menuju Bagian 2; jika simulasi terputus, progres tersimpan lokal sehingga pengguna dapat melanjutkannya selama tenggat belum habis tanpa dipotong tiket 100 XP dua kali. | Aktif |
