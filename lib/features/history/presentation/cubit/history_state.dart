import 'package:equatable/equatable.dart';

import '../../domain/models/exercise_history_models.dart';

enum HistoryStatus { initial, loading, loaded, error }

class HistoryState extends Equatable {
  final HistoryStatus status;
  final List<ExerciseSessionModel> sessions;
  final List<ExerciseRecordModel> selectedSessionRecords;
  final String? playingRecordId;
  final bool isLoadingRecords;
  final String? errorMessage;

  const HistoryState({
    this.status = HistoryStatus.initial,
    this.sessions = const [],
    this.selectedSessionRecords = const [],
    this.playingRecordId,
    this.isLoadingRecords = false,
    this.errorMessage,
  });

  int get completedSessionsCount =>
      sessions.where((session) => session.isCompleted).length;

  int get totalDurationSeconds =>
      sessions.fold(0, (total, session) => total + session.durationSeconds);

  HistoryState copyWith({
    HistoryStatus? status,
    List<ExerciseSessionModel>? sessions,
    List<ExerciseRecordModel>? selectedSessionRecords,
    String? playingRecordId,
    bool clearPlayingRecord = false,
    bool? isLoadingRecords,
    String? errorMessage,
  }) {
    return HistoryState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      selectedSessionRecords:
          selectedSessionRecords ?? this.selectedSessionRecords,
      playingRecordId: clearPlayingRecord
          ? null
          : (playingRecordId ?? this.playingRecordId),
      isLoadingRecords: isLoadingRecords ?? this.isLoadingRecords,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    sessions,
    selectedSessionRecords,
    playingRecordId,
    isLoadingRecords,
    errorMessage,
  ];
}
