import 'package:flutter_test/flutter_test.dart';

import 'package:asa_wicara/features/auth/domain/models/caregiver_model.dart';
import 'package:asa_wicara/features/history/domain/models/exercise_history_models.dart';
import 'package:asa_wicara/features/patient/domain/models/patient_model.dart';

void main() {
  group('CaregiverModel', () {
    test('fromJson membaca kolom snake_case dan default aman', () {
      final model = CaregiverModel.fromJson({
        'id': 'c1',
        'full_name': 'Siti',
        'email': 'siti@mail.com',
        'phone': null,
        'is_profile_completed': true,
        'created_at': '2026-11-25T08:00:00Z',
        'updated_at': '2026-11-25T09:00:00Z',
      });
      expect(model.id, 'c1');
      expect(model.fullName, 'Siti');
      expect(model.phone, isNull);
      expect(model.isProfileCompleted, isTrue);

      final minimal = CaregiverModel.fromJson({'id': 'c2'});
      expect(minimal.fullName, '');
      expect(minimal.isProfileCompleted, isFalse);
    });

    test('toJson memakai key snake_case', () {
      final json = CaregiverModel.fromJson({
        'id': 'c1',
        'full_name': 'Siti',
        'email': 'siti@mail.com',
      }).toJson();
      expect(json['full_name'], 'Siti');
      expect(json['is_profile_completed'], false);
    });
  });

  group('PatientModel', () {
    test('fromJson + toUpdateMap konsisten', () {
      final model = PatientModel.fromJson({
        'id': 'p1',
        'caregiver_id': 'c1',
        'full_name': 'Ncun Wati',
        'nickname': 'Bu Ncun',
        'birth_date': '1958-05-15',
        'gender': 'P',
        'relationship': 'Ibu',
      });
      expect(model.nickname, 'Bu Ncun');
      expect(model.birthDate, DateTime(1958, 5, 15));
      expect(model.toUpdateMap()['birth_date'], '1958-05-15');
      expect(model.ageYears, greaterThanOrEqualTo(68));
    });

    test('ageYears null jika tanggal lahir kosong', () {
      final model = PatientModel.fromJson({
        'id': 'p1',
        'caregiver_id': 'c1',
        'full_name': 'A',
        'nickname': 'A',
        'relationship': 'Ayah',
      });
      expect(model.ageYears, isNull);
    });
  });

  group('ExerciseHistoryModels', () {
    test('session parses Supabase data and defaults optional values', () {
      final session = ExerciseSessionModel.fromJson({
        'id': 's1',
        'patient_id': 'p1',
        'started_at': '2026-11-29T10:00:00Z',
        'completed_at': null,
        'duration_seconds': 42,
        'status': 'completed',
        'completed_vowels_count': 5,
      });

      expect(session.id, 's1');
      expect(session.isCompleted, isTrue);
      expect(session.durationSeconds, 42);
      expect(session.completedAt, isNull);
    });

    test('record parses audio path and duration', () {
      final record = ExerciseRecordModel.fromJson({
        'id': 'r1',
        'session_id': 's1',
        'vowel': 'A',
        'audio_path': 'c1/p1/s1/a.m4a',
        'duration_seconds': 8,
        'recorded_at': '2026-11-29T10:00:08Z',
      });

      expect(record.vowel, 'A');
      expect(record.audioPath, 'c1/p1/s1/a.m4a');
      expect(record.durationSeconds, 8);
    });
  });
}
