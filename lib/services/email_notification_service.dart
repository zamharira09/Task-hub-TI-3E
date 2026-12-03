import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';
import '../models/task_model.dart';
import '../utils/subject_helper.dart';

/// Service untuk mengirim notifikasi tugas ke email mahasiswa.
///
/// Konfigurasi kredensial disuntikkan via `--dart-define` / `dart_defines.json`
/// (`EMAIL_WEBHOOK_URL`, `BREVO_API_KEY`, `RESEND_API_KEY`, `EMAIL_OWNER_ADDRESS`)
/// atau kunci kustom via [saveApiKey].
class EmailNotificationService {
  EmailNotificationService._();

  static const String _envResendKey = String.fromEnvironment('RESEND_API_KEY');
  static const String _envBrevoKey = String.fromEnvironment('BREVO_API_KEY');
  static const String _envWebhookUrl = String.fromEnvironment(
    'EMAIL_WEBHOOK_URL',
  );
  static const String _envWebhookToken = String.fromEnvironment(
    'EMAIL_WEBHOOK_TOKEN',
  );

  static const String defaultOwnerEmail = String.fromEnvironment(
    'EMAIL_OWNER_ADDRESS',
    defaultValue: 'zamharira051@student.pnl.ac.id',
  );

  static const String _prefApiKey = 'custom_email_api_key';
  static const String _prefProvider = 'email_provider'; // 'brevo' atau 'resend'
  static const Duration _requestTimeout = Duration(seconds: 20);

  static String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  /// Simpan API Key kustom dari SharedPreferences
  static Future<void> saveApiKey(
    String key, {
    String provider = 'brevo',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefApiKey, key.trim());
    await prefs.setString(_prefProvider, provider);
  }

