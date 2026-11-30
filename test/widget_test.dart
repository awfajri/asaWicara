import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asa_wicara/core/theme/app_spacing.dart';
import 'package:asa_wicara/core/widgets/geriatric_primary_button.dart';
import 'package:asa_wicara/core/widgets/state_feedback_views.dart';
import 'package:asa_wicara/features/exercise/presentation/bloc/exercise_state.dart';
import 'package:asa_wicara/features/exercise/presentation/widgets/recording_controls.dart';
import 'package:asa_wicara/features/exercise/presentation/widgets/vowel_display_card.dart';
import 'package:asa_wicara/features/caregiver/presentation/widgets/patient_switcher_card.dart';
import 'package:asa_wicara/features/patient/domain/models/patient_model.dart';
import 'package:asa_wicara/features/patient/presentation/widgets/patient_floating_nav_bar.dart';

void main() {
  testWidgets('primary button meets the minimum touch target', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GeriatricPrimaryButton(label: 'Mulai latihan', onPressed: null),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(GeriatricPrimaryButton)).height,
      AppSpacing.primaryButtonHeight,
    );
  });

  testWidgets('primary button shows progress and disables while loading', (
    tester,
  ) async {
    var wasPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GeriatricPrimaryButton(
            label: 'Simpan',
            isLoading: true,
            onPressed: () => wasPressed = true,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(wasPressed, isFalse);
  });

  testWidgets('empty state only shows action when callback is provided', (
    tester,
  ) async {
    var wasPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GeriatricEmptyView(
            title: 'Belum ada latihan',
            subtitle: 'Mulai latihan vokal pertama.',
            actionLabel: 'Mulai',
            onAction: () => wasPressed = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mulai'));
    expect(wasPressed, isTrue);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GeriatricEmptyView(
            title: 'Belum ada latihan',
            subtitle: 'Mulai latihan vokal pertama.',
            actionLabel: 'Mulai',
          ),
        ),
      ),
    );

    expect(find.text('Mulai'), findsNothing);
  });

  testWidgets('patient switcher header fits a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final patient = PatientModel(
      id: 'p1',
      caregiverId: 'c1',
      fullName: 'Pasien',
      nickname: 'Ibu',
      relationship: 'Ibu',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.2)),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PatientSwitcherCard(
                patients: [patient],
                activePatient: patient,
                onSelectPatient: (_) {},
                onAddPatient: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('patient floating navigation fits a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: PatientFloatingNavBar(
              onExerciseTap: _noop,
              onHistoryTap: _noop,
              onExitPatientModeTap: _noop,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('vowel card changes its feedback after recording', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: VowelDisplayCard(
              state: ExerciseState(status: ExerciseStepStatus.previewReady),
            ),
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('Rekaman Berhasil'), findsOneWidget);
  });

  testWidgets('sample audio button uses a clear action label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: VowelDisplayCard(
              state: ExerciseState(status: ExerciseStepStatus.ready),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Dengarkan Contoh Suara'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exercise controls fit side-by-side on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: RecordingControls(
                state: ExerciseState(status: ExerciseStepStatus.previewReady),
                onStartRecord: _noop,
                onStopRecord: _noop,
                onPlayPreview: _noop,
                onRetake: _noop,
                onSaveAndNext: _noop,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Dengarkan Rekaman'), findsOneWidget);
    expect(find.text('Rekam Ulang'), findsOneWidget);
    expect(find.text('Simpan & Lanjutkan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
