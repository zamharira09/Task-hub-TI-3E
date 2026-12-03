# Changelog Perubahan Project — TaskHub TI-3E

Dokumen ini mencatat seluruh perbaikan UI, alur aplikasi, keamanan, konfigurasi platform, dan pengujian yang diterapkan pada project **TaskHub TI-3E**.

---

## 1. Tampilan & Pengalaman Pengguna (UI/UX)

- **Identitas & Hero Beranda**
  - [lib/widgets/home/kbiz_hero_header.dart](lib/widgets/home/kbiz_hero_header.dart): mengganti ikon lingkaran di top bar menjadi logo kotak membulat khas **TaskHub** (`#0284C7`, `Icons.task_alt_rounded`), menyelaraskan warna atas `#082032` (serta pada `lib/main.dart`, `lib/screens/home_screen.dart`, `web/index.html`, dan `web/manifest.json`), menambahkan slider 3 foto kelas otomatis dengan `PageView.builder`, menghapus tautan `"Lihat Semua Tugas >"`, serta menonaktifkan aksi klik pada ikon kiri dan badge `TI-3E`/`Admin` di bilah atas agar hanya pencarian dan lonceng notifikasi yang interaktif.
  - [lib/widgets/home/kbiz_pocket_card.dart](lib/widgets/home/kbiz_pocket_card.dart): mengganti ikon lama dengan thumbnail pass kelas `TI-3E · SEM 5` (`_ClassPassThumbnail`, dilengkapi `FittedBox` & `Flexible` agar bebas overflow), serta menghapus tombol ganda di bagian bawah kartu.
- **Bagian `Kalender Akademik` Resmi PNL di Beranda**
  - [lib/data/academic_calendar_data.dart](lib/data/academic_calendar_data.dart): menambahkan jadwal resmi **Kalender Akademik Politeknik Negeri Lhokseumawe (T.A. 2025/2026 – 2026/2027)** untuk semester **Ganjil 26/27**, **Genap 25/26**, dan **Ganjil 25/26**, lengkap dengan `compactTitle`, pengelompokan bulan, penentuan semester aktif otomatis, dan seleksi agenda terdekat (`getHomeHighlights`).
  - [lib/widgets/academic/academic_date_leaf.dart](lib/widgets/academic/academic_date_leaf.dart) & [lib/widgets/home/urgent_deadline_timeline.dart](lib/widgets/home/urgent_deadline_timeline.dart): menampilkan kartu putih **Kalender Akademik** (`Resmi PNL`) sejajar dengan grid pintasan Beranda menggunakan blok kalender mini (`AcademicDateLeaf`) bernuansa `#082032` / `#DC2626` / `#0284C7`, judul ringkas 2 baris bebas terpotong, pita atas yang dapat diketuk untuk membuka kalender penuh, dan pembersihan parameter usang pada pemanggil ([lib/widgets/home/home_tab_body.dart](lib/widgets/home/home_tab_body.dart)).
  - [lib/screens/academic_calendar_screen.dart](lib/screens/academic_calendar_screen.dart): halaman **Kalender Akademik PNL** lengkap yang dapat dibuka dengan mengetuk agenda kalender di Beranda, dilengkapi tab semester, sorotan **AGENDA BERIKUTNYA**, dan daftar kronologis yang dikelompokkan per bulan.
- **Stabilitas Keyboard, Layar Masuk, & Nav Bar**
  - [lib/screens/auth_screen.dart](lib/screens/auth_screen.dart) & [web/index.html](web/index.html): mencegah celah navy/pergeseran viewport saat keyboard muncul di mobile browser (`interactive-widget=resizes-content`, `lockRootScroll`, dan `LayoutBuilder`).
  - [lib/widgets/home/home_bottom_nav_bar.dart](lib/widgets/home/home_bottom_nav_bar.dart): memperluas area sentuh tombol `+` (Admin) agar seluruh lingkaran menerima tap, serta memperbaiki padding bawah agar tidak terjadi *double bottom inset*.
  - [lib/widgets/info/info_header.dart](lib/widgets/info/info_header.dart): menghapus padding atas ganda yang bertumpuk dengan `SafeArea`.
  - [lib/widgets/dialogs/avatar_picker_modal.dart](lib/widgets/dialogs/avatar_picker_modal.dart): menerapkan gradasi dua warna (`color1` ke `color2`) pada pilihan avatar.

