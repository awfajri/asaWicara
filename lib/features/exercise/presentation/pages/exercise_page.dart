import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/asawicara_scaffold_bg.dart';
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
        body: AsaWicaraBackground(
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
                  message: 'Menyiapkan sesi latihan...',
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

              return SafeArea(
                top: false,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        20,
                        MediaQuery.of(context).padding.top + 14,
                        20,
                        20,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.bannerStart, AppColors.bannerEnd],
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _HeaderCircleButton(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => _confirmExitExercise(context),
                          ),
                          Text(
                            'Huruf ${state.currentIndex + 1} dari ${AppConstants.aiueoGuides.length}',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          _HeaderCircleButton(
                            icon: Icons.volume_up_outlined,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Tips: ${state.currentGuide.caregiverTip}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            if (state.errorMessage != null) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  state.errorMessage!,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.danger,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                            VowelDisplayCard(state: state),
                            const SizedBox(height: AppSpacing.xl),
                            RecordingControls(
                              state: state,
                              onStartRecord: () =>
                                  bloc.add(const ExerciseRecordingStarted()),
                              onStopRecord: () =>
                                  bloc.add(const ExerciseRecordingStopped()),
                              onPlayPreview: () =>
                                  bloc.add(const ExercisePreviewPlayed()),
                              onRetake: () =>
                                  bloc.add(const ExerciseRetakeRequested()),
                              onSaveAndNext: () => bloc.add(
                                ExerciseSaveAndNextRequested(
                                  patientId: patientId,
                                  caregiverId: caregiverId,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
