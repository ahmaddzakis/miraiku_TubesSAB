// Offline bilingual (ID & EN) legal documents for MIRAIku, decoupled from UI.

enum LegalDocumentType {
  privacyPolicy,
  termsOfService,
}

class LegalSection {
  final String id;
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  const LegalSection({
    required this.id,
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });
}

class LegalDocument {
  final LegalDocumentType type;
  final String title;
  final String version;
  final String lastUpdated;
  final String summary;
  final List<LegalSection> sections;

  const LegalDocument({
    required this.type,
    required this.title,
    required this.version,
    required this.lastUpdated,
    required this.summary,
    required this.sections,
  });
}

class LegalDocumentsRepository {
  LegalDocumentsRepository._();

  static const String developerName = 'Ahmad Dzaki';
  static const String contactEmail = 'ahmaddzaki141@gmail.com';
  static const String effectiveDate = '26 November 2026';

  static LegalDocument getDocument(LegalDocumentType type, String langCode) {
    final bool isId = langCode == 'id';
    switch (type) {
      case LegalDocumentType.privacyPolicy:
        return isId ? _privacyPolicyId : _privacyPolicyEn;
      case LegalDocumentType.termsOfService:
        return isId ? _termsOfServiceId : _termsOfServiceEn;
    }
  }

  // =========================================================================
  // PRIVACY POLICY — BAHASA INDONESIA
  // =========================================================================

