import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';
import '../bloc/exercise_state.dart';

class RecordingControls extends StatelessWidget {
  final ExerciseState state;
  final VoidCallback onStartRecord;
  final VoidCallback onStopRecord;
  final VoidCallback onPlayPreview;
  final VoidCallback onRetake;
  final VoidCallback onSaveAndNext;

  const RecordingControls({
    super.key,
    required this.state,
    required this.onStartRecord,
    required this.onStopRecord,
    required this.onPlayPreview,
    required this.onRetake,
    required this.onSaveAndNext,
  });

  @override
  Widget build(BuildContext context) {
    if (state.status == ExerciseStepStatus.recording) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.dangerContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.danger, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.fiber_manual_record_rounded,
                  color: AppColors.danger,
                  size: 30,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Sedang Merekam • ${DateFormatter.formatDuration(state.recordSeconds)}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.danger),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GeriatricPrimaryButton(
            label: 'Hentikan Rekaman',
            icon: Icons.stop_rounded,
            backgroundColor: AppColors.danger,
            onPressed: onStopRecord,
          ),
        ],
      );
    }

    if (state.status == ExerciseStepStatus.previewReady ||
        state.status == ExerciseStepStatus.playingPreview ||
        state.status == ExerciseStepStatus.uploading) {
      final isUploading = state.status == ExerciseStepStatus.uploading;
      final isPlaying = state.status == ExerciseStepStatus.playingPreview;

      return Column(
        children: [
          GeriatricSecondaryButton(
            label: isPlaying
                ? 'Sedang Memutar Suara...'
                : 'Putar Ulang Suara Saya',
            icon: isPlaying
                ? Icons.volume_up_rounded
                : Icons.play_arrow_rounded,
            onPressed: (isPlaying || isUploading) ? null : onPlayPreview,
          ),
          const SizedBox(height: AppSpacing.sm),
          GeriatricSecondaryButton(
            label: 'Rekam Ulang',
            icon: Icons.refresh_rounded,
            borderColor: AppColors.secondary,
            textColor: AppColors.secondary,
            onPressed: isUploading ? null : onRetake,
          ),
          const SizedBox(height: AppSpacing.md),
          GeriatricPrimaryButton(
            label: state.isLastVowel
                ? 'Simpan & Selesaikan Latihan'
                : 'Simpan & Lanjut Huruf Berikutnya',
            icon: Icons.check_circle_outline_rounded,
            isLoading: isUploading,
            onPressed: isUploading ? null : onSaveAndNext,
          ),
        ],
      );
    }

    return GeriatricPrimaryButton(
      label: 'Mulai Rekam Suara "${state.currentGuide.vowel}"',
      icon: Icons.mic_rounded,
      onPressed: onStartRecord,
    );
  }
}
