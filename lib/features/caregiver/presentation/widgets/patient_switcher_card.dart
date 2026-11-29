import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../patient/domain/models/patient_model.dart';

class PatientSwitcherCard extends StatelessWidget {
  final List<PatientModel> patients;
  final PatientModel? activePatient;
  final int weeklySessionsCount;
  final bool isLoadingWeeklySessions;
  final String? weeklySessionsError;
  final ValueChanged<PatientModel> onSelectPatient;
  final VoidCallback onAddPatient;
  final VoidCallback? onEditActivePatient;

  const PatientSwitcherCard({
    super.key,
    required this.patients,
    required this.activePatient,
    this.weeklySessionsCount = 0,
    this.isLoadingWeeklySessions = false,
    this.weeklySessionsError,
    required this.onSelectPatient,
    required this.onAddPatient,
    this.onEditActivePatient,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pasien Aktif',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: onAddPatient,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedUserAdd01,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tambah',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (patients.isEmpty)
            Text(
              'Belum ada profil pasien. Ketuk Tambah untuk memulai.',
              style: textTheme.bodyMedium,
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: patients.map((patient) {
                  final isSelected = activePatient?.id == patient.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => onSelectPatient(patient),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          patient.nickname,
                          style: textTheme.bodyMedium?.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (activePatient != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primaryContainer,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activePatient!.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              activePatient!.ageYears != null
                                  ? '${activePatient!.relationship} • ${activePatient!.ageYears} tahun'
                                  : activePatient!.relationship,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onEditActivePatient != null)
                        IconButton(
                          tooltip: 'Ubah Profil Pasien',
                          onPressed: onEditActivePatient,
                          icon: const HugeIcon(
                            icon: HugeIcons.strokeRoundedPencilEdit01,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedFire,
                          color: AppColors.success,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            weeklySessionsError ??
                                (isLoadingWeeklySessions
                                    ? 'Menghitung sesi latihan minggu ini...'
                                    : weeklySessionsCount > 0
                                        ? 'Minggu ini sudah berlatih $weeklySessionsCount kali'
                                        : 'Belum ada sesi latihan minggu ini'),
                            style: textTheme.bodyMedium?.copyWith(
                              color: weeklySessionsError == null
                                  ? AppColors.textPrimary
                                  : AppColors.danger,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (isLoadingWeeklySessions)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
