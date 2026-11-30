import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../history/domain/models/exercise_history_models.dart';

class RecentActivitySection extends StatelessWidget {
  final String title;
  final String patientNickname;
  final List<ExerciseSessionModel> sessions;
  final int maxItems; // 2 untuk Dashboard Pendamping, 1 untuk Beranda Pasien
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback onSeeAll;
  final ValueChanged<ExerciseSessionModel>? onSessionTap;
  const RecentActivitySection({
    super.key,
    this.title = 'Aktivitas Terbaru',
    required this.patientNickname,
    required this.sessions,
    this.maxItems = 2,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    required this.onSeeAll,
    this.onSessionTap,
  });
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sorted = [...sessions]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final visibleSessions = sorted.take(maxItems).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text(
                'Lihat Semua',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (isLoading)
          const _StatusContainer(
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                SizedBox(width: 12),
                Text('Memuat aktivitas latihan...'),
              ],
            ),
          )
        else if (errorMessage != null)
          _StatusContainer(
            borderColor: AppColors.danger,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                ),

                if (onRetry != null)
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Coba Lagi'),
                  ),
              ],
            ),
          )
        else if (visibleSessions.isEmpty)
          _StatusContainer(
            child: Text(
              'Belum ada aktivitas latihan untuk $patientNickname.',
              style: textTheme.bodyMedium,
            ),
          )
        else
          ...visibleSessions.map((session) {
            final isDone = session.isCompleted;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onSessionTap == null
                    ? null
                    : () => onSessionTap!(session),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedMic01,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Latihan Vokal A-I-U-E-O',
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '$patientNickname • ${DateFormatter.formatFullDateTime(session.startedAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDone
                              ? AppColors.successContainer
                              : AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isDone ? 'Selesai' : 'Terhenti',
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDone
                                ? AppColors.success
                                : AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StatusContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  const _StatusContainer({
    required this.child,
    this.borderColor = AppColors.border,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}
