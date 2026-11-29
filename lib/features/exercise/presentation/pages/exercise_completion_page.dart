import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';

class ExerciseCompletionPage extends StatelessWidget {
  final int totalDurationSeconds;

  const ExerciseCompletionPage({super.key, required this.totalDurationSeconds});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.celebration_rounded,
                size: 88,
                color: AppColors.success,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Hebat! Latihan AIUEO Selesai',
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Semua 5 huruf vokal (A, I, U, E, O) berhasil direkam dan disimpan dengan aman.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Total Durasi Rekaman: ${DateFormatter.formatDuration(totalDurationSeconds)}',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              GeriatricPrimaryButton(
                label: 'Kembali ke Beranda Pasien',
                icon: Icons.home_rounded,
                onPressed: () => context.go('/patient/home'),
              ),
              const SizedBox(height: AppSpacing.md),
              GeriatricSecondaryButton(
                label: 'Lihat Riwayat Latihan',
                icon: Icons.history_rounded,
                onPressed: () => context.go('/history'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
