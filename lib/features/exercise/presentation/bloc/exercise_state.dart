import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/models/vowel_guide_model.dart';

enum ExerciseStepStatus {
  initial,
  startingSession,
  ready,
  recording,
  previewReady,
  playingPreview,
  uploading,
  error,
  sessionCompleted,
}

class ExerciseState extends Equatable {
  final ExerciseStepStatus status;
  final int currentIndex;
  final String? sessionId;
  final String? previewPath;
  final int recordSeconds;
  final int totalSessionSeconds;
  final int completedVowelsCount;
  final String? errorMessage;

  const ExerciseState({
    this.status = ExerciseStepStatus.initial,
    this.currentIndex = 0,
    this.sessionId,
    this.previewPath,
    this.recordSeconds = 0,
    this.totalSessionSeconds = 0,
    this.completedVowelsCount = 0,
    this.errorMessage,
  });

  VowelGuideModel get currentGuide =>
      AppConstants.aiueoGuides[currentIndex.clamp(
        0,
        AppConstants.aiueoGuides.length - 1,
      )];

  bool get isLastVowel => currentIndex >= AppConstants.aiueoGuides.length - 1;

  ExerciseState copyWith({
    ExerciseStepStatus? status,
    int? currentIndex,
    String? sessionId,
    String? previewPath,
    bool clearPreviewPath = false,
    int? recordSeconds,
    int? totalSessionSeconds,
    int? completedVowelsCount,
    String? errorMessage,
  }) {
    return ExerciseState(
      status: status ?? this.status,
      currentIndex: currentIndex ?? this.currentIndex,
      sessionId: sessionId ?? this.sessionId,
      previewPath: clearPreviewPath ? null : (previewPath ?? this.previewPath),
      recordSeconds: recordSeconds ?? this.recordSeconds,
      totalSessionSeconds: totalSessionSeconds ?? this.totalSessionSeconds,
      completedVowelsCount: completedVowelsCount ?? this.completedVowelsCount,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentIndex,
    sessionId,
    previewPath,
    recordSeconds,
    totalSessionSeconds,
    completedVowelsCount,
    errorMessage,
  ];
}
