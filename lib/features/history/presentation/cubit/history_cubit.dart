import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../data/history_repository.dart';
import '../../domain/models/exercise_history_models.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepository _repository;
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerSub;

  HistoryCubit({required HistoryRepository repository})
    : _repository = repository,
      super(const HistoryState()) {
    _playerSub = _player.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed &&
          !isClosed) {
        emit(state.copyWith(clearPlayingRecord: true));
      }
    });
  }

  Future<void> loadSessions(String patientId) async {
    emit(
      state.copyWith(
        status: HistoryStatus.loading,
        errorMessage: null,
        sessions: const [],
      ),
    );
    try {
      final sessions = await _repository.fetchSessionsByPatient(patientId);
      if (isClosed) return;
      emit(state.copyWith(status: HistoryStatus.loaded, sessions: sessions));
    } on AppException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: HistoryStatus.error,
            errorMessage: error.message,
          ),
        );
      }
    }
  }

  Future<void> loadSessionRecords(String sessionId) async {
    await stopPlayback();
    emit(
      state.copyWith(
        isLoadingRecords: true,
        selectedSessionRecords: const [],
        errorMessage: null,
      ),
    );
    try {
      final records = await _repository.fetchRecordsBySession(sessionId);
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoadingRecords: false,
          selectedSessionRecords: records,
        ),
      );
    } on AppException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(isLoadingRecords: false, errorMessage: error.message),
        );
      }
    }
  }

  Future<void> togglePlayRecord(ExerciseRecordModel record) async {
    if (state.playingRecordId == record.id) {
      await stopPlayback();
      return;
    }

    try {
      await _player.stop();
      emit(state.copyWith(playingRecordId: record.id, errorMessage: null));
      final signedUrl = await _repository.createAudioSignedUrl(
        record.audioPath,
      );
      if (isClosed || state.playingRecordId != record.id) return;
      await _player.setUrl(signedUrl);
      await _player.play();
    } on AppException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(clearPlayingRecord: true, errorMessage: error.message),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            clearPlayingRecord: true,
            errorMessage: 'Tidak dapat memutar rekaman audio.',
          ),
        );
      }
    }
  }

  Future<void> stopPlayback() async {
    await _player.stop();
    if (!isClosed) emit(state.copyWith(clearPlayingRecord: true));
  }

  @override
  Future<void> close() async {
    await _playerSub?.cancel();
    await _player.stop();
    await _player.dispose();
    return super.close();
  }
}