  static const LegalDocument _privacyPolicyId = LegalDocument(
    type: LegalDocumentType.privacyPolicy,
    title: 'Kebijakan Privasi',
    version: 'v1.2',
    lastUpdated: effectiveDate,
    summary:
        'Kebijakan ini menjelaskan secara transparan data apa saja yang dikumpulkan MIRAIku, mengapa data tersebut diperlukan, bagaimana data disimpan, dan hak-hak Anda sebagai pengguna.',
    sections: [
      LegalSection(
        id: 'intro',
        title: 'Pendahuluan & Pengelola Aplikasi',
        paragraphs: [
          'MIRAIku adalah aplikasi pembelajaran bahasa Jepang tingkat pemula (JLPT N5) yang dikelola dan dikembangkan oleh $developerName ("kami").',
          'Kami menghargai privasi Anda. Kebijakan Privasi ini berlaku untuk penggunaan aplikasi MIRAIku di perangkat seluler dan desktop sejak $effectiveDate. Dengan membuat akun atau menggunakan aplikasi, Anda memahami praktik pengelolaan data yang dijelaskan di bawah ini.',
        ],
      ),
      LegalSection(
        id: 'data-collected',
        title: 'Data yang Kami Kumpulkan',
        paragraphs: [
          'Kami hanya mengumpulkan dan memproses data yang benar-benar diperlukan agar fitur belajar, sinkronisasi akun, peringkat, dan pengingat dapat berjalan:',
        ],
        bullets: [
          'Data Akun: alamat email, nama tampilan, bio (opsional), foto profil (opsional jika Anda mengunggahnya), ID pengguna, serta informasi profil dasar dari Google (email, nama, dan foto profil) apabila Anda memilih masuk menggunakan Google Sign-In.',
          'Data Pembelajaran & Gamifikasi: poin XP, jumlah nyawa (hearts) beserta waktu pemulihannya, streak harian dan Streak Shield, progres bintang Unit 1–4, daftar karakter Hiragana, Katakana, dan Kanji yang telah dipelajari, status pencapaian (achievements), catatan klaim hadiah harian, serta riwayat, jawaban, skor, dan durasi simulasi ujian JLPT N5.',
          'Data Preferensi & Teknis Lokal: pilihan tema (terang/gelap), bahasa aplikasi (Indonesia/Inggris), preferensi efek suara, status dan jam pengingat belajar harian, jadwal pengingat belajar acak lokal (otomatis aktif saat izin notifikasi perangkat diizinkan, maksimal 1 notifikasi per hari antara 09.00–20.00), zona waktu perangkat (untuk menjadwalkan pengingat lokal sesuai waktu setempat), status konektivitas jaringan (untuk sinkronisasi otomatis saat kembali online), serta angka streak untuk Home Screen Widget di perangkat Anda.',
          'Log Infrastruktur Server: aplikasi klien MIRAIku tidak menyertakan SDK analitik maupun pelaporan crash pihak ketiga. Namun, penyedia backend kami (Supabase) secara otomatis mencatat log akses keamanan standar (seperti waktu autentikasi, alamat IP, dan status permintaan API) untuk menjaga keamanan layanan dan mencegah penyalahgunaan.',
          'Izin Perangkat: akses internet (autentikasi, sinkronisasi, peringkat, unggah foto profil), izin notifikasi lokal, alarm terjadwal, dan getaran (jika Anda mengizinkan notifikasi perangkat untuk pengingat belajar harian dan pengingat belajar acak), serta akses galeri foto hanya saat Anda memilih mengganti foto profil.',
          'Yang TIDAK Kami Kumpulkan: MIRAIku tidak menampilkan iklan pihak ketiga, tidak menjual data perilaku ke jaringan iklan, dan tidak mengakses lokasi GPS maupun kontak perangkat Anda.',
        ],
      ),
      LegalSection(
        id: 'purpose',
        title: 'Tujuan Penggunaan Data',
        paragraphs: [
          'Data yang kami kumpulkan digunakan semata-mata untuk:',
        ],
        bullets: [
          'Menyediakan layanan belajar bahasa Jepang, menyimpan progres, dan menyinkronkan data belajar Anda antar perangkat.',
          'Menampilkan nama tampilan, foto profil (jika ada), XP, dan streak pada fitur Peringkat Global (Leaderboard).',
          'Menjadwalkan notifikasi pengingat belajar (pengingat harian pada jam pilihan Anda maupun pengingat acak maksimal 1 kali sehari saat izin notifikasi perangkat aktif) secara lokal di perangkat Anda.',
          'Menjaga keamanan akun, memverifikasi identitas saat login, penggantian kata sandi, atau penghapusan akun, serta mencegah penyalahgunaan layanan.',
        ],
      ),
      LegalSection(
        id: 'consent',
        title: 'Dasar Pemrosesan & Persetujuan',
        paragraphs: [
          'Kami memproses data pribadi Anda berdasarkan persetujuan sah yang Anda berikan saat mendaftar akun, menggunakan fitur aplikasi, atau memberikan izin perangkat (seperti izin notifikasi dan pemilihan foto), serta karena diperlukan untuk menjalankan layanan aplikasi yang Anda gunakan.',
          'Anda dapat menarik persetujuan untuk fitur opsional kapan saja—misalnya menonaktifkan pengingat harian di menu Pengaturan, menonaktifkan izin notifikasi atau saluran Pengingat Belajar di pengaturan sistem perangkat, menghapus foto profil di menu Edit Profil, atau menghapus akun Anda.',
        ],
      ),
      LegalSection(
        id: 'storage',
        title: 'Penyimpanan & Pemrosesan Data',
        paragraphs: [
          'Penyimpanan Lokal (Offline-First): MIRAIku menyimpan cache progres belajar, preferensi tampilan, dan antrean sinkronisasi secara lokal di perangkat Anda (SharedPreferences) agar aplikasi tetap responsif dan dapat digunakan saat koneksi internet tidak tersedia.',
          'Penyimpanan Cloud & Transfer Data Lintas Negara (Supabase): data akun, metadata progres belajar, data peringkat (tabel profil), dan foto profil yang Anda unggah diproses dan disimpan melalui infrastruktur cloud terkelola milik Supabase (Autentikasi, Basis Data, dan Storage) yang dapat berlokasi di luar wilayah Indonesia. Pemrosesan dan transfer data tersebut dilakukan dengan enkripsi transmisi serta perlindungan yang sesuai dengan ketentuan UU PDP.',
          'Catatan: pengingat belajar (harian dan acak) serta Home Screen Widget diproses langsung secara lokal di perangkat Anda.',
        ],
      ),
      LegalSection(
        id: 'sharing',
        title: 'Pembagian Data kepada Pihak Ketiga',
        paragraphs: [
          'Kami tidak pernah menjual, menyewakan, atau memperdagangkan data pribadi Anda kepada pihak ketiga mana pun.',
          'Data hanya diproses oleh penyedia infrastruktur yang diperlukan untuk mengoperasikan aplikasi:',
        ],
        bullets: [
          'Supabase: sebagai penyedia autentikasi akun, basis data progres/peringkat, dan penyimpanan foto profil.',
          'Google (Google Sign-In): hanya apabila Anda memilih masuk atau mendaftar menggunakan akun Google.',
          'Pengguna Lain (Peringkat Global): nama tampilan, foto profil (jika diunggah), total XP, dan streak Anda dapat terlihat oleh pengguna MIRAIku lain di halaman Peringkat Global.',
        ],
      ),
      LegalSection(
        id: 'retention',
        title: 'Masa Penyimpanan & Penghapusan Data',
        paragraphs: [
          'Data akun dan progres belajar Anda disimpan selama akun Anda tetap aktif agar Anda dapat melanjutkan pembelajaran kapan saja. Data cache lokal pada perangkat dibersihkan saat Anda keluar (logout) dari akun atau menghapus aplikasi.',
          'Anda dapat menghapus akun secara permanen dan langsung dari dalam aplikasi melalui menu Pengaturan > Akun > Hapus Akun (dengan mengetik kata konfirmasi "delete" dan melakukan verifikasi ulang identitas).',
          // TODO(legal-retention): Pastikan apakah proyek Supabase menggunakan fitur automated backups dan sesuaikan klausul masa retensi cadangan infrastruktur jika diperlukan.
          'Setelah proses penghapusan selesai, akun autentikasi, seluruh progres belajar, koleksi avatar, riwayat klaim harian, profil peringkat global (Leaderboard), foto profil di server, serta seluruh data lokal di perangkat Anda langsung dihapus secara permanen dan tidak dapat dipulihkan.',
        ],
      ),
      LegalSection(
        id: 'user-rights',
        title: 'Hak Anda atas Data Pribadi',
        paragraphs: [
          'Bagi pengguna di Indonesia, pemrosesan data pribadi Anda tunduk pada Undang-Undang Nomor 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP). Anda memiliki hak untuk:',
        ],
        bullets: [
          'Mendapatkan kejelasan informasi mengenai identitas pengelola, tujuan pengumpulan, dan penggunaan data pribadi Anda.',
          'Mengakses dan memperoleh salinan data pribadi Anda yang tersimpan.',
          'Memperbarui atau melengkapi data profil Anda secara langsung melalui menu Pengaturan > Edit Profil.',
          'Menghapus akun dan seluruh data pribadi Anda secara langsung dan permanen di dalam aplikasi melalui menu Pengaturan > Akun > Hapus Akun.',
          'Menarik kembali persetujuan pemrosesan data pribadi Anda sewaktu-waktu (misalnya mematikan notifikasi atau menghapus akun).',
        ],
      ),
      LegalSection(
        id: 'security',
        title: 'Keamanan Data',
        paragraphs: [
          'Kami menerapkan langkah pengamanan teknis yang wajar untuk melindungi data Anda, termasuk komunikasi terenkripsi (HTTPS/TLS) dengan server, autentikasi terkelola oleh Supabase tanpa menyimpan kata sandi dalam bentuk teks biasa di perangkat, serta kewajiban verifikasi ulang identitas sebelum mengubah kata sandi atau menghapus akun secara permanen.',
          'Meskipun kami berupaya menjaga keamanan data Anda sebaik mungkin, tidak ada metode transmisi internet atau penyimpanan elektronik yang 100% bebas risiko. Jagalah kerahasiaan kata sandi dan perangkat Anda.',
        ],
      ),
      LegalSection(
        id: 'children',
        title: 'Privasi Anak di Bawah Umur',
        paragraphs: [
          'MIRAIku dapat digunakan oleh pelajar dari berbagai usia. Jika Anda belum mencapai usia dewasa menurut hukum yang berlaku (termasuk di bawah 18 tahun sesuai UU PDP di Indonesia), penggunaan aplikasi dan pemberian data pribadi harus dilakukan dengan persetujuan serta pengawasan orang tua atau wali.',
          'Jika orang tua atau wali mengetahui bahwa anak di bawah umur memberikan data pribadi tanpa persetujuan, silakan hubungi $contactEmail agar kami dapat segera menghapus data tersebut.',
        ],
      ),
      LegalSection(
        id: 'changes',
        title: 'Perubahan Kebijakan Privasi',
        paragraphs: [
          'Kami dapat memperbarui Kebijakan Privasi ini dari waktu ke waktu untuk menyesuaikan dengan pembaruan fitur aplikasi atau perubahan peraturan yang berlaku.',
          'Setiap pembaruan akan disertai perubahan nomor versi dan tanggal "Terakhir diperbarui" di bagian atas dokumen ini. Kami menganjurkan Anda meninjau halaman ini secara berkala.',
        ],
      ),
      LegalSection(
        id: 'contact',
        title: 'Kontak',
        paragraphs: [
          'Jika Anda memiliki pertanyaan, masukan, atau permintaan terkait privasi dan data pribadi Anda, silakan hubungi kami:',
        ],
        bullets: [
          'Pengembang / Pengelola: $developerName',
          'Email: $contactEmail',
          'Tanggal Berlaku: $effectiveDate',
        ],
      ),
    ],
  );

