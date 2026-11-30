import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/asawicara_scaffold_bg.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../../history/data/history_repository.dart';
import '../../../history/domain/models/exercise_history_models.dart';
import '../cubit/patient_cubit.dart';

class PatientProgressPage extends StatefulWidget {
  const PatientProgressPage({super.key});
  @override
  State<PatientProgressPage> createState() => _PatientProgressPageState();
}

class _PatientProgressPageState extends State<PatientProgressPage> {
  final _historyRepo = HistoryRepository(Supabase.instance.client);
  Future<List<ExerciseSessionModel>>? _sessionsFuture;
  String? _loadedPatientId;
  void _syncPatientSessions(String patientId) {
    if (_loadedPatientId == patientId && _sessionsFuture != null) return;
    _loadedPatientId = patientId;
    _sessionsFuture = _historyRepo.fetchSessionsByPatient(patientId);
  }

  void _retry(String patientId) {
    setState(() {
      _sessionsFuture = _historyRepo.fetchSessionsByPatient(patientId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final activePatient = context.select(
      (PatientCubit c) => c.state.activePatient,
    );
    if (activePatient != null) {
      _syncPatientSessions(activePatient.id);
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Progres Latihan Saya'),
        automaticallyImplyLeading: false,
      ),
      extendBodyBehindAppBar: true,
      body: AsaWicaraBackground(
        child: SafeArea(
          child: activePatient == null
              ? const GeriatricEmptyView(
                  title: 'Pasien Belum Dipilih',
                  subtitle:
                      'Silakan pilih profil pasien melalui Mode Pendamping.',
                )
              : FutureBuilder<List<ExerciseSessionModel>>(
                  future: _sessionsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const GeriatricLoadingView(
                        message: 'Memuat progres latihan Anda...',
                      );
                    }
                    if (snapshot.hasError) {
                      return GeriatricErrorView(
                        message: 'Gagal memuat data progres latihan.',
                        onRetry: () => _retry(activePatient.id),
                      );
                    }
                    final sessions = snapshot.data ?? const [];
                    if (sessions.isEmpty) {
                      return GeriatricEmptyView(
                        title: 'Belum Ada Progres',
                        subtitle:
                            'Mulai latihan vokal A-I-U-E-O pertama Anda hari ini.',

                        actionLabel: 'Mulai Latihan',
                        onAction: () => context.push('/patient/exercise'),
                      );
                    }
                    final completed = sessions
                        .where((s) => s.isCompleted)
                        .toList();
                    final sevenDaysAgo = DateTime.now().subtract(
                      const Duration(days: 7),
                    );
                    final weeklyCount = completed
                        .where((s) => s.startedAt.isAfter(sevenDaysAgo))
                        .length;
                    final totalSeconds = sessions.fold<int>(
                      0,
                      (sum, s) => sum + s.durationSeconds,
                    );
                    final latestCompleted = completed.isNotEmpty
                        ? completed.first
                        : null;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProgressMetricCard(
                            icon: HugeIcons.strokeRoundedCalendarCheckIn01,
                            label: 'Sesi Selesai Minggu Ini',
                            value: '$weeklyCount sesi',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _ProgressMetricCard(
                            icon: HugeIcons.strokeRoundedCheckmarkCircle01,
                            label: 'Total Sesi Selesai',
                            value:
                                '${completed.length} dari ${sessions.length} sesi',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _ProgressMetricCard(
                            icon: HugeIcons.strokeRoundedClock01,
                            label: 'Total Durasi Latihan',
                            value: DateFormatter.formatDuration(totalSeconds),
                          ),
                          if (latestCompleted != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _ProgressMetricCard(
                              icon: HugeIcons.strokeRoundedMic01,
                              label: 'Latihan Selesai Terakhir',
                              value: DateFormatter.formatFullDateTime(
                                latestCompleted.startedAt,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          GeriatricSecondaryButton(
                            label: 'Buka Riwayat Rekaman',
                            icon: Icons.history_rounded,
                            onPressed: () => context.push('/history'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
      bottomNavigationBar: const PatientBottomNavBar(currentIndex: 2),
    );
  }
}

class _ProgressMetricCard extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String label;
  final String value;
  const _ProgressMetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,

            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: HugeIcon(icon: icon, color: AppColors.primary, size: 22),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
