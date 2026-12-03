# TaskHub TI-3E

Aplikasi manajemen tugas, pengingat tenggat waktu, jadwal kuliah, dan rekap pengumpulan untuk kelas **TI-3E — Politeknik Negeri Lhokseumawe** berbasis Flutter dan Firebase.

## Fitur Utama

- **Autentikasi & Peran Pengguna**: Login, pendaftaran Mahasiswa dengan NIM, reset kata sandi, opsi *Ingat Saya*, dan pemisahan fitur antara **Admin** dan **Mahasiswa** ([lib/screens/auth_screen.dart](lib/screens/auth_screen.dart)).
- **Beranda & Kalender Akademik PNL**: Ringkasan status tugas per sub-tab (`Semua Tugas`, `Pending`/`Belum Selesai`, `Mendesak`) dan bagian **Kalender Akademik** resmi Politeknik Negeri Lhokseumawe (T.A. 2025/2026 – 2026/2027) yang menampilkan agenda terdekat di Beranda serta halaman rincian lengkap per semester ([lib/widgets/home/urgent_deadline_timeline.dart](lib/widgets/home/urgent_deadline_timeline.dart), [lib/screens/academic_calendar_screen.dart](lib/screens/academic_calendar_screen.dart)).
- **Daftar & Pengelolaan Tugas**: Pencarian tugas di Beranda maupun Tab Tugas, filter status dan mata kuliah, pengurutan (`Deadline Terdekat/Terjauh`, `Prioritas`, `A-Z`, `Z-A`), checklist personal per akun, serta tambah/edit/hapus tugas oleh Admin ([lib/screens/add_task_screen.dart](lib/screens/add_task_screen.dart)).
- **Rekapitulasi Kelas & Notifikasi Email**: Pantauan pengumpulan mahasiswa TI-3E yang terdaftar secara realtime untuk Admin, disertai kirim pengumuman tugas dan pengingat tenggat via REST API Brevo/Resend ([lib/screens/task_report_screen.dart](lib/screens/task_report_screen.dart), [lib/services/email_notification_service.dart](lib/services/email_notification_service.dart)).
- **Informasi Jadwal Kuliah**: Jadwal mingguan Senin–Jumat dengan penanda otomatis kelas yang sedang berlangsung atau berikutnya ([lib/widgets/schedule/schedule_section.dart](lib/widgets/schedule/schedule_section.dart)).

## Catatan Perubahan

Lihat [CHANGELOG.md](CHANGELOG.md) untuk daftar lengkap pembaruan tampilan, perbaikan bug, alur aplikasi, keamanan, dan pengujian.

## Konfigurasi & Verifikasi

- **Kredensial Firebase & Email (`--dart-define`)**: Tidak ada API key Firebase maupun layanan email yang disimpan di kode sumber. Sebelum menjalankan aplikasi secara lokal, salin [dart_defines.example.json](dart_defines.example.json) menjadi `dart_defines.json` (otomatis ter-ignore Git), isi konfigurasi Firebase (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, dst.) dan kredensial Brevo/Resend/Webhook Anda, lalu jalankan:
  ```bash
  flutter run -d chrome --dart-define-from-file=dart_defines.json
  ```
  *(Atau gunakan konfigurasi `.vscode/launch.json` di VS Code, maupun atur `EMAIL_WEBHOOK_URL` jika memakai backend/Cloud Functions).*
- **Firebase & Android Release**:
  - Deploy aturan Firestore dari [firestore.rules](firestore.rules) ke **Firebase Console → Firestore Database → Rules**.
  - Untuk konfigurasi Android native terpisah, daftarkan package `id.ac.pnl.taskhub.ti3e` di Firebase Console, letakkan `google-services.json` lokal (ter-ignore Git), dan isi `FIREBASE_ANDROID_API_KEY` / `FIREBASE_ANDROID_APP_ID` bila berbeda dari Web.
  - Untuk build rilis Play Store/APK bertanda tangan, salin [android/key.properties.example](android/key.properties.example) menjadi `android/key.properties` dan isi keystore rilis Anda.
- Jalankan analisis statis dan pengujian:
  ```bash
  flutter analyze lib/ test/
  flutter test
  ```
