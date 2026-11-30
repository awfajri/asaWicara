import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../theme/app_colors.dart';
class AsaWicaraNavItem {
  final String label;
  final List<List<dynamic>> icon;
  const AsaWicaraNavItem({required this.label, required this.icon});
}
class AsaWicaraBottomNavBar extends StatelessWidget {
  final List<AsaWicaraNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  const AsaWicaraBottomNavBar({
      super.key,
      required this.items,
      required this.currentIndex,
      required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Container(

      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = index == currentIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                        ? AppColors.primaryContainer
                        : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: item.icon,
                            size: 22,
                            color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                              color: isSelected
                              ? AppColors.primary

                              : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
            }),
          ),
        ),
      ),
    );
  }
}
