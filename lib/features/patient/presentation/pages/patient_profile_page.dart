import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/asawicara_scaffold_bg.dart';
import '../../../../core/widgets/geriatric_secondary_button.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../caregiver/presentation/widgets/exit_patient_mode_dialog.dart';
import '../cubit/patient_cubit.dart';

class PatientProfilePage extends StatelessWidget {
  const PatientProfilePage({super.key});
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
    final patient = context.select((PatientCubit c) => c.state.activePatient);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Profil Saya'),
        automaticallyImplyLeading: false,
      ),
      extendBodyBehindAppBar: true,
      body: AsaWicaraBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                // Identitas Pasien (Bukan Pendamping)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),

                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryContainer,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient?.fullName ?? 'Pasien',
                              style: textTheme.titleLarge,
                            ),
                            Text(
                              patient?.ageYears != null
                                  ? 'Panggilan: ${patient!.nickname} • ${patient.ageYears} tahun'
                                  : 'Panggilan: ${patient?.nickname ?? "-"}',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Navigasi ke Tentang & Kredit
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    leading: const HugeIcon(
                      icon: HugeIcons.strokeRoundedInformationCircle,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    title: Text(
                      'Tentang AsaWicara',
                      style: textTheme.titleLarge?.copyWith(fontSize: 17),
                    ),
                    subtitle: const Text('Informasi aplikasi & tim pengembang'),
                    trailing: const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onTap: () => context.push('/about'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                // Pengaman keluar ke Mode Pendamping
                GeriatricSecondaryButton(
                  label: 'Keluar ke Mode Pendamping',
                  icon: Icons.lock_open_rounded,
                  onPressed: () => _handleExitPatientMode(context),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const PatientBottomNavBar(currentIndex: 3),
    );
  }
}