  // =========================================================================
  // PRIVACY POLICY — ENGLISH
  // =========================================================================

  static const LegalDocument _privacyPolicyEn = LegalDocument(
    type: LegalDocumentType.privacyPolicy,
    title: 'Privacy Policy',
    version: 'v1.2',
    lastUpdated: effectiveDate,
    summary:
        'This policy transparently explains what data MIRAIku collects, why it is needed, how it is stored, and your privacy rights as a user.',
    sections: [
      LegalSection(
        id: 'intro',
        title: 'Introduction & App Operator',
        paragraphs: [
          'MIRAIku is a beginner-level Japanese language learning application (JLPT N5) developed and operated by $developerName ("we", "us", or "our").',
          'We respect your privacy. This Privacy Policy applies to your use of MIRAIku on mobile and desktop devices effective $effectiveDate. By creating an account or using the app, you acknowledge the data practices described below.',
        ],
      ),
      LegalSection(
        id: 'data-collected',
        title: 'Data We Collect',
        paragraphs: [
          'We only collect and process data that is strictly necessary to deliver learning features, account sync, leaderboards, and optional study reminders:',
        ],
        bullets: [
          'Account Data: email address, display name, optional bio, optional profile photo (if you choose to upload one), user ID, and basic Google profile details (email, name, profile image) if you sign in with Google Sign-In.',
          'Learning & Gamification Data: XP points, hearts and recovery timestamps, daily streaks and Streak Shields, Unit 1–4 progress stars, learned Hiragana, Katakana, and Kanji characters, achievements, daily reward claim timestamps, and JLPT N5 mock exam history (answers, scores, and duration).',
          'Preferences & Local Technical Data: theme mode (light/dark), app language (English/Indonesian), sound effects toggle, daily reminder toggle and time, local random study reminder schedule (automatically active when device notification permission is granted, at most 1 notification per day between 09:00–20:00 local time), device timezone (to schedule local reminders accurately), network connectivity status (to resume offline sync automatically), and streak count for the on-device Home Screen Widget.',
          'Server Infrastructure Logs: the MIRAIku client app does not integrate third-party analytics or crash reporting SDKs. However, our backend provider (Supabase) automatically records standard security and request logs (such as authentication timestamps, IP addresses, and API request status) to keep the service secure and prevent abuse.',
          'Device Permissions: internet access (authentication, cloud sync, leaderboard, avatar upload), local notifications, scheduled alarms, and vibration (when you allow device notifications for daily and random study reminders), plus on-demand photo library access only when you pick a new profile picture.',
          'What We Do NOT Collect: MIRAIku does not display third-party ads, does not sell behavioral data to ad networks, and does not access your GPS location or device contacts.',
        ],
      ),
      LegalSection(
        id: 'purpose',
        title: 'How We Use Your Data',
        paragraphs: [
          'We use your data solely to:',
        ],
        bullets: [
          'Deliver Japanese language lessons, track your progress, and synchronize learning state across sessions and devices.',
          'Display your display name, profile photo (if set), XP, and streak on the Global Leaderboard.',
          'Schedule local daily reminders (when enabled) and random study reminders (automatically active while device notifications are allowed).',
          'Protect account security, verify your identity during sign-in, password changes, or account deletion, and prevent misuse.',
        ],
      ),
      LegalSection(
        id: 'consent',
        title: 'Legal Basis & Consent',
        paragraphs: [
          'We process your personal data based on your consent when registering an account, using app features, or granting optional device permissions (such as notifications or photo selection), as well as to perform the learning service you requested.',
          'You may withdraw consent for optional features at any time—for example, by disabling daily reminders in Settings, disabling notifications or the Study Reminders channel in your device system settings, removing your profile photo in Edit Profile, or deleting your account.',
        ],
      ),
      LegalSection(
        id: 'storage',
        title: 'Data Storage & Processing',
        paragraphs: [
          'Local Storage (Offline-First): MIRAIku caches your learning progress, preferences, and pending sync queue locally on your device (SharedPreferences) so the app responds instantly and remains usable offline.',
          'Cloud Storage & Cross-Border Transfers (Supabase): your account credentials, synced learning metadata, leaderboard profile entry, and uploaded profile photo are processed and stored on Supabase’s managed cloud infrastructure (Authentication, Database, and Storage), which may be located outside Indonesia. Such processing and transfers use encrypted transport and safeguards aligned with Indonesia’s Personal Data Protection Law (UU PDP).',
          'Note: study reminders (daily and random) and the Home Screen Widget run locally on your device.',
        ],
      ),
      LegalSection(
        id: 'sharing',
        title: 'Data Sharing with Third Parties',
        paragraphs: [
          'We never sell, rent, or trade your personal data to any third party.',
          'Data is processed only through essential service providers required to operate the app:',
        ],
        bullets: [
          'Supabase: provides authentication, database storage for progress/leaderboard profiles, and profile photo storage.',
          'Google (Google Sign-In): used only if you choose to sign in or sign up with your Google account.',
          'Other Users (Global Leaderboard): your display name, profile photo (if set), total XP, and streak may be visible to other MIRAIku learners on the Global Leaderboard.',
        ],
      ),
      LegalSection(
        id: 'retention',
        title: 'Data Retention & Deletion',
        paragraphs: [
          'Your account and learning data are retained while your account remains active so you can resume learning anytime. Local cached data on your device is cleared when you sign out or uninstall the application.',
          'You can permanently delete your account directly inside the app via Settings > Account > Delete Account (by typing the lowercase confirmation word "delete" and re-verifying your identity).',
          // TODO(legal-retention): Confirm whether automated Supabase infrastructure backups are enabled on your project plan and adjust backup retention wording if needed.
          'Once deletion completes, your authentication record, all learning progress, avatar collection, daily claim history, Global Leaderboard profile, uploaded profile photo on the server, and all local data on your device are permanently erased and cannot be recovered.',
        ],
      ),
      LegalSection(
        id: 'user-rights',
        title: 'Your Privacy Rights',
        paragraphs: [
          'For users in Indonesia, personal data processing is governed by Law No. 27 of 2022 on Personal Data Protection (UU PDP). You have the right to:',
        ],
        bullets: [
          'Receive clear information about the app operator, purposes of collection, and how your data is used.',
          'Access and request a copy of your stored personal data.',
          'Correct or update your profile details directly via Settings > Edit Profile.',
          'Permanently delete your account and personal data directly inside the app via Settings > Account > Delete Account.',
          'Withdraw your consent at any time (such as turning off notifications or deleting your account).',
        ],
      ),
      LegalSection(
        id: 'security',
        title: 'Data Security',
        paragraphs: [
          'We apply reasonable technical safeguards to protect your data, including encrypted data transmission (HTTPS/TLS), managed authentication via Supabase without storing plaintext passwords on your device, and mandatory identity re-verification before changing your password or permanently deleting your account.',
          'While we strive to protect your information, no method of internet transmission or electronic storage is 100% risk-free. Please keep your password and device secure.',
        ],
      ),
      LegalSection(
        id: 'children',
        title: 'Children’s Privacy',
        paragraphs: [
          'MIRAIku is designed for general learners. If you are under the legal age of majority in your jurisdiction (including under 18 years old under Indonesia’s Personal Data Protection Law), you may only use the app and provide personal data with the consent and supervision of a parent or legal guardian.',
          'If a parent or guardian believes a minor has provided personal data without consent, please contact $contactEmail so we can promptly remove it.',
        ],
      ),
      LegalSection(
        id: 'changes',
        title: 'Changes to This Policy',
        paragraphs: [
          'We may update this Privacy Policy from time to time to reflect app improvements or legal requirements.',
          'Any update will revise the version number and "Last updated" date at the top of this document. We encourage you to review this page periodically.',
        ],
      ),
      LegalSection(
        id: 'contact',
        title: 'Contact Us',
        paragraphs: [
          'If you have questions, feedback, or requests regarding your privacy or personal data, please contact us:',
        ],
        bullets: [
          'Developer / Operator: $developerName',
          'Email: $contactEmail',
          'Effective Date: $effectiveDate',
        ],
      ),
    ],
  );

