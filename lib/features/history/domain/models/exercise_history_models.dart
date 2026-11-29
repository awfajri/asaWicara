import 'package:equatable/equatable.dart';

class ExerciseSessionModel extends Equatable {
  final String id;
  final String patientId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int durationSeconds;
  final String status;
  final int completedVowelsCount;

  const ExerciseSessionModel({
    required this.id,
    required this.patientId,
    required this.startedAt,
    this.completedAt,
    required this.durationSeconds,
    required this.status,
    required this.completedVowelsCount,
  });

  bool get isCompleted => status == 'completed';

  factory ExerciseSessionModel.fromJson(Map<String, dynamic> json) {
    return ExerciseSessionModel(
      id: json['id'] as String,
      patientId: json['patient_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String).toLocal(),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String).toLocal(),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      status: (json['status'] as String?) ?? 'interrupted',
      completedVowelsCount:
          (json['completed_vowels_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    id,
    patientId,
    startedAt,
    completedAt,
    durationSeconds,
    status,
    completedVowelsCount,
  ];
}

class ExerciseRecordModel extends Equatable {
  final String id;
  final String sessionId;
  final String vowel;
  final String audioPath;
  final int durationSeconds;
  final DateTime recordedAt;

  const ExerciseRecordModel({
    required this.id,
    required this.sessionId,
    required this.vowel,
    required this.audioPath,
    required this.durationSeconds,
    required this.recordedAt,
  });

  factory ExerciseRecordModel.fromJson(Map<String, dynamic> json) {
    return ExerciseRecordModel(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      vowel: json['vowel'] as String,
      audioPath: json['audio_path'] as String,
      durationSeconds: (json['duration_seconds'] as num?)?.toInt() ?? 0,
      recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    sessionId,
    vowel,
    audioPath,
    durationSeconds,
    recordedAt,
  ];
}
