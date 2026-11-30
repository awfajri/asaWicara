import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/asawicara_scaffold_bg.dart';
import '../../../../core/widgets/geriatric_primary_button.dart';
import '../../../../core/widgets/role_bottom_nav_bars.dart';
import '../../../../core/widgets/state_feedback_views.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/models/patient_model.dart';
import '../cubit/patient_cubit.dart';
import '../cubit/patient_state.dart';
class PatientListPage extends StatelessWidget {
  const PatientListPage({super.key});
  @override
  Widget build(BuildContext context) {
    final caregiverId = context.select((AuthBloc b) => b.state.caregiver?.id);
    final patientState = context.watch<PatientCubit>().state;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Kelola Pasien'),
        automaticallyImplyLeading: false,
      ),
      extendBodyBehindAppBar: true,
      body: AsaWicaraBackground(
        child: SafeArea(
          child: _buildBody(context, caregiverId, patientState),
        ),
      ),
      bottomNavigationBar: const CaregiverBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildBody(
    BuildContext context,
    String? caregiverId,
    PatientState state,
  ) {
    if (state.status == PatientStatus.loading && state.patients.isEmpty) {
      return const GeriatricLoadingView(
        message: 'Memuat daftar profil pasien...',
      );
    }
    if (state.status == PatientStatus.error && state.patients.isEmpty) {
      return GeriatricErrorView(
        message: state.errorMessage ?? 'Gagal memuat daftar pasien.',
        onRetry: () {
          if (caregiverId != null) {
            context.read<PatientCubit>().loadPatients(caregiverId);
          }
        },
      );
    }
    if (state.patients.isEmpty) {
      return GeriatricEmptyView(
        title: 'Belum Ada Pasien',
        subtitle:
        'Tambahkan profil pasien lansia terlebih dahulu untuk memulai latihan.',
        icon: Icons.elderly_rounded,
        actionLabel: 'Tambah Pasien',
        onAction: () => context.push('/patient/form'),
      );
    }
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              if (caregiverId != null) {
                await context.read<PatientCubit>().loadPatients(caregiverId);
              }
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: state.patients.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final patient = state.patients[index];

                final isSelected = state.activePatient?.id == patient.id;
                return _PatientManagementTile(
                  patient: patient,
                  isSelected: isSelected,
                  onSelect: () => context
                  .read<PatientCubit>()
                  .selectActivePatient(patient),
                  onEdit: () => context.push('/patient/form', extra: patient),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: GeriatricPrimaryButton(
            label: 'Tambah Pasien',
            icon: Icons.person_add_alt_1_rounded,
            onPressed: () => context.push('/patient/form'),
          ),
        ),
      ],
    );
  }
}
class _PatientManagementTile extends StatelessWidget {
  final PatientModel patient;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  const _PatientManagementTile({
      required this.patient,
      required this.isSelected,
      required this.onSelect,
      required this.onEdit,
  });
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.white,
            width: isSelected ? 2 : 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: isSelected
              ? AppColors.primary
              : AppColors.primaryContainer,
              child: HugeIcon(
                icon: isSelected
                ? HugeIcons.strokeRoundedCheckmarkCircle01
                : HugeIcons.strokeRoundedUser,
                color: isSelected ? Colors.white : AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          patient.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: textTheme.titleLarge?.copyWith(fontSize: 17),
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Aktif',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    patient.ageYears != null
                    ? '${patient.nickname} • ${patient.relationship} • ${patient.ageYears} tahun'
                    : '${patient.nickname} • ${patient.relationship}',
                    style: textTheme.bodyMedium?.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit profil pasien',
              onPressed: onEdit,
              icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedPencilEdit01,
                color: AppColors.primary,
                size: 22,
              ),
            ),
          ],
        ),
      ),

    );
  }
}
