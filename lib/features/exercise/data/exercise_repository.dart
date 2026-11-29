import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';

class ExerciseRepository {
  final SupabaseClient _client;

  const ExerciseRepository(this._client);

  Future<int> fetchWeeklyCompletedSessionsCount(String patientId) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final nextWeekStart = weekStart.add(const Duration(days: 7));

    try {
      final rows = await _client
          .from('exercise_sessions')
          .select('id')
          .eq('patient_id', patientId)
          .eq('status', 'completed')
          .gte('started_at', weekStart.toUtc().toIso8601String())
          .lt('started_at', nextWeekStart.toUtc().toIso8601String());
      return (rows as List<dynamic>).length;
    } catch (_) {
      throw const AppException('Gagal memuat jumlah sesi latihan minggu ini.');
    }
  }

  Future<String?> fetchLatestCaregiverFeedback(String patientId) async {
    try {
      final row = await _client
          .from('exercise_sessions')
          .select('caregiver_feedback')
          .eq('patient_id', patientId)
          .eq('status', 'completed')
          .order('completed_at', ascending: false)
          .limit(1)
          .maybeSingle();
      final feedback = row?['caregiver_feedback'] as String?;
      return feedback?.trim().isEmpty == true ? null : feedback?.trim();
    } catch (_) {
      throw const AppException('Gagal memuat pesan dari pendamping.');
    }
  }

  Future<void> saveFeedbackForLatestCompletedSession({
    required String patientId,
    required String feedback,
  }) async {
    try {
      final session = await _client
          .from('exercise_sessions')
          .select('id')
          .eq('patient_id', patientId)
          .eq('status', 'completed')
          .order('completed_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (session == null) {
        throw const AppException(
          'Pasien belum memiliki sesi latihan yang selesai.',
        );
      }

      await _client
          .from('exercise_sessions')
          .update({'caregiver_feedback': feedback.trim()})
          .eq('id', session['id'] as String);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException('Gagal menyimpan pesan untuk pasien.');
    }
  }

  Future<String> createSession({
    required String patientId,
    required String caregiverId,
  }) async {
    try {
      final row = await _client
          .from('exercise_sessions')
          .insert({
            'patient_id': patientId,
            'caregiver_id': caregiverId,
            'status': 'in_progress',
            'started_at': DateTime.now().toUtc().toIso8601String(),
          })
          .select('id')
          .single();
      return row['id'] as String;
    } catch (_) {
      throw const AppException('Gagal memulai sesi latihan.');
    }
  }

  Future<void> saveRecord({
    required String sessionId,
    required String patientId,
    required String caregiverId,
    required String vowel,
    required String filePath,
    required int durationSeconds,
  }) async {
    try {
      final audioPath =
          '$caregiverId/$patientId/$sessionId/${vowel.toLowerCase()}.m4a';
      final file = File(filePath);
      await _client.storage
          .from(AppConstants.audioBucketName)
          .uploadBinary(
            audioPath,
            await file.readAsBytes(),
            fileOptions: const FileOptions(
              contentType: 'audio/mp4',
              upsert: true,
            ),
          );

      await _client.from('exercise_records').insert({
        'session_id': sessionId,
        'patient_id': patientId,
        'caregiver_id': caregiverId,
        'vowel': vowel,
        'audio_path': audioPath,
        'duration_seconds': durationSeconds,
      });
    } catch (_) {
      throw const AppException(
        'Rekaman berhasil direkam tetapi gagal disimpan. Silakan coba lagi.',
      );
    }
  }

  Future<void> completeSession({
    required String sessionId,
    required int durationSeconds,
    required int completedVowelsCount,
  }) async {
    try {
      await _client
          .from('exercise_sessions')
          .update({
            'completed_at': DateTime.now().toUtc().toIso8601String(),
            'duration_seconds': durationSeconds,
            'status': 'completed',
            'completed_vowels_count': completedVowelsCount,
          })
          .eq('id', sessionId);
    } catch (_) {
      throw const AppException('Gagal menyelesaikan sesi latihan.');
    }
  }

  Future<void> interruptSession({
    required String sessionId,
    required int durationSeconds,
    required int completedVowelsCount,
  }) async {
    try {
      await _client
          .from('exercise_sessions')
          .update({
            'completed_at': DateTime.now().toUtc().toIso8601String(),
            'duration_seconds': durationSeconds,
            'status': 'interrupted',
            'completed_vowels_count': completedVowelsCount,
          })
          .eq('id', sessionId);
    } catch (_) {
      throw const AppException('Gagal mencatat penghentian latihan.');
    }
  }
}
