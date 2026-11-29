import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class GeriatricSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final VoidCallback? onPressed;
  final Color? borderColor;
  final Color? textColor;

  const GeriatricSecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    required this.onPressed,
    this.borderColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = textColor ?? AppColors.primary;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: double.infinity,
        height: 58,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.primaryContainer,
            foregroundColor: effectiveColor,
            side: BorderSide(color: borderColor ?? effectiveColor, width: 1.6),
            shape: const StadiumBorder(),
            padding: EdgeInsets.symmetric(
              horizontal: constraints.maxWidth < 150 ? 8 : 20,
            ),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: effectiveColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (iconWidget != null || icon != null) ...[
                const SizedBox(width: 8),
                iconWidget ?? Icon(icon, size: 20, color: effectiveColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
