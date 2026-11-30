import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'asawicara_bottom_nav_bar.dart';
/// Bottom Navigation 4 tab khusus Role Pendamping (Caregiver).
class CaregiverBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const CaregiverBottomNavBar({super.key, required this.currentIndex});
  @override
  Widget build(BuildContext context) {
    return AsaWicaraBottomNavBar(
      currentIndex: currentIndex,
      items: const [
        AsaWicaraNavItem(
          label: 'Beranda',
          icon: HugeIcons.strokeRoundedHome01,
        ),
        AsaWicaraNavItem(
          label: 'Pasien',
          icon: HugeIcons.strokeRoundedUserGroup,
        ),
        AsaWicaraNavItem(
          label: 'Riwayat',

          icon: HugeIcons.strokeRoundedClock01,
        ),
        AsaWicaraNavItem(
          label: 'Profil',
          icon: HugeIcons.strokeRoundedUser,
        ),
      ],
      onTap: (index) {
        if (index == currentIndex) return;
        switch (index) {
          case 0:
          context.go('/caregiver/dashboard');
          case 1:
          context.go('/caregiver/patients');
          case 2:
          context.go('/history');
          case 3:
          context.go('/caregiver/profile');
        }
      },
    );
  }
}
/// Bottom Navigation 4 tab khusus Role Pasien (Progres dipisah dari Riwayat).
class PatientBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const PatientBottomNavBar({super.key, required this.currentIndex});
  @override
  Widget build(BuildContext context) {
    return AsaWicaraBottomNavBar(
      currentIndex: currentIndex,
      items: const [
        AsaWicaraNavItem(
          label: 'Beranda',
          icon: HugeIcons.strokeRoundedHome01,
        ),
        AsaWicaraNavItem(
          label: 'Materi',
          icon: HugeIcons.strokeRoundedBookOpen01,
        ),
        AsaWicaraNavItem(
          label: 'Progres',
          icon: HugeIcons.strokeRoundedAnalytics01,
        ),
        AsaWicaraNavItem(

          label: 'Profil',
          icon: HugeIcons.strokeRoundedUser,
        ),
      ],
      onTap: (index) {
        if (index == currentIndex) return;
        switch (index) {
          case 0:
          context.go('/patient/home');
          case 1:
          context.push('/patient/exercise');
          case 2:
          context.go('/patient/progress');
          case 3:
          context.go('/patient/profile');
        }
      },
    );
  }
}
