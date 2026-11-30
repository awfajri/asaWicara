import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/audio_waveform_widget.dart';
import '../bloc/exercise_state.dart';

class VowelDisplayCard extends StatefulWidget {
  final ExerciseState state;

  const VowelDisplayCard({super.key, required this.state});

  @override
  State<VowelDisplayCard> createState() => _VowelDisplayCardState();
}

class _VowelDisplayCardState extends State<VowelDisplayCard> {
  AudioPlayer? _samplePlayer;
  bool _isLoadingSample = false;
  bool _isPlayingSample = false;
  int _playbackGeneration = 0;

  @override
  void didUpdateWidget(covariant VowelDisplayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final vowelChanged =
        oldWidget.state.currentGuide.vowel != widget.state.currentGuide.vowel;
    final recordingStarted =
        oldWidget.state.status != ExerciseStepStatus.recording &&
        widget.state.status == ExerciseStepStatus.recording;

    if ((vowelChanged || recordingStarted) &&
        (_isPlayingSample || _isLoadingSample)) {
      _stopSamplePlayback();
    }
  }

  void _stopSamplePlayback() {
    _playbackGeneration++;
    if (_samplePlayer != null) unawaited(_samplePlayer!.stop());
    _isLoadingSample = false;
    _isPlayingSample = false;
  }

  Future<void> _toggleSamplePlayback() async {
    if (_isPlayingSample) {
      _stopSamplePlayback();
      if (mounted) setState(() {});
      return;
    }

    final generation = ++_playbackGeneration;
    final vowel = widget.state.currentGuide.vowel;
    final assetPath = 'assets/audio/${vowel.toLowerCase()}.m4a';
    setState(() => _isLoadingSample = true);
    try {
      await rootBundle.load(assetPath);
      if (!mounted || generation != _playbackGeneration) return;
      final player = _samplePlayer ??= AudioPlayer();
      await player.stop();
      if (!mounted || generation != _playbackGeneration) return;
      await player.setAsset(assetPath);
      if (!mounted || generation != _playbackGeneration) return;
      setState(() {
        _isLoadingSample = false;
        _isPlayingSample = true;
      });
      await player.play();
      if (mounted && generation == _playbackGeneration) {
        setState(() => _isPlayingSample = false);
      }
    } catch (_) {
      if (!mounted || generation != _playbackGeneration) return;
      setState(() {
        _isLoadingSample = false;
        _isPlayingSample = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Audio contoh vokal $vowel belum tersedia. '
            'Tambahkan file $assetPath.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_samplePlayer?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final guide = state.currentGuide;
    final isRecording = state.status == ExerciseStepStatus.recording;
    final isRecorded =
        state.status == ExerciseStepStatus.previewReady ||
        state.status == ExerciseStepStatus.playingPreview ||
        state.status == ExerciseStepStatus.uploading;
    final isSampleUnavailableDuringExercise =
        isRecording ||
        state.status == ExerciseStepStatus.playingPreview ||
        state.status == ExerciseStepStatus.uploading;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                guide.vowel,
                style: textTheme.displayLarge?.copyWith(
                  fontSize: 84,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 20),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.record_voice_over_rounded,
                      size: 40,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      guide.phoneticExample.split(' ').first,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            guide.instructionText,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: isSampleUnavailableDuringExercise || _isLoadingSample
                ? null
                : _toggleSamplePlayback,
            icon: Icon(
              _isLoadingSample
                  ? Icons.hourglass_top_rounded
                  : _isPlayingSample
                  ? Icons.stop_circle_outlined
                  : Icons.volume_up_outlined,
            ),
            label: Text(
              _isLoadingSample
                  ? 'Memuat audio contoh...'
                  : _isPlayingSample
                  ? 'Hentikan Contoh Suara'
                  : 'Dengarkan Contoh Suara',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(48, 48),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isRecorded) ...[
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 62,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            const _StatusPill(
              dotColor: AppColors.success,
              label: 'Rekaman Berhasil',
            ),
          ] else ...[
            AudioWaveformWidget(isHighlighted: isRecording),
            const SizedBox(height: AppSpacing.md),
            _StatusPill(
              dotColor: isRecording ? AppColors.danger : AppColors.bannerStart,
              label: isRecording
                  ? 'Merekam Suara... (${DateFormatter.formatDuration(state.recordSeconds)})'
                  : 'Siap Merekam Suara',
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final Color dotColor;
  final String label;

  const _StatusPill({required this.dotColor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceVariant, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
