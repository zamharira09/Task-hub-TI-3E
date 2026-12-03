class ClassData {
  static String _readFirstNonEmpty(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = (data[key] ?? '').toString().trim();
      if (value.isNotEmpty && value != '-') return value;
    }
    return '';
  }

  /// Mengekstrak nama pengguna dari beberapa kemungkinan key field Firestore.
  static String extractName(Map<String, dynamic> data) =>
      _readFirstNonEmpty(data, const ['name', 'nama', 'displayName']);

  /// Mengekstrak NIM dari beberapa kemungkinan key field Firestore (termasuk legacy uppercase).
  static String extractNim(Map<String, dynamic> data) =>
      _readFirstNonEmpty(data, const ['nim', 'NIM', 'nimMahasiswa', 'npm']);

  static bool hasValidNim(String? nim) {
    final normalized = (nim ?? '').trim();
    return normalized.isNotEmpty && normalized != '-';
  }

  static String formatStudentSubtitle(Map<String, String> mhs) {
    final nim = (mhs['nim'] ?? '').trim();
    if (hasValidNim(nim)) return 'NIM: $nim';
    final email = (mhs['email'] ?? '').trim();
    return email.isNotEmpty ? 'NIM belum diisi • $email' : 'NIM belum diisi';
  }

  /// Mengecek apakah dokumen pengguna di Firestore kosong atau ditandai terhapus.
  static bool isMarkedDeleted(Map<String, dynamic> data) {
    if (data.isEmpty) return true;
    if (data['deleted'] == true || data['isDeleted'] == true) return true;
    final status = (data['status'] ?? '').toString().trim().toLowerCase();
    return status == 'deleted' || status == 'inactive';
  }

  /// Benar jika dokumen merepresentasikan akun Mahasiswa TI-3E aktif (bukan Admin/kosong/terhapus).
  static bool isActiveStudentDoc(Map<String, dynamic> data) {
    if (isMarkedDeleted(data)) return false;
    final role = (data['role'] ?? 'Mahasiswa').toString().trim().toLowerCase();
    if (role == 'admin') return false;
    return extractName(data).isNotEmpty ||
        extractNim(data).isNotEmpty ||
        _readFirstNonEmpty(data, const ['email', 'Email']).isNotEmpty;
  }

  /// Menyusun daftar mahasiswa kelas TI-3E secara dinamis hanya dari akun terdaftar (non-Admin).
  static List<Map<String, String>> buildRegisteredStudents(
    Map<String, Map<String, dynamic>> registeredUsers,
  ) {
    final students = <Map<String, String>>[];

    for (final entry in registeredUsers.entries) {
      final data = entry.value;
      if (!isActiveStudentDoc(data)) continue;

      final rawName = extractName(data);
      final rawNim = extractNim(data);
      final rawEmail = _readFirstNonEmpty(data, const ['email', 'Email']);

      final fallbackName = rawEmail.contains('@')
          ? rawEmail.split('@').first
          : 'Mahasiswa TI-3E';

      students.add({
        'uid': entry.key,
        'nama': rawName.isNotEmpty ? rawName : fallbackName,
        'nim': rawNim.isNotEmpty ? rawNim : '-',
        'email': rawEmail,
      });
    }

    students.sort((a, b) {
      final nameCmp = a['nama']!.toLowerCase().compareTo(
        b['nama']!.toLowerCase(),
      );
      if (nameCmp != 0) return nameCmp;
      return a['nim']!.compareTo(b['nim']!);
    });

    for (var i = 0; i < students.length; i++) {
      students[i] = {
        ...students[i],
        'no': '${i + 1}',
      };
    }

    return students;
  }

  /// Menghitung frekuensi setiap NIM valid agar NIM duplikat tidak saling memalsukan status.
  static Map<String, int> countNormalizedNims(
    List<Map<String, String>> students,
  ) {
    final counts = <String, int>{};
    for (final mhs in students) {
      final nimLower = (mhs['nim'] ?? '').trim().toLowerCase();
      if (!hasValidNim(nimLower)) continue;
      counts[nimLower] = (counts[nimLower] ?? 0) + 1;
    }
    return counts;
  }

  /// Benar jika paling banyak satu akun aktif di [registeredUsers] memakai [nim].
  static bool isNimUniqueInUsers(
    Map<String, Map<String, dynamic>> registeredUsers,
    String nim,
  ) {
    final lowerTarget = nim.trim().toLowerCase();
    if (!hasValidNim(lowerTarget)) return false;
    var matches = 0;
    for (final entry in registeredUsers.entries) {
      if (isMarkedDeleted(entry.value)) continue;
      if (extractNim(entry.value).toLowerCase() == lowerTarget) {
        matches++;
        if (matches > 1) return false;
      }
    }
    return true;
  }

  /// Mengecek apakah mahasiswa terdaftar [mhs] sudah menandai tugas selesai di [completedBy].
  static bool isStudentCompleted({
    required Map<String, String> mhs,
    required List<String> completedBy,
    bool allowNimMatch = true,
  }) {
    if (completedBy.isEmpty) return false;

    final uid = (mhs['uid'] ?? '').trim();
    final nimLower = (mhs['nim'] ?? '').trim().toLowerCase();

    for (final rawEntry in completedBy) {
      final entry = rawEntry.trim();
      if (entry.isEmpty) continue;
      if (uid.isNotEmpty && entry == uid) return true;
      if (allowNimMatch &&
          hasValidNim(nimLower) &&
          entry.toLowerCase() == nimLower) {
        return true;
      }
    }

    return false;
  }

  /// Mengembalikan entry [completedBy] yang sudah tidak cocok dengan akun aktif mana pun.
  static List<String> findOrphanCompletedEntries({
    required List<String> completedBy,
    required Map<String, Map<String, dynamic>> registeredUsers,
  }) {
    if (completedBy.isEmpty || registeredUsers.isEmpty) return const [];

    final activeUids = <String>{};
    final activeNimsLower = <String>{};

    for (final entry in registeredUsers.entries) {
      final data = entry.value;
      if (isMarkedDeleted(data)) continue;
      final uid = entry.key.trim();
      if (uid.isNotEmpty) activeUids.add(uid);

      final nim = extractNim(data).toLowerCase();
      if (hasValidNim(nim)) activeNimsLower.add(nim);
    }

    if (activeUids.isEmpty && activeNimsLower.isEmpty) return const [];

    final orphans = <String>[];
    for (final rawEntry in completedBy) {
      final trimmed = rawEntry.trim();
      if (trimmed.isEmpty) {
        orphans.add(rawEntry);
        continue;
      }
      final matchesUid = activeUids.contains(trimmed);
      final matchesNim = activeNimsLower.contains(trimmed.toLowerCase());
      if (!matchesUid && !matchesNim) {
        orphans.add(rawEntry);
      }
    }
    return orphans;
  }
}