  // =========================================================================
  // TERMS OF SERVICE — BAHASA INDONESIA
  // =========================================================================

  static const LegalDocument _termsOfServiceId = LegalDocument(
    type: LegalDocumentType.termsOfService,
    title: 'Syarat & Ketentuan',
    version: 'v1.2',
    lastUpdated: effectiveDate,
    summary:
        'Syarat & Ketentuan ini mengatur penggunaan aplikasi pembelajaran bahasa Jepang MIRAIku. Harap baca dengan saksama sebelum menggunakan layanan kami.',
    sections: [
      LegalSection(
        id: 'acceptance',
        title: 'Penerimaan Syarat',
        paragraphs: [
          'Dengan mengunduh, mendaftar akun, atau menggunakan aplikasi MIRAIku yang dikelola oleh $developerName ("kami"), Anda menyetujui untuk terikat oleh Syarat & Ketentuan ini serta Kebijakan Privasi kami yang berlaku sejak $effectiveDate.',
          'Jika Anda tidak menyetujui sebagian atau seluruh ketentuan ini, mohon untuk tidak menggunakan aplikasi MIRAIku.',
        ],
      ),
      LegalSection(
        id: 'service-description',
        title: 'Deskripsi Layanan',
        paragraphs: [
          'MIRAIku adalah aplikasi pembelajaran bahasa Jepang tingkat pemula (JLPT N5) berbasis gamifikasi. Layanan mencakup materi Hiragana, Katakana, Kanji dasar, kosakata, tata bahasa dasar, kuis interaktif, latihan menulis huruf, pelacak kesiapan belajar, peringkat global (Leaderboard), pengingat belajar harian, serta latihan simulasi ujian.',
          'Kami dapat menambah, memperbarui, atau menyesuaikan konten dan fitur pembelajaran dari waktu ke waktu demi meningkatkan kualitas aplikasi.',
        ],
      ),
      LegalSection(
        id: 'account-responsibility',
        title: 'Akun & Tanggung Jawab Pengguna',
        paragraphs: [
          'Untuk menyimpan dan menyinkronkan progres belajar, Anda dapat membuat akun menggunakan email dan kata sandi atau masuk melalui Google Sign-In.',
        ],
        bullets: [
          'Anda bertanggung jawab menjaga kerahasiaan kata sandi serta keamanan perangkat yang digunakan untuk mengakses akun Anda.',
          'Anda bertanggung jawab atas seluruh aktivitas yang terjadi di bawah akun Anda.',
          'Gunakan nama tampilan, bio, dan foto profil yang sopan dan tidak melanggar hak pihak lain.',
          'Pengguna di bawah usia dewasa menurut hukum yang berlaku harus menggunakan aplikasi dengan persetujuan dan pengawasan orang tua atau wali.',
        ],
      ),
      LegalSection(
        id: 'acceptable-use',
        title: 'Penggunaan yang Diperbolehkan & Dilarang',
        paragraphs: [
          'MIRAIku disediakan untuk keperluan belajar bahasa Jepang secara pribadi dan non-komersial. Anda dilarang untuk:',
        ],
        bullets: [
          'Memanipulasi poin XP, streak, nyawa, skor simulasi, atau peringkat global melalui cara tidak sah, skrip otomatis, atau eksploitasi sistem.',
          'Melakukan peretasan, reverse engineering, dekompilasi, atau upaya mengganggu keamanan dan stabilitas server maupun aplikasi.',
          'Mengunggah foto profil atau menggunakan nama/bio yang melanggar hukum, mengandung ujaran kebencian, pornografi, pelecehan, atau meniru identitas orang lain.',
          'Menyalin, mendistribusikan ulang, atau menjual materi aplikasi untuk tujuan komersial tanpa izin tertulis dari $developerName.',
        ],
      ),
      LegalSection(
        id: 'virtual-items',
        title: 'Item Virtual (XP, Nyawa, & Streak Shield)',
        paragraphs: [
          'Fitur gamifikasi dalam MIRAIku—termasuk poin XP, nyawa (hearts), Streak Shield, bintang, lencana pencapaian (achievements), dan item atau status virtual lainnya—merupakan elemen pembelajaran semata.',
        ],
        bullets: [
          'Seluruh item virtual tidak memiliki nilai uang nyata (monetary value).',
          'Item virtual tidak dapat ditukar dengan uang tunai, tidak dapat diuangkan kembali, dan tidak dapat dijual atau dipindahtangankan ke akun lain.',
          'Kami berhak menyesuaikan jumlah, aturan perolehan, atau penyeimbangan item virtual sewaktu-waktu demi menjaga keadilan dan kualitas pembelajaran.',
        ],
      ),
      LegalSection(
        id: 'intellectual-property',
        title: 'Hak Kekayaan Intelektual',
        paragraphs: [
          'Seluruh konten di dalam MIRAIku—termasuk materi soal, struktur pembelajaran, maskot Mochi, ilustrasi, antarmuka, aset audio, merek, dan kode sumber—merupakan kekayaan intelektual milik $developerName atau pemegang lisensi yang sah.',
          'Kami memberikan lisensi terbatas, non-eksklusif, tidak dapat dipindahtangankan, dan dapat dicabut untuk menggunakan aplikasi hanya bagi keperluan belajar pribadi Anda.',
        ],
      ),
      LegalSection(
        id: 'jlpt-disclaimer',
        title: 'Penafian Simulasi Ujian JLPT',
        paragraphs: [
          'Fitur Simulasi Ujian JLPT N5 di MIRAIku disediakan semata-mata sebagai sarana latihan mandiri untuk membantu Anda berlatih format soal dan manajemen waktu.',
        ],
        bullets: [
          'Simulasi ujian di MIRAIku BUKAN ujian resmi JLPT (Japanese-Language Proficiency Test).',
          'MIRAIku dan $developerName tidak berafiliasi dengan, tidak disponsori oleh, dan tidak disahkan oleh The Japan Foundation maupun Japan Educational Exchanges and Services (JEES).',
          'Skor, predikat, atau status kelulusan pada simulasi di aplikasi tidak menghasilkan sertifikat resmi dan tidak menjamin hasil Anda pada ujian JLPT asli.',
        ],
      ),
      LegalSection(
        id: 'availability-liability',
        title: 'Ketersediaan Layanan & Batasan Tanggung Jawab',
        paragraphs: [
          'MIRAIku disediakan "sebagaimana adanya" (as is) dan "sebagaimana tersedia" (as available). Sebagian fitur belajar dapat digunakan secara offline, namun sinkronisasi cloud, peringkat global, unggah foto profil, perubahan kata sandi, dan penghapusan akun memerlukan koneksi internet.',
          'Kami berupaya menjaga keakuratan materi dan kelancaran aplikasi, tetapi tidak menjamin layanan selalu bebas dari gangguan teknis atau kesalahan. Sejauh diizinkan oleh hukum yang berlaku, $developerName tidak bertanggung jawab atas kerugian tidak langsung, kehilangan data akibat kerusakan perangkat, atau gangguan jaringan di luar kendali kami.',
        ],
      ),
      LegalSection(
        id: 'termination',
        title: 'Penghentian & Penangguhan Akun',
        paragraphs: [
          'Anda dapat berhenti menggunakan MIRAIku kapan saja dengan keluar dari akun (logout) dan menghapus aplikasi, atau menghapus akun beserta seluruh data Anda secara permanen langsung dari dalam aplikasi melalui menu Pengaturan > Akun > Hapus Akun.',
          'Kami berhak menangguhkan atau menghentikan akses akun apabila terjadi pelanggaran berat terhadap Syarat & Ketentuan ini, penyalahgunaan sistem, atau permintaan hukum yang sah.',
        ],
      ),
      LegalSection(
        id: 'changes',
        title: 'Perubahan Syarat & Ketentuan',
        paragraphs: [
          'Kami dapat memperbarui Syarat & Ketentuan ini sewaktu-waktu seiring pengembangan fitur atau penyesuaian hukum. Pembaruan akan ditandai dengan perubahan nomor versi dan tanggal berlaku di bagian atas dokumen ini.',
          'Dengan tetap menggunakan aplikasi setelah pembaruan berlaku, Anda dianggap menyetujui ketentuan terbaru.',
        ],
      ),
      LegalSection(
        id: 'governing-law',
        title: 'Hukum yang Berlaku',
        paragraphs: [
          'Syarat & Ketentuan ini diatur dan ditafsirkan berdasarkan hukum yang berlaku di Republik Indonesia.',
          'Apabila timbul perselisihan terkait penggunaan aplikasi, para pihak sepakat untuk mengupayakan penyelesaian secara musyawarah terlebih dahulu melalui kontak resmi kami sebelum menempuh jalur hukum yang berlaku di Indonesia.',
        ],
      ),
      LegalSection(
        id: 'contact',
        title: 'Kontak',
        paragraphs: [
          'Pertanyaan, laporan penyalahgunaan, atau masukan terkait Syarat & Ketentuan ini dapat dikirimkan ke:',
        ],
        bullets: [
          'Pengembang / Pengelola: $developerName',
          'Email: $contactEmail',
          'Tanggal Berlaku: $effectiveDate',
        ],
      ),
    ],
  );

