import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';

class ExerciseRepository {
  final SupabaseClient _client;

  const ExerciseRepository(this._client);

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