---

## 2. Perbaikan Bug Kritis & Stabilitas Layar

- **Crash Navigasi Modal (`Navigator.of(...).context`)**
  - Memperbaiki pola pengambilan `BuildContext` milik `Navigator` sebelum `Navigator.pop()` yang memicu error pada:
    - [lib/widgets/dialogs/notification_center_modal.dart](lib/widgets/dialogs/notification_center_modal.dart) (tap item pengingat),
    - [lib/widgets/dialogs/task_detail_modal.dart](lib/widgets/dialogs/task_detail_modal.dart) (tombol **Edit**, **Rekap**, dan **Hapus** milik Admin; sekaligus menyatukan helper `isOverdue`/`isUrgent` ke `TaskFilterHelper` serta menambahkan `SingleChildScrollView` + `SafeArea`),
    - [lib/screens/home_screen.dart](lib/screens/home_screen.dart) (`_showReportTaskPicker` saat memilih tugas untuk rekap).
- **Error `IntrinsicHeight` saat Pencarian di Beranda**
  - [lib/widgets/home/home_task_list_builder.dart](lib/widgets/home/home_task_list_builder.dart): mengganti `ListView.builder(shrinkWrap: true)` menjadi `Column` agar aman saat dirender di dalam `IntrinsicHeight` pada Beranda.
  - [lib/widgets/home/home_tab_body.dart](lib/widgets/home/home_tab_body.dart): kolom pencarian di Beranda kini menyaring langsung dari seluruh `allTasks` (tidak ikut tersembunyi oleh filter aktif di Tab Tugas).
- **Penanganan Error Async, Loading, & Scroll**
  - [lib/screens/home_screen.dart](lib/screens/home_screen.dart) & [lib/screens/profile_screen.dart](lib/screens/profile_screen.dart): membungkus pengambilan data profil Firestore dengan `try/catch` agar halaman tidak macet di skeleton loading, menambah layar error + tombol **Coba Lagi** saat stream gagal, memperbarui *pull-to-refresh* agar me-reload profil, dan mengamankan batas indeks avatar (`clamp`).
  - [lib/widgets/dialogs/edit_profile_modal.dart](lib/widgets/dialogs/edit_profile_modal.dart) & [lib/widgets/dialogs/forgot_password_modal.dart](lib/widgets/dialogs/forgot_password_modal.dart): menambahkan scroll, validasi inline (tidak tertimpa modal), indikator loading anti double-tap, dan sinkronisasi `updateDisplayName` ke Firebase Auth.
  - [lib/widgets/dialogs/send_email_reminder_modal.dart](lib/widgets/dialogs/send_email_reminder_modal.dart): menambahkan `SingleChildScrollView`, penyesuaian warna dark mode pada chip penerima, dan pratinjau subjek dinamis sesuai judul & mata kuliah tugas.
  - [lib/widgets/dialogs/urgent_deadline_dialog.dart](lib/widgets/dialogs/urgent_deadline_dialog.dart): mencegah overflow pada judul serta menampilkan ringkasan `+ N tugas mendesak lainnya` bila lebih dari 2 tugas.

---

## 3. Alur Aplikasi, Sinkronisasi Data, & Filter

- **Tombol Back Android (`PopScope`)**
  - [lib/screens/auth_screen.dart](lib/screens/auth_screen.dart): tombol Back saat form terbuka kembali dulu ke layar Welcome.
  - [lib/screens/home_screen.dart](lib/screens/home_screen.dart): tombol Back membersihkan kolom pencarian dulu atau mengembalikan tab ke **Beranda** sebelum keluar aplikasi.
- **Alur Login, Daftar, Logout, & Validasi Sesi**
  - [lib/screens/auth_screen.dart](lib/screens/auth_screen.dart) & [lib/widgets/dialogs/confirm_logout_dialog.dart](lib/widgets/dialogs/confirm_logout_dialog.dart): menyinkronkan opsi **"Ingat Saya"** (`remember_me_enabled`) agar email tetap diingat hanya jika dicentang dan bersih saat logout jika tidak dicentang; mereset validasi form & password saat pindah mode Masuk ↔ Daftar; melengkapi pesan error `FirebaseAuthException`; serta menangkap `rootNavigator` sebelum dialog ditutup saat logout.
  - [lib/widgets/auth/auth_form_section.dart](lib/widgets/auth/auth_form_section.dart): menambahkan `TextInputAction.next` / `done` dan submit otomatis lewat tombol Enter / Done keyboard.
  - [lib/screens/splash_screen.dart](lib/screens/splash_screen.dart): menambahkan pengecekan `user.reload()` (timeout 5 detik) dan otomatis sign-out jika akun dihapus/dinonaktifkan di server.