  /// Ambil API Key kustom tersimpan (kosong jika belum diatur manual)
  static Future<String> getCustomApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_prefApiKey) ?? '').trim();
  }

  /// Ambil API Key aktif (SharedPreferences kustom atau `--dart-define`)
  static Future<String> getApiKey() async {
    final saved = await getCustomApiKey();
    if (saved.isNotEmpty) {
      return saved;
    }
    final provider = await getProvider();
    if (provider == 'resend') {
      return _envResendKey.trim();
    }
    return _envBrevoKey.trim();
  }

  /// Ambil Provider tersimpan
  static Future<String> getProvider() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefProvider) ?? 'brevo';
  }

  /// Mengirimkan notifikasi broadcast ketika ada Tugas Baru atau Pembaruan Tugas oleh Admin
  static Future<EmailSendResult> sendNewTaskBroadcast({
    required Task task,
    bool isUpdate = false,
  }) async {
    try {
      final usersSnap = await FirebaseFirestore.instance
          .collection('users')
          .get(const GetOptions(source: Source.serverAndCache));
      final List<String> targetEmails = [];

      for (var doc in usersSnap.docs) {
        final data = doc.data();
        if (!ClassData.isActiveStudentDoc(data)) continue;
        final email = (data['email'] ?? '').toString().trim();
        if (email.contains('@') && !targetEmails.contains(email)) {
          targetEmails.add(email);
        }
      }

      if (targetEmails.isEmpty) {
        return const EmailSendResult(
          isSuccess: false,
          message: 'Belum ada email akun Mahasiswa yang terdaftar di database.',
          sentCount: 0,
        );
      }

      final prefix = isUpdate ? 'Pembaruan Tugas' : 'Tugas Baru';
      final badgeText = isUpdate ? 'Diperbarui' : 'Tugas Baru';
      final subject = '[TI-3E] $prefix: ${task.subject} - ${task.title}';
      final deadlineStr = SubjectHelper.formatDate(task.deadline);

      final safeTitle = _escapeHtml(task.title);
      final safeSubject = _escapeHtml(task.subject);
      final safeDeadline = _escapeHtml(deadlineStr);
      final safeDesc = task.description.isEmpty
          ? 'Silakan lihat instruksi lengkap di aplikasi.'
          : _escapeHtml(task.description).replaceAll('\n', '<br>');

      final introText = isUpdate
          ? 'Informasi atau batas pengumpulan pada tugas praktikum berikut telah diperbarui di portal kelas:'
          : 'Terdapat tugas praktikum baru yang telah diterbitkan pada portal kelas:';

      final htmlBody =
          '''
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="color-scheme" content="light dark">
  <meta name="supported-color-schemes" content="light dark">
  <title>Notifikasi $badgeText</title>
</head>
<body style="margin: 0; padding: 28px 16px; background-color: #f4f6f8; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: #1e293b; -webkit-font-smoothing: antialiased;">
  <div style="max-width: 520px; margin: 0 auto; background-color: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);">
    
    <!-- Top Branding -->
    <div style="padding: 20px 24px; border-bottom: 1px solid #f1f5f9; background-color: #ffffff;">
      <table style="width: 100%; border-collapse: collapse;">
        <tr>
          <td style="vertical-align: middle;">
            <div style="font-size: 15px; font-weight: 700; color: #0f172a; letter-spacing: -0.2px;">TaskHub TI-3E</div>
            <div style="font-size: 12px; color: #64748b; margin-top: 2px;">Politeknik Negeri Lhokseumawe</div>
          </td>
          <td style="text-align: right; vertical-align: middle;">
            <span style="display: inline-block; font-size: 11px; font-weight: 600; color: #2563eb; background-color: #eff6ff; border: 1px solid #dbeafe; padding: 4px 10px; border-radius: 6px;">$badgeText</span>
          </td>
        </tr>
      </table>
    </div>

    <!-- Main Content -->
    <div style="padding: 28px 24px;">
      <h1 style="margin: 0 0 14px 0; font-size: 18px; font-weight: 700; color: #0f172a; line-height: 1.4;">$safeTitle</h1>
      <p style="margin: 0 0 20px 0; font-size: 14px; line-height: 1.6; color: #475569;">
        Halo Mahasiswa TI-3E,<br>
        $introText
      </p>

      <!-- Details Card -->
      <div style="background-color: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 18px 20px; margin-bottom: 24px;">
        <table style="width: 100%; border-collapse: collapse; font-size: 13px;">
          <tr>
            <td style="padding: 6px 0; color: #64748b; width: 110px; font-weight: 500;">Mata Kuliah</td>
            <td style="padding: 6px 0; color: #0f172a; font-weight: 600;">$safeSubject</td>
          </tr>
          <tr>
            <td style="padding: 6px 0; color: #64748b; font-weight: 500;">Batas Waktu</td>
            <td style="padding: 6px 0; color: #0f172a; font-weight: 600;">$safeDeadline</td>
          </tr>
          <tr>
            <td style="padding: 6px 0; color: #64748b; font-weight: 500; vertical-align: top;">Keterangan</td>
            <td style="padding: 6px 0; color: #334155; line-height: 1.5;">$safeDesc</td>
          </tr>
        </table>
      </div>

      <p style="margin: 0; font-size: 13px; line-height: 1.6; color: #64748b;">
        Silakan periksa detail modul serta petunjuk pengerjaan secara langsung melalui aplikasi TaskHub.
      </p>
    </div>

    <!-- Footer -->
    <div style="padding: 20px 24px; background-color: #fafafa; border-top: 1px solid #f1f5f9; text-align: center;">
      <p style="margin: 0; font-size: 11px; color: #94a3b8; line-height: 1.6;">
        Jurusan Teknologi Informasi dan Komputer &bull; Politeknik Negeri Lhokseumawe<br>
        Email ini dikirim secara otomatis oleh sistem notifikasi akademik kelas.
      </p>
    </div>

  </div>
</body>
</html>
''';

      return await _dispatchEmail(
        recipients: targetEmails,
        subject: subject,
        htmlContent: htmlBody,
        plainText:
            '$prefix TI-3E: ${task.title} (${task.subject}). Deadline: $deadlineStr.',
      );
    } catch (e) {
      debugPrint('Error sendNewTaskBroadcast: $e');
      return EmailSendResult(
        isSuccess: false,
        message: 'Gagal mengirim email: $e',
        sentCount: 0,
      );
    }
  }

  /// Mengirimkan email pengingat (Reminder) khusus ke mahasiswa yang BELUM menyelesaikan tugas
  static Future<EmailSendResult> sendDeadlineReminder({
    required Task task,
    required List<Map<String, String>> pendingStudents,
    required Map<String, Map<String, dynamic>> registeredUsers,
  }) async {
    try {
      final List<String> targetEmails = [];

      for (final mhs in pendingStudents) {
        final directEmail = (mhs['email'] ?? '').trim();
        final mhsUid = (mhs['uid'] ?? '').trim();
        final mhsNim = (mhs['nim'] ?? '').trim().toLowerCase();
        String? foundEmail;

        if (directEmail.contains('@')) {
          foundEmail = directEmail;
        } else if (mhsUid.isNotEmpty &&
            registeredUsers.containsKey(mhsUid) &&
            ClassData.isActiveStudentDoc(registeredUsers[mhsUid]!)) {
          final uEmail = (registeredUsers[mhsUid]?['email'] ?? '')
              .toString()
              .trim();
          if (uEmail.contains('@')) {
            foundEmail = uEmail;
          }
        }

        if (foundEmail == null && ClassData.hasValidNim(mhsNim)) {
          for (final entry in registeredUsers.entries) {
            final uData = entry.value;
            if (!ClassData.isActiveStudentDoc(uData)) continue;
            final uNim = ClassData.extractNim(uData).toLowerCase();
            final uEmail = (uData['email'] ?? '').toString().trim();

            if (uNim.isNotEmpty && uNim == mhsNim && uEmail.contains('@')) {
              foundEmail = uEmail;
              break;
            }
          }
        }

        if (foundEmail != null && !targetEmails.contains(foundEmail)) {
          targetEmails.add(foundEmail);
        }
      }

      if (targetEmails.isEmpty) {
        if (pendingStudents.isEmpty) {
          return const EmailSendResult(
            isSuccess: true,
            message: 'Semua mahasiswa telah menyelesaikan tugas ini.',
            sentCount: 0,
          );
        }
        return const EmailSendResult(
          isSuccess: false,
          message:
              'Belum ada alamat email mahasiswa yang valid pada daftar yang belum selesai.',
          sentCount: 0,
        );
      }

      final subject =
          '[TI-3E] Pengingat Tenggat: ${task.subject} - ${task.title}';
      final deadlineStr = SubjectHelper.formatDate(task.deadline);
      final diff = task.deadline.difference(DateTime.now());
      final sisaWaktuStr = diff.isNegative
          ? 'Telah Lewat Batas Waktu'
          : diff.inHours > 0
          ? 'Tersisa ${diff.inHours} Jam Lagi'
          : 'Tersisa ${diff.inMinutes} Menit Lagi';

      final safeTitle = _escapeHtml(task.title);
      final safeSubject = _escapeHtml(task.subject);
      final safeDeadline = _escapeHtml(deadlineStr);

      final htmlBody =
          '''
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="color-scheme" content="light dark">
  <meta name="supported-color-schemes" content="light dark">
  <title>Pengingat Batas Waktu Tugas</title>
</head>
<body style="margin: 0; padding: 28px 16px; background-color: #f4f6f8; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: #1e293b; -webkit-font-smoothing: antialiased;">
  <div style="max-width: 520px; margin: 0 auto; background-color: #ffffff; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden; box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);">
    
    <!-- Top Branding -->
    <div style="padding: 20px 24px; border-bottom: 1px solid #f1f5f9; background-color: #ffffff;">
      <table style="width: 100%; border-collapse: collapse;">
        <tr>
          <td style="vertical-align: middle;">
            <div style="font-size: 15px; font-weight: 700; color: #0f172a; letter-spacing: -0.2px;">TaskHub TI-3E</div>
            <div style="font-size: 12px; color: #64748b; margin-top: 2px;">Politeknik Negeri Lhokseumawe</div>
          </td>
          <td style="text-align: right; vertical-align: middle;">
            <span style="display: inline-block; font-size: 11px; font-weight: 600; color: #b91c1c; background-color: #fef2f2; border: 1px solid #fee2e2; padding: 4px 10px; border-radius: 6px;">Pengingat</span>
          </td>
        </tr>
      </table>
    </div>

    <!-- Main Content -->
    <div style="padding: 28px 24px;">
      <h1 style="margin: 0 0 14px 0; font-size: 18px; font-weight: 700; color: #0f172a; line-height: 1.4;">$safeTitle</h1>
      <p style="margin: 0 0 20px 0; font-size: 14px; line-height: 1.6; color: #475569;">
        Halo Mahasiswa TI-3E,<br>
        Berdasarkan catatan sistem, Anda belum menyelesaikan tugas berikut yang mendekati batas waktu pengumpulan:
      </p>

      <!-- Details Card -->
      <div style="background-color: #fef2f2; border: 1px solid #fee2e2; border-radius: 8px; padding: 18px 20px; margin-bottom: 24px;">
        <table style="width: 100%; border-collapse: collapse; font-size: 13px;">
          <tr>
            <td style="padding: 6px 0; color: #7f1d1d; width: 110px; font-weight: 500;">Mata Kuliah</td>
            <td style="padding: 6px 0; color: #0f172a; font-weight: 600;">$safeSubject</td>
          </tr>
          <tr>
            <td style="padding: 6px 0; color: #7f1d1d; font-weight: 500;">Batas Waktu</td>
            <td style="padding: 6px 0; color: #0f172a; font-weight: 600;">$safeDeadline</td>
          </tr>
          <tr>
            <td style="padding: 6px 0; color: #7f1d1d; font-weight: 500;">Sisa Waktu</td>
            <td style="padding: 6px 0; color: #b91c1c; font-weight: 700;">$sisaWaktuStr</td>
          </tr>
        </table>
      </div>

      <p style="margin: 0; font-size: 13px; line-height: 1.6; color: #64748b;">
        Pastikan Anda mengunggah atau menyelesaikan tugas sebelum tenggat waktu berakhir agar tidak memengaruhi penilaian akademik.
      </p>
    </div>

    <!-- Footer -->
    <div style="padding: 20px 24px; background-color: #fafafa; border-top: 1px solid #f1f5f9; text-align: center;">
      <p style="margin: 0; font-size: 11px; color: #94a3b8; line-height: 1.6;">
        Jurusan Teknologi Informasi dan Komputer &bull; Politeknik Negeri Lhokseumawe<br>
        Email ini dikirim secara otomatis oleh sistem notifikasi akademik kelas.
      </p>
    </div>

  </div>
</body>
</html>
''';

      return await _dispatchEmail(
        recipients: targetEmails,
        subject: subject,
        htmlContent: htmlBody,
        plainText:
            'Pengingat Deadline Tugas: ${task.title}. Batas: $deadlineStr ($sisaWaktuStr). Segera kumpulkan di TaskHub!',
      );
    } catch (e) {
      debugPrint('Error sendDeadlineReminder: $e');
      return EmailSendResult(
        isSuccess: false,
        message: 'Gagal mengirim pengingat: $e',
        sentCount: 0,
      );
    }
  }

  static EmailSendResult _networkFailureResult(
    String providerName,
    Object error,
  ) {
    final errStr = error.toString();
    final isCors =
        kIsWeb &&
        (errStr.contains('XMLHttpRequest') ||
            errStr.contains('Failed to fetch') ||
            errStr.contains('ClientException'));
    return EmailSendResult(
      isSuccess: false,
      message: isCors
          ? 'Browser memblokir panggilan langsung API $providerName (CORS). Gunakan backend/webhook atau APK Android.'
          : 'Koneksi $providerName bermasalah: $error',
      sentCount: 0,
    );
  }

  /// Eksekusi pengiriman email via webhook backend (prioritas) atau REST API dengan BCC
  static Future<EmailSendResult> _dispatchEmail({
    required List<String> recipients,
    required String subject,
    required String htmlContent,
    required String plainText,
  }) async {
    final webhookUrl = _envWebhookUrl.trim();
    if (webhookUrl.isNotEmpty) {
      try {
        final targets = recipients
            .where((e) => e.contains('@'))
            .take(50)
            .toList();
        final sentTargets = targets.isNotEmpty ? targets : [defaultOwnerEmail];
        final headers = <String, String>{'Content-Type': 'application/json'};
        final token = _envWebhookToken.trim();
        if (token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
        final response = await http
            .post(
              Uri.parse(webhookUrl),
              headers: headers,
              body: jsonEncode({
                'recipients': sentTargets,
                'subject': subject,
                'htmlContent': htmlContent,
                'plainText': plainText,
                'senderName': 'TaskHub TI-3E',
              }),
            )
            .timeout(_requestTimeout);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return EmailSendResult(
            isSuccess: true,
            message:
                'Email notifikasi berhasil dikirim ke ${sentTargets.length} penerima via webhook.',
            sentCount: sentTargets.length,
          );
        }
        return EmailSendResult(
          isSuccess: false,
          message: 'Webhook Email (${response.statusCode}): ${response.body}',
          sentCount: 0,
        );
      } on TimeoutException {
        return const EmailSendResult(
          isSuccess: false,
          message: 'Koneksi ke webhook email melebihi batas waktu (20 detik).',
          sentCount: 0,
        );
      } catch (e) {
        return _networkFailureResult('Webhook Email', e);
      }
    }

    final apiKey = await getApiKey();
    final provider = await getProvider();

    if (apiKey.isNotEmpty && provider == 'resend') {
      try {
        final targetList = recipients
            .where((e) => e.contains('@'))
            .take(50)
            .toList();
        if (targetList.isEmpty) targetList.add(defaultOwnerEmail);

        final payload = <String, dynamic>{
          'from': 'TaskHub TI-3E <onboarding@resend.dev>',
          'subject': subject,
          'html': htmlContent,
          'text': plainText,
        };
        if (targetList.length == 1) {
          payload['to'] = targetList;
        } else {
          final bccList = targetList
              .where((e) => e.toLowerCase() != defaultOwnerEmail.toLowerCase())
              .toList();
          payload['to'] = [defaultOwnerEmail];
          if (bccList.isNotEmpty) {
            payload['bcc'] = bccList;
          }
        }

        final response = await http
            .post(
              Uri.parse('https://api.resend.com/emails'),
              headers: {
                'Authorization': 'Bearer $apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(payload),
            )
            .timeout(_requestTimeout);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return EmailSendResult(
            isSuccess: true,
            message:
                'Email notifikasi berhasil dikirim ke ${targetList.length} penerima via Resend.',
            sentCount: targetList.length,
          );
        }

        final resBody = response.body;
        if (resBody.contains(
          'only send testing emails to your own email address',
        )) {
          return const EmailSendResult(
            isSuccess: false,
            message: 'Akun Resend Free Tier belum memiliki domain terverifikasi untuk kirim massal ke mahasiswa.',
            sentCount: 0,
          );
        }

        return EmailSendResult(
          isSuccess: false,
          message: 'Resend API (${response.statusCode}): $resBody',
          sentCount: 0,
        );
      } on TimeoutException {
        return const EmailSendResult(
          isSuccess: false,
          message:
              'Koneksi ke server email Resend melebihi batas waktu (20 detik).',
          sentCount: 0,
        );
      } catch (e) {
        return _networkFailureResult('Resend', e);
      }
    }

    if (apiKey.isNotEmpty && provider == 'brevo') {
      try {
        final validTargets = recipients
            .where((e) => e.contains('@'))
            .take(50)
            .toList();
        final sentTargets = validTargets.isNotEmpty
            ? validTargets
            : [defaultOwnerEmail];

        final payload = <String, dynamic>{
          'sender': {'name': 'TaskHub TI-3E', 'email': defaultOwnerEmail},
          'subject': subject,
          'htmlContent': htmlContent,
          'textContent': plainText,
        };
        if (sentTargets.length == 1) {
          payload['to'] = [
            {'email': sentTargets.first},
          ];
        } else {
          final bccList = sentTargets
              .where((e) => e.toLowerCase() != defaultOwnerEmail.toLowerCase())
              .toList();
          payload['to'] = [
            {'email': defaultOwnerEmail, 'name': 'TaskHub TI-3E'},
          ];
          if (bccList.isNotEmpty) {
            payload['bcc'] = bccList.map((e) => {'email': e}).toList();
          }
        }

        final response = await http
            .post(
              Uri.parse('https://api.brevo.com/v3/smtp/email'),
              headers: {'api-key': apiKey, 'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(_requestTimeout);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return EmailSendResult(
            isSuccess: true,
            message:
                'Email berhasil dikirim ke ${sentTargets.length} mahasiswa via Brevo API!',
            sentCount: sentTargets.length,
          );
        }

        final resBody = response.body;
        if (resBody.contains('unrecognised IP address') ||
            resBody.contains('authorised_ips')) {
          return const EmailSendResult(
            isSuccess: false,
            message:
                'Brevo meminta konfirmasi IP: Buka link otorisasi IP yang dikirimkan Brevo ke $defaultOwnerEmail.',
            sentCount: 0,
          );
        }
        return EmailSendResult(
          isSuccess: false,
          message: 'Brevo API (${response.statusCode}): $resBody',
          sentCount: 0,
        );
      } on TimeoutException {
        return const EmailSendResult(
          isSuccess: false,
          message:
              'Koneksi ke server email Brevo melebihi batas waktu (20 detik).',
          sentCount: 0,
        );
      } catch (e) {
        return _networkFailureResult('Brevo', e);
      }
    }

    await Future.delayed(const Duration(milliseconds: 300));
    return const EmailSendResult(
      isSuccess: false,
      message: 'Kredensial email belum dikonfigurasi. Jalankan dengan --dart-define-from-file=dart_defines.json atau atur EMAIL_WEBHOOK_URL.',
      sentCount: 0,
      isSimulation: true,
    );
  }
}

/// Model hasil pengiriman email
class EmailSendResult {
  final bool isSuccess;
  final String message;
  final int sentCount;
  final bool isSimulation;

  const EmailSendResult({
    required this.isSuccess,
    required this.message,
    required this.sentCount,
    this.isSimulation = false,
  });
}
