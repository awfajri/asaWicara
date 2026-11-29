import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/models/exercise_history_models.dart';

class HistoryRepository {
  final SupabaseClient _client;

  const HistoryRepository(this._client);

  Future<List<ExerciseSessionModel>> fetchSessionsByPatient(
    String patientId,
  ) async {
    try {
      final rows = await _client
          .from('exercise_sessions')
          .select()
          .eq('patient_id', patientId)
          .order('started_at', ascending: false);

      return (rows as List<dynamic>)
          .map(
            (row) => ExerciseSessionModel.fromJson(row as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      throw const AppException('Gagal memuat daftar riwayat latihan.');
    }
  }

  Future<List<ExerciseRecordModel>> fetchRecordsBySession(
    String sessionId,
  ) async {
    try {
      final rows = await _client
          .from('exercise_records')
          .select()
          .eq('session_id', sessionId)
          .order('recorded_at', ascending: true);

      return (rows as List<dynamic>)
          .map(
            (row) => ExerciseRecordModel.fromJson(row as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      throw const AppException('Gagal memuat daftar rekaman vokal.');
    }
  }

  Future<String> createAudioSignedUrl(String audioPath) async {
    try {
      return await _client.storage
          .from(AppConstants.audioBucketName)
          .createSignedUrl(audioPath, AppConstants.signedUrlExpiresInSeconds);
    } catch (_) {
      throw const AppException(
        'Gagal mengambil tautan audio. Pastikan koneksi internet aktif.',
      );
    }
  }
}