- **Konsistensi Filter, Badge, Pengingat, & Rekap**
  - [lib/services/task_service.dart](lib/services/task_service.dart) & [lib/screens/home_screen.dart](lib/screens/home_screen.dart): stream tugas membaca seluruh dokumen koleksi `tasks` (termasuk dokumen tanpa `createdAt`) lalu mengurutkan menurut `deadline`, serta fallback `effectiveSubject` ke `'Semua'` apabila chip mata kuliah terpilih tidak lagi tersedia.
  - [lib/widgets/home/kbiz_pocket_card.dart](lib/widgets/home/kbiz_pocket_card.dart), [lib/widgets/profile/profile_stats_row.dart](lib/widgets/profile/profile_stats_row.dart), & [lib/widgets/home/home_tab_body.dart](lib/widgets/home/home_tab_body.dart): menyamakan hitungan `Tertunda` (> 24 jam) vs `Mendesak / Terlewat`, menyamakan badge notifikasi di seluruh tab, dan mengubah label stat profil menjadi `Belum Selesai`.
  - [lib/models/task_model.dart](lib/models/task_model.dart), [lib/screens/home_screen.dart](lib/screens/home_screen.dart), & [lib/widgets/profile/profile_settings_options.dart](lib/widgets/profile/profile_settings_options.dart): mengaktifkan evaluasi `reminderTiming` (`1_hari`, `3_jam`, `1_jam`, `saat_deadline`) melalui pengingat berkala tiap 60 detik saat aplikasi terbuka untuk Mahasiswa (preferensi profil & pengingat disimpan per UID), membuat pencocokan NIM pada `isCompletedForUser` menjadi *case-insensitive*, dan menyembunyikan opsi notifikasi siswa di Profil Admin.
  - [lib/screens/add_task_screen.dart](lib/screens/add_task_screen.dart) & [lib/widgets/task/add_task_form_card.dart](lib/widgets/task/add_task_form_card.dart): mengaktifkan pengiriman email pembaruan pada mode edit jika switch diaktifkan, menampilkan dialog konfirmasi tenggat lewat saat edit, serta menjaga validasi custom subject yang hanya berisi spasi ([lib/widgets/task/task_subject_selector.dart](lib/widgets/task/task_subject_selector.dart)).
  - [lib/screens/task_report_screen.dart](lib/screens/task_report_screen.dart), [lib/widgets/reports/student_report_list.dart](lib/widgets/reports/student_report_list.dart), [lib/models/student_model.dart](lib/models/student_model.dart), & [lib/widgets/reports/report_header_card.dart](lib/widgets/reports/report_header_card.dart): menghapus daftar 27 nama statis sehingga rekapitulasi kelas hanya menampilkan akun **Mahasiswa TI-3E yang benar-benar terdaftar** di Firestore (`buildRegisteredStudents`), membaca dokumen tugas secara live dari stream, mencocokkan status selesai lewat UID/NIM akun, memperbaiki tampilan kosong saat pencarian (`Mahasiswa Tidak Ditemukan`), mengirim pengingat email ke seluruh siswa terdaftar yang belum mengumpulkan, membatasi toggle status hanya untuk Admin, dan mencegah overflow chip mata kuliah.
  - [lib/data/schedule_data.dart](lib/data/schedule_data.dart) & [lib/widgets/schedule/schedule_section.dart](lib/widgets/schedule/schedule_section.dart): menyamakan nama `'Sistem Pengambilan Keputusan & SIM-SIG'`, memperbarui status kelas tiap menit dengan `Timer.periodic`, dan menghitung mata kuliah unik pada ringkasan harian.
  - [lib/widgets/task_card_widget.dart](lib/widgets/task_card_widget.dart) & [lib/widgets/dialogs/task_sort_filter_modal.dart](lib/widgets/dialogs/task_sort_filter_modal.dart): menambah SnackBar konfirmasi saat tap lingkaran checklist dan menambah opsi urut `Nama Tugas (Z - A)`.
  - Menghapus 2 file widget tak terpakai (`lib/widgets/schedule_info_widget.dart` dan `lib/widgets/dialogs/email_service_config_modal.dart`).

