import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

enum LikaButtonVariant { primaryGradient, primarySolid, cream, outline }

/// Reusable button matching LIKA's Figma gradient, dark-green, and cream buttons.
class LikaButton extends StatelessWidget {
  const LikaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LikaButtonVariant.primaryGradient,
    this.icon,
    this.isLoading = false,
    this.height = 52,
    this.borderRadius,
  });

  final String label;
  final VoidCallback? onPressed;
  final LikaButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? AppRadii.buttonRadius.topLeft.x);
    final isDisabled = onPressed == null || isLoading;

    Decoration decoration;
    Color textColor;

    switch (variant) {
      case LikaButtonVariant.primaryGradient:
        decoration = BoxDecoration(
          gradient: isDisabled ? null : AppColors.primaryCtaGradient,
          color: isDisabled ? AppColors.inkMuted.withValues(alpha: 0.35) : null,
          borderRadius: radius,
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primaryBright.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        );
        textColor = Colors.white;
      case LikaButtonVariant.primarySolid:
        decoration = BoxDecoration(
          color: isDisabled ? AppColors.inkMuted.withValues(alpha: 0.35) : AppColors.primary,
          borderRadius: radius,
        );
        textColor = Colors.white;
      case LikaButtonVariant.cream:
        decoration = BoxDecoration(
          gradient: AppColors.creamCtaGradient,
          borderRadius: radius,
          border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
        );
        textColor = AppColors.inkPrimary;
      case LikaButtonVariant.outline:
        decoration = BoxDecoration(
          color: AppColors.surface,
          borderRadius: radius,
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        );
        textColor = AppColors.inkPrimary;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled ? null : onPressed,
        borderRadius: radius,
        child: Ink(
          height: height,
          decoration: decoration,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: textColor,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: textColor, size: 19),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: AppTypography.buttonLg.copyWith(
                          color: textColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
