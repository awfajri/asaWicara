import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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
    final helperStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted, fontSize: 14);

    if (state.status == ExerciseStepStatus.recording) {
      return Column(
        children: [
          GeriatricPrimaryButton(
            label: 'Hentikan Rekaman',
            icon: Icons.stop_rounded,
            onPressed: onStopRecord,
          ),
          const SizedBox(height: 10),
          Text('Ketuk jika sudah selesai bersuara', style: helperStyle),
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
          Row(
            children: [
              Expanded(
                child: GeriatricSecondaryButton(
                  label: isPlaying ? 'Memutar...' : 'Putar Ulang',
                  icon: Icons.replay_rounded,
                  onPressed: (isPlaying || isUploading) ? null : onPlayPreview,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: GeriatricSecondaryButton(
                  label: 'Rekam Ulang',
                  icon: Icons.refresh_rounded,
                  onPressed: isUploading ? null : onRetake,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GeriatricPrimaryButton(
            label: state.isLastVowel
                ? 'Selesai & Simpan'
                : 'Selesai & Lanjutkan',
            icon: Icons.check_circle_outline_rounded,
            isLoading: isUploading,
            onPressed: isUploading ? null : onSaveAndNext,
          ),
          const SizedBox(height: 10),
          Text('Ketuk untuk menyimpan rekaman ini', style: helperStyle),
        ],
      );
    }

    return Column(
      children: [
        GeriatricPrimaryButton(
          label: 'Mulai Rekam "${state.currentGuide.vowel}"',
          icon: Icons.mic_none_rounded,
          onPressed: onStartRecord,
        ),
        const SizedBox(height: 10),
        Text(
          'Ketuk tombol lalu ucapkan huruf dengan tenang',
          style: helperStyle,
        ),
      ],
    );
  }
}