---

## 4. Keamanan, Konfigurasi Android/Web, Ikon, & Pengujian

- **Layanan Email & Konfigurasi Firebase** ([lib/services/email_notification_service.dart](lib/services/email_notification_service.dart), [lib/firebase_options.dart](lib/firebase_options.dart)):
  - Menambahkan HTML-escaping untuk konten tugas, timeout HTTP 20 detik, dukungan `--dart-define-from-file=dart_defines.json` untuk kredensial email (`BREVO_API_KEY`, `RESEND_API_KEY`, `EMAIL_OWNER_ADDRESS`, `EMAIL_WEBHOOK_URL`, `EMAIL_WEBHOOK_TOKEN`) dan konfigurasi Firebase (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET`, `FIREBASE_MEASUREMENT_ID`), menyiapkan template [dart_defines.example.json](dart_defines.example.json) + [.vscode/launch.json](.vscode/launch.json) + [.gitignore](.gitignore) tanpa menyimpan secret/API key di source code, pengiriman `bcc` untuk banyak penerima, serta penanganan error jaringan terpusat.
- **Firestore Security Rules** ([firestore.rules](firestore.rules)):
  - Menambahkan aturan server-side RBAC untuk membatasi `create`/`delete` tugas hanya untuk `Admin`, membatasi update oleh `Mahasiswa` hanya ke field `completedBy`, serta mencegah perubahan `role`/`email` oleh user sendiri. *(Perlu di-deploy ke Firebase Console → Firestore Rules).*
- **Platform Android, Web, & Ikon Aplikasi**:
  - [android/app/build.gradle.kts](android/app/build.gradle.kts), [MainActivity.kt](android/app/src/main/kotlin/id/ac/pnl/taskhub/ti3e/MainActivity.kt), & [android/key.properties.example](android/key.properties.example): mengubah `namespace` dan `applicationId` dari template `com.example.*` ke `id.ac.pnl.taskhub.ti3e` serta menyiapkan konfigurasi release signing berbasis `android/key.properties` (otomatis fallback ke `debug` jika `key.properties` belum dibuat).
  - [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml): menambahkan `<uses-permission android:name="android.permission.INTERNET" />` dan label `TaskHub TI-3E`.
  - [android/app/src/main/res/drawable/launch_background.xml](android/app/src/main/res/drawable/launch_background.xml) & [android/app/src/main/res/drawable-v21/launch_background.xml](android/app/src/main/res/drawable-v21/launch_background.xml): mengganti layar launch ke `#082032`.
  - [web/index.html](web/index.html), [web/manifest.json](web/manifest.json), [pubspec.yaml](pubspec.yaml): memperbarui judul, nama aplikasi, dan deskripsi ke **TaskHub TI-3E**.
  - Memperbarui seluruh ikon di `web/favicon.png`, `web/icons/Icon-*.png`, dan `android/app/src/main/res/mipmap-*/ic_launcher.png` menjadi logo TaskHub.
- **Pembersihan Kode & Automated Tests**:
  - Membersihkan kode tak terpakai tanpa mengubah perilaku aplikasi (`StudentModel`, `TaskService.setTaskGlobalStatus`, `ThemeService.toggleTheme`, `progress` di `HomeTabBody`, `onBack` di `AuthFormSection`, `onSelectSubject`/`activeFilter` di `MetricsGridWidget`, serta `userNim`/`onAddTask`/`onOpenReports`/`onOpenInfo` di `KbizPocketCard` & `KbizHeroHeader`), dan menstandarkan format kode seluruh `lib/` dan `test/` dengan `dart format`.
  - Menambahkan unit & widget test pada [test/task_logic_test.dart](test/task_logic_test.dart) dan [test/widget_test.dart](test/widget_test.dart).
  - Verifikasi terakhir: `flutter analyze lib/ test/` (`No issues found!`) dan `flutter test` (`All tests passed!`, 14 test case lulus).
