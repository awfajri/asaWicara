import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/asawicara_scaffold_bg.dart';
import '../../../../core/widgets/audio_waveform_widget.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../caregiver/presentation/widgets/exit_patient_mode_dialog.dart';
import '../../../exercise/data/exercise_repository.dart';
import '../../../history/data/history_repository.dart';
import '../../../history/domain/models/exercise_history_models.dart';
import '../../../caregiver/presentation/widgets/recent_activity_section.dart';
import '../cubit/patient_cubit.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  @override
  State<PatientHomePage> createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {
  late final HistoryRepository _historyRepository;
  Future<List<ExerciseSessionModel>>? _sessionsFuture;
  String? _loadedPatientId;

  @override
  void initState() {
    super.initState();
    _historyRepository = HistoryRepository(Supabase.instance.client);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(covariant PatientHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  void _syncSessions(String patientId) {
    if (_loadedPatientId == patientId && _sessionsFuture != null) return;
    _loadedPatientId = patientId;
    _sessionsFuture = _historyRepository.fetchSessionsByPatient(patientId);
  }

  void _retrySessions(String patientId) {
    setState(() {
      _sessionsFuture = _historyRepository.fetchSessionsByPatient(patientId);
    });
  }

  Future<void> _handleExitPatientMode(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (_) => const ExitPatientModeDialog(),
    );
    if (shouldExit == true && context.mounted) {
      context.read<PatientCubit>().exitPatientMode();
      context.go('/caregiver/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activePatient = context.select(
      (PatientCubit cubit) => cubit.state.activePatient,
    );
    if (activePatient != null) {
      _syncSessions(activePatient.id);
    }
    final nickname = activePatient?.nickname ?? 'Bapak/Ibu';
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExitPatientMode(context);
      },
      child: Scaffold(
        body: AsaWicaraBackground(
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Halo, $nickname',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.headlineLarge?.copyWith(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Semangat berlatih hari ini!',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormatter.formatDateOnly(
                                      DateTime.now(),
                                    ),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Tooltip(
                              message: 'Mode Pendamping',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _handleExitPatientMode(context),
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.surfaceVariant,
                                        border: Border.all(
                                          color: AppColors.bannerStart
                                              .withValues(alpha: 0.45),
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person_outline_rounded,
                                        color: AppColors.primary,
                                        size: 28,
                                      ),
                                    ),
                                    Positioned(
                                      right: 2,
                                      bottom: 2,
                                      child: Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.lg),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vokal A-I-U-E-O',
                                style: textTheme.headlineLarge?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Latihan pengucapan vokal A-I-U-E-O secara bertahap.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              const Center(child: AudioWaveformWidget()),
                              const SizedBox(height: AppSpacing.lg),
                              GeriatricPrimaryButton(
                                label: 'Mulai Latihan',
                                icon: Icons.play_arrow_outlined,
                                onPressed: () =>
                                    context.push('/patient/exercise'),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              GeriatricSecondaryButton(
                                label: 'Riwayat Latihan',
                                icon: Icons.description_outlined,
                                onPressed: () => context.push('/history'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (activePatient != null)
                          _PatientFeedbackCard(patientId: activePatient.id),
                        const SizedBox(height: AppSpacing.md),
                        if (activePatient != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          FutureBuilder<List<ExerciseSessionModel>>(
                            future: _sessionsFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return RecentActivitySection(
                                  title: 'Aktivitas Terakhir',
                                  maxItems: 1,
                                  patientNickname: activePatient.nickname,
                                  sessions: const [],
                                  isLoading: true,
                                  onSeeAll: () => context.push('/history'),
                                );
                              }
                              if (snapshot.hasError) {
                                return RecentActivitySection(
                                  title: 'Aktivitas Terakhir',
                                  maxItems: 1,
                                  patientNickname: activePatient.nickname,
                                  sessions: const [],
                                  errorMessage:
                                      'Gagal memuat aktivitas latihan.',
                                  onRetry: () =>
                                      _retrySessions(activePatient.id),
                                  onSeeAll: () => context.push('/history'),
                                );
                              }
                              final sessions = snapshot.data ?? const [];
                              return RecentActivitySection(
                                title: 'Aktivitas Terakhir',
                                maxItems: 1,
                                patientNickname: activePatient.nickname,
                                sessions: sessions,
                                onSeeAll: () => context.push('/history'),
                                onSessionTap: (session) => context.push(
                                  '/history/detail',
                                  extra: session,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const PatientBottomNavBar(currentIndex: 0),
      ),
    );
  }
}

class _PatientFeedbackCard extends StatefulWidget {
  final String patientId;

  const _PatientFeedbackCard({required this.patientId});

  @override
  State<_PatientFeedbackCard> createState() => _PatientFeedbackCardState();
}

class _PatientFeedbackCardState extends State<_PatientFeedbackCard> {
  late final ExerciseRepository _repository;
  late Future<String?> _feedbackFuture;

  @override
  void initState() {
    super.initState();
    _repository = ExerciseRepository(Supabase.instance.client);
    _loadFeedback();
  }

  @override
  void didUpdateWidget(covariant _PatientFeedbackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) _loadFeedback();
  }

  void _loadFeedback() {
    _feedbackFuture = _repository.fetchLatestCaregiverFeedback(
      widget.patientId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.bannerStart, AppColors.bannerEnd],
                ),
              ),
              child: Row(
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedHeartCheck,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Pesan dari Pendamping',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FutureBuilder<String?>(
                future: _feedbackFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator(
                      color: AppColors.primary,
                    );
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is AppException
                        ? (snapshot.error! as AppException).message
                        : 'Pesan pendamping gagal dimuat.';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message,
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(_loadFeedback),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    );
                  }

                  return Text(
                    snapshot.data ??
                        'Pendamping belum mengirim pesan. Tetap semangat berlatih!',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
