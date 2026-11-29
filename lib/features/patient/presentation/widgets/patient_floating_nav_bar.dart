import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/theme/app_colors.dart';

class PatientFloatingNavBar extends StatelessWidget {
  final VoidCallback onExerciseTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onExitPatientModeTap;

  const PatientFloatingNavBar({
    super.key,
    required this.onExerciseTap,
    required this.onHistoryTap,
    required this.onExitPatientModeTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        final showHomeLabel = constraints.maxWidth >= 300;
        final radius = compact ? 20.0 : 24.0;
        return Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(
            compact ? 12 : 20,
            0,
            compact ? 12 : 20,
            16,
          ),
          padding: EdgeInsets.all(compact ? 6 : 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(40),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 4 : 6,
                    6,
                    showHomeLabel ? 12 : 4,
                    6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: radius,
                        backgroundColor: AppColors.primary,
                        child: const HugeIcon(
                          icon: HugeIcons.strokeRoundedHome01,
                          color: AppColors.onPrimary,
                          size: 20,
                        ),
                      ),
                      if (showHomeLabel) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Beranda',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _CircleNavButton(
                tooltip: 'Mulai Latihan',
                icon: HugeIcons.strokeRoundedBookOpen01,
                radius: radius,
                onTap: onExerciseTap,
              ),
              _CircleNavButton(
                tooltip: 'Riwayat Latihan',
                icon: HugeIcons.strokeRoundedAnalytics01,
                radius: radius,
                onTap: onHistoryTap,
              ),
              _CircleNavButton(
                tooltip: 'Mode Pendamping',
                icon: HugeIcons.strokeRoundedUser,
                radius: radius,
                onTap: onExitPatientModeTap,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircleNavButton extends StatelessWidget {
  final String tooltip;
  final List<List<dynamic>> icon;
  final double radius;
  final VoidCallback onTap;

  const _CircleNavButton({
    required this.tooltip,
    required this.icon,
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.primary,
          child: HugeIcon(icon: icon, color: AppColors.onPrimary, size: 20),
        ),
      ),
    );
  }
}