  // =========================================================================
  // TERMS OF SERVICE — ENGLISH
  // =========================================================================

  static const LegalDocument _termsOfServiceEn = LegalDocument(
    type: LegalDocumentType.termsOfService,
    title: 'Terms of Service',
    version: 'v1.2',
    lastUpdated: effectiveDate,
    summary:
        'These Terms of Service govern your access to and use of the MIRAIku Japanese learning application. Please read them carefully before using our service.',
    sections: [
      LegalSection(
        id: 'acceptance',
        title: 'Acceptance of Terms',
        paragraphs: [
          'By downloading, creating an account in, or using MIRAIku operated by $developerName ("we", "us", or "our"), you agree to be bound by these Terms of Service and our Privacy Policy effective $effectiveDate.',
          'If you do not agree to any part of these terms, please refrain from using MIRAIku.',
        ],
      ),
      LegalSection(
        id: 'service-description',
        title: 'Description of Service',
        paragraphs: [
          'MIRAIku is a gamified beginner-level Japanese language learning app (JLPT N5). Features include Hiragana, Katakana, basic Kanji, vocabulary, foundational grammar, interactive quizzes, character writing practice, a readiness tracker, a Global Leaderboard, local study reminders, and mock exam practice.',
          'We may add, update, or modify learning content and features over time to improve the educational experience.',
        ],
      ),
      LegalSection(
        id: 'account-responsibility',
        title: 'Accounts & User Responsibilities',
        paragraphs: [
          'To store and synchronize your learning progress, you may register with an email and password or sign in via Google Sign-In.',
        ],
        bullets: [
          'You are responsible for safeguarding your password and the security of the device used to access your account.',
          'You are responsible for all activities conducted under your account.',
          'Keep your display name, bio, and profile photo respectful and free from infringement of others’ rights.',
          'Users below the legal age of majority must use the application with parental or guardian consent and supervision.',
        ],
      ),
      LegalSection(
        id: 'acceptable-use',
        title: 'Permitted & Prohibited Conduct',
        paragraphs: [
          'MIRAIku is provided for personal, non-commercial Japanese language learning. You agree not to:',
        ],
        bullets: [
          'Manipulate XP, streaks, hearts, exam scores, or leaderboard rankings through unauthorized tools, automated scripts, or system exploits.',
          'Hack, reverse engineer, decompile, or attempt to disrupt the security or availability of the app or its backend services.',
          'Upload profile photos or use display names/bios that are unlawful, hateful, obscene, harassing, or impersonate another person.',
          'Copy, redistribute, or commercially exploit app content without prior written permission from $developerName.',
        ],
      ),
      LegalSection(
        id: 'virtual-items',
        title: 'Virtual Items (XP, Hearts, & Streak Shields)',
        paragraphs: [
          'Gamification elements inside MIRAIku—including XP points, hearts, Streak Shields, stars, achievement badges, and any other in-app virtual items or statuses—exist solely as educational progress mechanics.',
        ],
        bullets: [
          'Virtual items have no real-world monetary value.',
          'Virtual items cannot be redeemed for cash, refunded, sold, or transferred to another account.',
          'We reserve the right to adjust, rebalance, or update virtual item rules at any time to preserve fair and effective learning.',
        ],
      ),
      LegalSection(
        id: 'intellectual-property',
        title: 'Intellectual Property',
        paragraphs: [
          'All content within MIRAIku—including lessons, quizzes, the Mochi mascot, illustrations, UI design, audio assets, branding, and source code—is the intellectual property of $developerName or its respective licensors.',
          'We grant you a limited, non-exclusive, non-transferable, revocable license to use the app strictly for personal educational purposes.',
        ],
      ),
      LegalSection(
        id: 'jlpt-disclaimer',
        title: 'JLPT Mock Exam Disclaimer',
        paragraphs: [
          'The JLPT N5 Simulation feature in MIRAIku is provided exclusively as an independent self-study practice tool to help learners practice question formats and pacing.',
        ],
        bullets: [
          'Simulations in MIRAIku are NOT an official JLPT (Japanese-Language Proficiency Test) examination.',
          'MIRAIku and $developerName are not affiliated with, sponsored by, or endorsed by The Japan Foundation or Japan Educational Exchanges and Services (JEES).',
          'Scores, grades, or pass statuses obtained in the app do not grant an official certificate and do not guarantee your result on the official JLPT exam.',
        ],
      ),
      LegalSection(
        id: 'availability-liability',
        title: 'Service Availability & Limitation of Liability',
        paragraphs: [
          'MIRAIku is provided on an "as is" and "as available" basis. While core learning works offline, cloud synchronization, the Global Leaderboard, avatar uploads, password changes, and account deletion require an active internet connection.',
          'We strive for accurate content and reliable operation, but we do not guarantee uninterrupted or error-free service. To the maximum extent permitted by applicable law, $developerName is not liable for indirect damages, local data loss caused by device issues, or network outages beyond our control.',
        ],
      ),
      LegalSection(
        id: 'termination',
        title: 'Account Suspension & Termination',
        paragraphs: [
          'You may stop using MIRAIku at any time by signing out and uninstalling the app, or by permanently deleting your account and all associated data directly inside the app via Settings > Account > Delete Account.',
          'We may suspend or terminate access to an account in the event of serious violations of these Terms, system abuse, or valid legal requirements.',
        ],
      ),
      LegalSection(
        id: 'changes',
        title: 'Changes to These Terms',
        paragraphs: [
          'We may revise these Terms of Service from time to time to reflect app updates or legal developments. Revisions will update the version number and effective date at the top of this page.',
          'Continued use of MIRAIku after changes take effect constitutes acceptance of the updated Terms.',
        ],
      ),
      LegalSection(
        id: 'governing-law',
        title: 'Governing Law',
        paragraphs: [
          'These Terms of Service are governed by and construed in accordance with the laws of the Republic of Indonesia.',
          'Any dispute arising from the use of MIRAIku shall first be sought to be resolved amicably through our official contact channel before pursuing formal legal remedies under Indonesian law.',
        ],
      ),
      LegalSection(
        id: 'contact',
        title: 'Contact Us',
        paragraphs: [
          'Questions, abuse reports, or feedback regarding these Terms of Service may be sent to:',
        ],
        bullets: [
          'Developer / Operator: $developerName',
          'Email: $contactEmail',
          'Effective Date: $effectiveDate',
        ],
      ),
    ],
  );
}
