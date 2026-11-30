import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../exercise/data/exercise_repository.dart';
import '../../../history/data/history_repository.dart';
import '../../../history/domain/models/exercise_history_models.dart';
import '../../../patient/domain/models/patient_model.dart';
import '../../../patient/presentation/cubit/patient_cubit.dart';
import '../../../patient/presentation/cubit/patient_state.dart';
import '../widgets/patient_switcher_card.dart';
import '../widgets/recent_activity_section.dart';

class CaregiverDashboardPage extends StatelessWidget {
  const CaregiverDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final caregiver = context.select((AuthBloc bloc) => bloc.state.caregiver);
    final patientState = context.watch<PatientCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Pendamping'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Profil & Pengaturan Pendamping',
            iconSize: 30,
            onPressed: () => context.push('/caregiver/profile'),
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedUser,
              color: AppColors.primary,
              size: 26,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (patientState.status == PatientStatus.loading &&
                patientState.patients.isEmpty) {
              return const GeriatricLoadingView(
                message: 'Memuat data pasien pendampingan...',
              );
            }

            if (patientState.status == PatientStatus.error &&
                patientState.patients.isEmpty) {
              return GeriatricErrorView(
                message:
                    patientState.errorMessage ?? 'Gagal memuat daftar pasien.',
                onRetry: () {
                  if (caregiver != null) {
                    context.read<PatientCubit>().loadPatients(caregiver.id);
                  }
                },
              );
            }

