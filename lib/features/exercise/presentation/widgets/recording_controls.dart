import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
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
                child: _SecondaryActionTile(
                  label: isPlaying ? 'Sedang Diputar' : 'Dengarkan Rekaman',
                  icon: Icons.play_circle_outline_rounded,
                  onPressed: (isPlaying || isUploading) ? null : onPlayPreview,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SecondaryActionTile(
                  label: 'Rekam Ulang',
                  icon: Icons.mic_none_rounded,
                  onPressed: isUploading ? null : onRetake,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GeriatricPrimaryButton(
            label: state.isLastVowel
                ? 'Simpan & Selesaikan'
                : 'Simpan & Lanjutkan',
            icon: state.isLastVowel
                ? Icons.check_rounded
                : Icons.arrow_forward_rounded,
            isLoading: isUploading,
            onPressed: isUploading ? null : onSaveAndNext,
          ),
          const SizedBox(height: 10),
          Text(
            'Rekaman akan disimpan sebelum lanjut.',
            textAlign: TextAlign.center,
            style: helperStyle,
          ),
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

class _SecondaryActionTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const _SecondaryActionTile({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final contentColor = onPressed == null
        ? AppColors.primary.withValues(alpha: 0.45)
        : AppColors.primary;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: contentColor,
        side: BorderSide(color: contentColor, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        minimumSize: const Size(0, 74),
      ),
      onPressed: onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: contentColor),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: contentColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
