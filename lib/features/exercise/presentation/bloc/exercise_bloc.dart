import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../../core/errors/app_exception.dart';
import '../../data/exercise_repository.dart';
import 'exercise_event.dart';
import 'exercise_state.dart';

class ExerciseBloc extends Bloc<ExerciseEvent, ExerciseState> {
  final ExerciseRepository _repository;
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  Timer? _recordTimer;

  ExerciseBloc({required ExerciseRepository repository})
    : _repository = repository,
      super(const ExerciseState()) {
    on<ExerciseSessionStarted>(_onSessionStarted);
    on<ExerciseRecordingStarted>(_onRecordingStarted);
    on<ExerciseRecordingStopped>(_onRecordingStopped);
    on<ExercisePreviewPlayed>(_onPreviewPlayed);
    on<ExerciseRetakeRequested>(_onRetakeRequested);
    on<ExerciseSaveAndNextRequested>(_onSaveAndNext);
    on<ExerciseInterrupted>(_onInterrupted);
    on<_ExerciseRecordTick>(_onRecordTick);
    on<_PreviewPlaybackCompleted>(_onPreviewPlaybackCompleted);

    _player.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed &&
          state.status == ExerciseStepStatus.playingPreview) {
        add(const _PreviewPlaybackCompleted());
      }
    });
  }

  Future<void> _onSessionStarted(
    ExerciseSessionStarted event,
    Emitter<ExerciseState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ExerciseStepStatus.startingSession,
        currentIndex: 0,
        clearPreviewPath: true,
        recordSeconds: 0,
        totalSessionSeconds: 0,
        completedVowelsCount: 0,
        errorMessage: null,
      ),
    );
    try {
      final sessionId = await _repository.createSession(
        patientId: event.patientId,
        caregiverId: event.caregiverId,
      );
      emit(
        state.copyWith(
          status: ExerciseStepStatus.ready,
          sessionId: sessionId,
          errorMessage: null,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.error,
          errorMessage: error.message,
        ),
      );
    }
  }

  Future<void> _onRecordingStarted(
    ExerciseRecordingStarted event,
    Emitter<ExerciseState> emit,
  ) async {
    try {
      if (!await _recorder.hasPermission()) {
        emit(
          state.copyWith(
            status: ExerciseStepStatus.error,
            errorMessage:
                'Izin mikrofon diperlukan untuk merekam latihan vokal.',
          ),
        );
        return;
      }

      await _player.stop();
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/asa_wicara_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );

      emit(
        state.copyWith(
          status: ExerciseStepStatus.recording,
          previewPath: path,
          recordSeconds: 0,
          errorMessage: null,
        ),
      );
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        add(_ExerciseRecordTick());
      });
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.error,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.error,
          errorMessage: 'Tidak dapat mengaktifkan mikrofon.',
        ),
      );
    }
  }

  Future<void> _onRecordingStopped(
    ExerciseRecordingStopped event,
    Emitter<ExerciseState> emit,
  ) async {
    _recordTimer?.cancel();
    try {
      final path = await _recorder.stop();
      final duration = state.recordSeconds > 0 ? state.recordSeconds : 1;
      emit(
        state.copyWith(
          status: ExerciseStepStatus.previewReady,
          previewPath: path ?? state.previewPath,
          recordSeconds: duration,
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.error,
          errorMessage: 'Gagal menghentikan rekaman.',
        ),
      );
    }
  }

  Future<void> _onPreviewPlayed(
    ExercisePreviewPlayed event,
    Emitter<ExerciseState> emit,
  ) async {
    final path = state.previewPath;
    if (path == null) return;
    try {
      await _player.stop();
      await _player.setFilePath(path);
      emit(
        state.copyWith(
          status: ExerciseStepStatus.playingPreview,
          errorMessage: null,
        ),
      );
      await _player.play();
    } catch (_) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.previewReady,
          errorMessage: 'Gagal memutar rekaman preview.',
        ),
      );
    }
  }

  Future<void> _onRetakeRequested(
    ExerciseRetakeRequested event,
    Emitter<ExerciseState> emit,
  ) async {
    await _player.stop();
    emit(
      state.copyWith(
        status: ExerciseStepStatus.ready,
        clearPreviewPath: true,
        recordSeconds: 0,
        errorMessage: null,
      ),
    );
  }

  Future<void> _onSaveAndNext(
    ExerciseSaveAndNextRequested event,
    Emitter<ExerciseState> emit,
  ) async {
    final sessionId = state.sessionId;
    final previewPath = state.previewPath;
    if (sessionId == null || previewPath == null) return;

    emit(
      state.copyWith(status: ExerciseStepStatus.uploading, errorMessage: null),
    );
    try {
      await _repository.saveRecord(
        sessionId: sessionId,
        patientId: event.patientId,
        caregiverId: event.caregiverId,
        vowel: state.currentGuide.vowel,
        filePath: previewPath,
        durationSeconds: state.recordSeconds,
      );

      final completedCount = state.completedVowelsCount + 1;
      final totalDuration = state.totalSessionSeconds + state.recordSeconds;

      if (state.isLastVowel) {
        await _repository.completeSession(
          sessionId: sessionId,
          durationSeconds: totalDuration,
          completedVowelsCount: completedCount,
        );
        emit(
          state.copyWith(
            status: ExerciseStepStatus.sessionCompleted,
            totalSessionSeconds: totalDuration,
            completedVowelsCount: completedCount,
            clearPreviewPath: true,
            recordSeconds: 0,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: ExerciseStepStatus.ready,
            currentIndex: state.currentIndex + 1,
            clearPreviewPath: true,
            recordSeconds: 0,
            totalSessionSeconds: totalDuration,
            completedVowelsCount: completedCount,
            errorMessage: null,
          ),
        );
      }
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.previewReady,
          errorMessage: error.message,
        ),
      );
    }
  }

  Future<void> _onInterrupted(
    ExerciseInterrupted event,
    Emitter<ExerciseState> emit,
  ) async {
    _recordTimer?.cancel();
    await _recorder.stop();
    await _player.stop();

    if (state.sessionId != null) {
      try {
        await _repository.interruptSession(
          sessionId: state.sessionId!,
          durationSeconds: state.totalSessionSeconds + state.recordSeconds,
          completedVowelsCount: state.completedVowelsCount,
        );
      } on AppException catch (error) {
        emit(
          state.copyWith(
            status: ExerciseStepStatus.error,
            errorMessage: error.message,
          ),
        );
      }
    }
  }

  void _onRecordTick(_ExerciseRecordTick event, Emitter<ExerciseState> emit) {
    if (state.status == ExerciseStepStatus.recording) {
      emit(state.copyWith(recordSeconds: state.recordSeconds + 1));
    }
  }

  void _onPreviewPlaybackCompleted(
    _PreviewPlaybackCompleted event,
    Emitter<ExerciseState> emit,
  ) {
    if (state.status == ExerciseStepStatus.playingPreview) {
      emit(
        state.copyWith(
          status: ExerciseStepStatus.previewReady,
          errorMessage: null,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _recordTimer?.cancel();
    await _player.stop();
    await _player.dispose();
    await _recorder.dispose();
    return super.close();
  }
}

class _ExerciseRecordTick extends ExerciseEvent {
  const _ExerciseRecordTick();
}

class _PreviewPlaybackCompleted extends ExerciseEvent {
  const _PreviewPlaybackCompleted();
}
