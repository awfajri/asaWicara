import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../data/history_repository.dart';
import '../../domain/models/exercise_history_models.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

class HistoryDetailPage extends StatelessWidget {
  final ExerciseSessionModel session;

  const HistoryDetailPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HistoryCubit(repository: HistoryRepository(Supabase.instance.client))
            ..loadSessionRecords(session.id),
      child: _HistoryDetailView(session: session),
    );
  }
}

class _HistoryDetailView extends StatelessWidget {
  final ExerciseSessionModel session;

  const _HistoryDetailView({required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Riwayat Latihan')),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            if (state.isLoadingRecords &&
                state.selectedSessionRecords.isEmpty) {
              return const GeriatricLoadingView(
                message: 'Memuat rekaman vokal...',
              );
            }
            if (state.errorMessage != null &&
                state.selectedSessionRecords.isEmpty) {
              return GeriatricErrorView(
                message: state.errorMessage!,
                onRetry: () =>
                    context.read<HistoryCubit>().loadSessionRecords(session.id),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Card(
                  color: AppColors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormatter.formatFullDateTime(session.startedAt),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${session.completedVowelsCount}/5 vokal • ${DateFormatter.formatDuration(session.durationSeconds)}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.selectedSessionRecords.isEmpty &&
                    !state.isLoadingRecords)
                  const GeriatricEmptyView(
                    title: 'Belum ada rekaman',
                    subtitle: 'Tidak ditemukan rekaman vokal untuk sesi ini.',
                    icon: Icons.mic_off_outlined,
                  )
                else
                  ...state.selectedSessionRecords.map((record) {
                    final isPlaying = state.playingRecordId == record.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          child: Text(
                            record.vowel,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(color: AppColors.primary),
                          ),
                        ),
                        title: Text(
                          'Huruf ${record.vowel}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        subtitle: Text(
                          '${DateFormatter.formatDuration(record.durationSeconds)} • ${DateFormatter.formatFullDateTime(record.recordedAt)}',
                        ),
                        trailing: IconButton(
                          tooltip: isPlaying ? 'Hentikan audio' : 'Putar audio',
                          iconSize: 32,
                          color: AppColors.primary,
                          icon: Icon(
                            isPlaying
                                ? Icons.stop_circle_rounded
                                : Icons.play_circle_fill_rounded,
                          ),
                          onPressed: () => context
                              .read<HistoryCubit>()
                              .togglePlayRecord(record),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}