            final activePatient = patientState.activePatient;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${caregiver?.fullName.isNotEmpty == true ? caregiver!.fullName : "Pendamping"}!',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kelola aktivitas latihan dan pantau perkembangan pasien yang Anda dampingi.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _PatientSwitcherWithWeeklyCount(
                    patients: patientState.patients,
                    activePatient: activePatient,
                    onSelectPatient: (patient) => context
                        .read<PatientCubit>()
                        .selectActivePatient(patient),
                    onAddPatient: () => context.push('/patient/form'),
                    onEditActivePatient: activePatient == null
                        ? null
                        : () => context.push(
                            '/patient/form',
                            extra: activePatient,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (activePatient != null) ...[
                    GeriatricPrimaryButton(
                      label: 'Buka Mode Pasien',
                      iconWidget: const HugeIcon(
                        icon: HugeIcons.strokeRoundedUser,
                        color: AppColors.onPrimary,
                        size: 22,
                      ),
                      onPressed: () {
                        context.read<PatientCubit>().enterPatientMode();
                        context.go('/patient/home');
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GeriatricSecondaryButton(
                      label: 'Lihat Riwayat Latihan',
                      iconWidget: const HugeIcon(
                        icon: HugeIcons.strokeRoundedAnalytics01,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      onPressed: () => context.push('/history'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _CaregiverFeedbackCard(
                      patientId: activePatient.id,
                      patientNickname: activePatient.nickname,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const CaregiverBottomNavBar(currentIndex: 0),
    );
  }
}

class _PatientSwitcherWithWeeklyCount extends StatefulWidget {
  final List<PatientModel> patients;
  final PatientModel? activePatient;
  final ValueChanged<PatientModel> onSelectPatient;
  final VoidCallback onAddPatient;
  final VoidCallback? onEditActivePatient;

  const _PatientSwitcherWithWeeklyCount({
    required this.patients,
    required this.activePatient,
    required this.onSelectPatient,
    required this.onAddPatient,
    required this.onEditActivePatient,
  });

  @override
  State<_PatientSwitcherWithWeeklyCount> createState() =>
      _PatientSwitcherWithWeeklyCountState();
}

class _PatientSwitcherWithWeeklyCountState
    extends State<_PatientSwitcherWithWeeklyCount> {
  final _repository = HistoryRepository(Supabase.instance.client);
  List<ExerciseSessionModel> _sessions = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _loadedPatientId;

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  @override
  void didUpdateWidget(covariant _PatientSwitcherWithWeeklyCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activePatient?.id != widget.activePatient?.id) {
      _fetchSessions();
    }
  }

  Future<void> _fetchSessions() async {
    final patientId = widget.activePatient?.id;
    _loadedPatientId = patientId;
    if (patientId == null) {
      if (mounted) {
        setState(() {
          _sessions = const [];
          _isLoading = false;
          _errorMessage = null;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final sessions = await _repository.fetchSessionsByPatient(patientId);
      if (!mounted || _loadedPatientId != patientId) return;
      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted || _loadedPatientId != patientId) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || _loadedPatientId != patientId) return;
      setState(() {
        _errorMessage = 'Gagal memuat aktivitas latihan.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _sessions.where((session) => session.isCompleted).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final weeklyCompletedCount = completed
        .where((session) => session.startedAt.isAfter(sevenDaysAgo))
        .length;
    final latestCompletedAt = completed.isEmpty
        ? null
        : completed.first.startedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PatientSwitcherCard(
          patients: widget.patients,
          activePatient: widget.activePatient,
          weeklyCompletedCount: weeklyCompletedCount,
          latestCompletedAt: latestCompletedAt,
          hasAnyHistory: _sessions.isNotEmpty,
          onSelectPatient: widget.onSelectPatient,
          onAddPatient: widget.onAddPatient,
          onEditActivePatient: widget.onEditActivePatient,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (widget.activePatient != null)
          RecentActivitySection(
            maxItems: 2,
            patientNickname: widget.activePatient!.nickname,
            sessions: _sessions,
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            onRetry: _fetchSessions,
            onSeeAll: () => context.push('/history'),
            onSessionTap: (session) =>
                context.push('/history/detail', extra: session),
          ),
      ],
    );
  }
}

class _CaregiverFeedbackCard extends StatefulWidget {
  final String patientId;
  final String patientNickname;

  const _CaregiverFeedbackCard({
    required this.patientId,
    required this.patientNickname,
  });

  @override
  State<_CaregiverFeedbackCard> createState() => _CaregiverFeedbackCardState();
}

class _CaregiverFeedbackCardState extends State<_CaregiverFeedbackCard> {
  late final ExerciseRepository _repository;
  late Future<String?> _feedbackFuture;
  String? _feedback;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _repository = ExerciseRepository(Supabase.instance.client);
    _loadFeedback();
  }

  @override
  void didUpdateWidget(covariant _CaregiverFeedbackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.patientId != widget.patientId) _loadFeedback();
  }

  void _loadFeedback() {
    _feedback = null;
    _feedbackFuture = _repository.fetchLatestCaregiverFeedback(
      widget.patientId,
    );
  }

  Future<void> _editFeedback() async {
    final feedback = await showDialog<String>(
      context: context,
      builder: (_) => _FeedbackEditorDialog(initialFeedback: _feedback),
    );
    if (feedback == null || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _repository.saveFeedbackForLatestCompletedSession(
        patientId: widget.patientId,
        feedback: feedback,
      );
      if (mounted) {
        setState(() {
          _feedback = feedback;
          _feedbackFuture = Future.value(feedback);
        });
      }
    } on AppException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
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
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesan Penyemangat',
                          style: textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Untuk ${widget.patientNickname}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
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
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesan pendamping gagal dimuat: ${snapshot.error}',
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

                  final feedback = snapshot.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feedback ??
                            'Belum ada pesan. Tulis pesan penyemangat untuk pasien.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _isSaving ? null : _editFeedback,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const HugeIcon(
                                  icon: HugeIcons.strokeRoundedPencilEdit01,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                          label: Text(
                            feedback == null ? '+ Tulis Pesan' : 'Ubah Pesan',
                          ),
                        ),
                      ),
                    ],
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

class _FeedbackEditorDialog extends StatefulWidget {
  final String? initialFeedback;

  const _FeedbackEditorDialog({required this.initialFeedback});

  @override
  State<_FeedbackEditorDialog> createState() => _FeedbackEditorDialogState();
}

class _FeedbackEditorDialogState extends State<_FeedbackEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialFeedback ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pesan untuk Pasien'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 200,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'Tulis pesan penyemangat...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            final feedback = _controller.text.trim();
            if (feedback.isNotEmpty) Navigator.of(context).pop(feedback);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
