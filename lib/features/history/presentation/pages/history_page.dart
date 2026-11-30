import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../patient/presentation/cubit/patient_cubit.dart';
import '../../data/history_repository.dart';
import '../../domain/models/exercise_history_models.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final patient = context.select(
      (PatientCubit cubit) => cubit.state.activePatient,
    );

    final isPatientModeActive = context.select(
      (PatientCubit cubit) => cubit.state.isPatientModeActive,
    );

    if (patient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Latihan')),
        body: const SafeArea(
          child: GeriatricEmptyView(
            title: 'Belum ada pasien dipilih',
            subtitle:
                'Pilih profil pasien terlebih dahulu untuk melihat riwayat.',
          ),
        ),
        bottomNavigationBar: isPatientModeActive
            ? null
            : const CaregiverBottomNavBar(currentIndex: 2),
      );
    }

    return BlocProvider(
      create: (_) =>
          HistoryCubit(repository: HistoryRepository(Supabase.instance.client))
            ..loadSessions(patient.id),
      child: _HistoryView(
        patientName: patient.nickname,
        patientId: patient.id,
        isPatientModeActive: isPatientModeActive,
      ),
    );
  }
}

class _HistoryView extends StatelessWidget {
  final String patientName;
  final String patientId;
  final bool isPatientModeActive;

  const _HistoryView({
    required this.patientName,
    required this.patientId,
    required this.isPatientModeActive,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Latihan')),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            if (state.status == HistoryStatus.initial ||
                state.status == HistoryStatus.loading) {
              return const GeriatricLoadingView(
                message: 'Memuat riwayat latihan...',
              );
            }
            if (state.status == HistoryStatus.error) {
              return GeriatricErrorView(
                message: state.errorMessage ?? 'Gagal memuat riwayat latihan.',
                onRetry: () =>
                    context.read<HistoryCubit>().loadSessions(patientId),
              );
            }
            if (state.sessions.isEmpty) {
              return const GeriatricEmptyView(
                title: 'Belum ada riwayat latihan',
                subtitle:
                    'Sesi latihan yang telah dilakukan akan tampil di sini.',
                icon: Icons.history_rounded,
              );
            }

            return RefreshIndicator(
              onRefresh: () =>
                  context.read<HistoryCubit>().loadSessions(patientId),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Card(
                    color: AppColors.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.elderly_rounded,
                            color: AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Ringkasan latihan $patientName',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${state.completedSessionsCount} sesi selesai • Total ${DateFormatter.formatDuration(state.totalDurationSeconds)}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...state.sessions.map(
                    (session) => _SessionCard(
                      session: session,
                      onTap: () =>
                          context.push('/history/detail', extra: session),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: isPatientModeActive
          ? null
          : const CaregiverBottomNavBar(currentIndex: 2),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final ExerciseSessionModel session;
  final VoidCallback onTap;

  const _SessionCard({required this.session, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isCompleted = session.isCompleted;
    final statusLabel = switch (session.status) {
      'completed' => 'Selesai',
      'in_progress' => 'Sedang berlangsung',
      _ => 'Terhenti',
    };

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? AppColors.successContainer
              : AppColors.warningContainer,
          child: Icon(
            isCompleted ? Icons.check_rounded : Icons.timelapse_rounded,
            color: isCompleted ? AppColors.success : AppColors.warning,
          ),
        ),
        title: Text(
          DateFormatter.formatFullDateTime(session.startedAt),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '$statusLabel • ${session.completedVowelsCount}/5 vokal • ${DateFormatter.formatDuration(session.durationSeconds)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 30),
        onTap: onTap,
      ),
    );
  }
}
