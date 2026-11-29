import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/geriatric_info_banner.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../patient/presentation/cubit/patient_cubit.dart';
import '../../data/exercise_repository.dart';
import '../bloc/exercise_bloc.dart';
import '../bloc/exercise_event.dart';
import '../bloc/exercise_state.dart';
import '../widgets/recording_controls.dart';
import '../widgets/vowel_display_card.dart';

class ExercisePage extends StatelessWidget {
  const ExercisePage({super.key});

  @override
  Widget build(BuildContext context) {
    final caregiverId = context.read<AuthBloc>().state.caregiver?.id;
    final activePatient = context.read<PatientCubit>().state.activePatient;

    if (caregiverId == null || activePatient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Latihan AIUEO')),
        body: GeriatricErrorView(
          message: 'Profil pasien aktif belum dipilih.',
          onRetry: () => context.pop(),
        ),
      );
    }

    return BlocProvider(
      create: (_) =>
          ExerciseBloc(repository: ExerciseRepository(Supabase.instance.client))
            ..add(
              ExerciseSessionStarted(
                patientId: activePatient.id,
                caregiverId: caregiverId,
              ),
            ),
      child: _ExerciseView(
        caregiverId: caregiverId,
        patientId: activePatient.id,
      ),
    );
  }
}

class _ExerciseView extends StatelessWidget {
  final String caregiverId;
  final String patientId;

  const _ExerciseView({required this.caregiverId, required this.patientId});

  Future<void> _confirmExitExercise(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hentikan Latihan?'),
        content: const Text(
          'Rekaman huruf yang sudah Anda simpan tetap aman. Yakin ingin keluar dari latihan sekarang?',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Lanjut Latihan', style: TextStyle(fontSize: 17)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar', style: TextStyle(fontSize: 17)),
          ),
        ],
      ),
    );

    if (shouldExit == true && context.mounted) {
      context.read<ExerciseBloc>().add(const ExerciseInterrupted());
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExitExercise(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Latihan Vokal AIUEO'),
          leading: IconButton(
            iconSize: 28,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => _confirmExitExercise(context),
          ),
        ),
        body: SafeArea(
          child: BlocConsumer<ExerciseBloc, ExerciseState>(
            listener: (context, state) {
              if (state.status == ExerciseStepStatus.sessionCompleted) {
                context.go(
                  '/patient/exercise/complete',
                  extra: state.totalSessionSeconds,
                );
              }
            },
            builder: (context, state) {
              if (state.status == ExerciseStepStatus.initial ||
                  state.status == ExerciseStepStatus.startingSession) {
                return const GeriatricLoadingView(
                  message: 'Menyiapkan sesi latihan AIUEO...',
                );
              }

              if (state.status == ExerciseStepStatus.error &&
                  state.sessionId == null) {
                return GeriatricErrorView(
                  message: state.errorMessage ?? 'Gagal memulai sesi latihan.',
                  onRetry: () => context.read<ExerciseBloc>().add(
                    ExerciseSessionStarted(
                      patientId: patientId,
                      caregiverId: caregiverId,
                    ),
                  ),
                );
              }

              final bloc = context.read<ExerciseBloc>();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.errorMessage != null) ...[
                      GeriatricInfoBanner(
                        title: 'Perhatian',
                        message: state.errorMessage!,
                        icon: Icons.warning_amber_rounded,
                        backgroundColor: AppColors.dangerContainer,
                        iconColor: AppColors.danger,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    VowelDisplayCard(
                      guide: state.currentGuide,
                      currentStep: state.currentIndex + 1,
                      totalSteps: AppConstants.aiueoGuides.length,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RecordingControls(
                      state: state,
                      onStartRecord: () =>
                          bloc.add(const ExerciseRecordingStarted()),
                      onStopRecord: () =>
                          bloc.add(const ExerciseRecordingStopped()),
                      onPlayPreview: () =>
                          bloc.add(const ExercisePreviewPlayed()),
                      onRetake: () => bloc.add(const ExerciseRetakeRequested()),
                      onSaveAndNext: () => bloc.add(
                        ExerciseSaveAndNextRequested(
                          patientId: patientId,
                          caregiverId: caregiverId,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    GeriatricInfoBanner(
                      title: 'Tips Pendamping',
                      message: state.currentGuide.caregiverTip,
                      icon: Icons.support_agent_rounded,
                      backgroundColor: AppColors.secondaryContainer,
                      iconColor: AppColors.secondary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
