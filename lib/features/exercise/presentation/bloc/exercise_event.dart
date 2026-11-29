import 'package:equatable/equatable.dart';

abstract class ExerciseEvent extends Equatable {
  const ExerciseEvent();

  @override
  List<Object?> get props => [];
}

class ExerciseSessionStarted extends ExerciseEvent {
  final String patientId;
  final String caregiverId;

  const ExerciseSessionStarted({
    required this.patientId,
    required this.caregiverId,
  });

  @override
  List<Object?> get props => [patientId, caregiverId];
}

class ExerciseRecordingStarted extends ExerciseEvent {
  const ExerciseRecordingStarted();
}

class ExerciseRecordingStopped extends ExerciseEvent {
  const ExerciseRecordingStopped();
}

class ExercisePreviewPlayed extends ExerciseEvent {
  const ExercisePreviewPlayed();
}

class ExerciseRetakeRequested extends ExerciseEvent {
  const ExerciseRetakeRequested();
}

class ExerciseSaveAndNextRequested extends ExerciseEvent {
  final String patientId;
  final String caregiverId;

  const ExerciseSaveAndNextRequested({
    required this.patientId,
    required this.caregiverId,
  });

  @override
  List<Object?> get props => [patientId, caregiverId];
}

class ExerciseInterrupted extends ExerciseEvent {
  const ExerciseInterrupted();
}
