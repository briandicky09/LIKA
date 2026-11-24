import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

/// Visual hierarchy variants for all LIKA CTAs.
enum LikaButtonVariant {
  primaryGradient,
  primarySolid,
  secondary,
  cream,
  outline,
  text,
  destructive,
  success,
}

/// Height and spacing presets for LIKA buttons.
enum LikaButtonSize { compact, regular, large }

/// Standardized button system supporting primary, secondary, outline, text,
/// destructive, success, disabled, loading, full-width, compact, and pill forms.
class LikaButton extends StatefulWidget {
  const LikaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LikaButtonVariant.primaryGradient,
    this.size = LikaButtonSize.regular,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isPill = false,
    this.height,
    this.borderRadius,
  });

  final String label;
  final VoidCallback? onPressed;
  final LikaButtonVariant variant;
  final LikaButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isFullWidth;
  final bool isPill;
  final double? height;
  final double? borderRadius;

  @override
  State<LikaButton> createState() => _LikaButtonState();
}

class _LikaButtonState extends State<LikaButton> {
  bool _pressed = false;

  double get _resolvedHeight {
    if (widget.height != null) return widget.height!;
    switch (widget.size) {
      case LikaButtonSize.compact:
        return 40;
      case LikaButtonSize.regular:
        return 50;
      case LikaButtonSize.large:
        return 54;
    }
  }

  EdgeInsets get _resolvedPadding {
    switch (widget.size) {
      case LikaButtonSize.compact:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
      case LikaButtonSize.regular:
        return const EdgeInsets.symmetric(horizontal: 18, vertical: 10);
      case LikaButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 22, vertical: 12);
    }
  }

  double get _resolvedFontSize {
    switch (widget.size) {
      case LikaButtonSize.compact:
        return 13;
      case LikaButtonSize.regular:
        return 15.5;
      case LikaButtonSize.large:
        return 16.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;
    final radiusValue = widget.isPill
        ? 999.0
        : (widget.borderRadius ?? AppRadii.buttonRadius.topLeft.x);
    final radius = BorderRadius.circular(radiusValue);

    Decoration decoration;
    Color textColor;

    switch (widget.variant) {
      case LikaButtonVariant.primaryGradient:
        decoration = BoxDecoration(
          gradient: isDisabled ? null : AppColors.primaryCtaGradient,
          color: isDisabled ? AppColors.inkMuted.withValues(alpha: 0.25) : null,
          borderRadius: radius,
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primaryBright.withValues(alpha: 0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        );
        textColor = isDisabled ? AppColors.inkMuted : Colors.white;
      case LikaButtonVariant.primarySolid:
        decoration = BoxDecoration(
          color: isDisabled
              ? AppColors.inkMuted.withValues(alpha: 0.25)
              : AppColors.primary,
          borderRadius: radius,
        );
        textColor = isDisabled ? AppColors.inkMuted : Colors.white;
      case LikaButtonVariant.secondary:
        decoration = BoxDecoration(
          color: isDisabled
              ? AppColors.inkMuted.withValues(alpha: 0.14)
              : AppColors.tileGreenBg,
          borderRadius: radius,
          border: Border.all(
            color: isDisabled
                ? AppColors.borderSubtle
                : AppColors.primary.withValues(alpha: 0.22),
          ),
        );
        textColor = isDisabled ? AppColors.inkMuted : AppColors.primary;
      case LikaButtonVariant.cream:
        decoration = BoxDecoration(
          gradient: isDisabled ? null : AppColors.creamCtaGradient,
          color: isDisabled ? AppColors.inkMuted.withValues(alpha: 0.22) : null,
          borderRadius: radius,
          border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
        );
        textColor = isDisabled ? AppColors.inkMuted : AppColors.inkPrimary;
      case LikaButtonVariant.outline:
        decoration = BoxDecoration(
          color: AppColors.surface,
          borderRadius: radius,
          border: Border.all(
            color: isDisabled ? AppColors.borderSubtle : AppColors.primary,
            width: 1.2,
          ),
        );
        textColor = isDisabled ? AppColors.inkMuted : AppColors.primary;
      case LikaButtonVariant.text:
        decoration = BoxDecoration(
          color: Colors.transparent,
          borderRadius: radius,
        );
        textColor = isDisabled ? AppColors.inkMuted : AppColors.primary;
      case LikaButtonVariant.destructive:
        decoration = BoxDecoration(
          color: isDisabled
              ? AppColors.inkMuted.withValues(alpha: 0.2)
              : AppColors.dangerBg,
          borderRadius: radius,
          border: Border.all(
            color: isDisabled
                ? AppColors.borderSubtle
                : AppColors.dangerText.withValues(alpha: 0.35),
          ),
        );
        textColor = isDisabled ? AppColors.inkMuted : AppColors.dangerText;
      case LikaButtonVariant.success:
        decoration = BoxDecoration(
          color: isDisabled ? AppColors.successBg : AppColors.primary,
          borderRadius: radius,
        );
        textColor = isDisabled ? AppColors.successText : Colors.white;
    }

    final childContent = widget.isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: textColor,
            ),
          )
        : Row(
            mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: textColor, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.buttonLg.copyWith(
                    color: textColor,
                    fontSize: _resolvedFontSize,
                    fontWeight: widget.variant == LikaButtonVariant.text
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: 6),
                Icon(widget.trailingIcon, color: textColor, size: 17),
              ],
            ],
          );

    return AnimatedScale(
      scale: _pressed && !isDisabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: widget.size == LikaButtonSize.compact ? 42 : 48,
          minWidth: widget.isFullWidth ? double.infinity : 48,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isDisabled ? null : widget.onPressed,
            onHighlightChanged: (v) {
              if (mounted) setState(() => _pressed = v);
            },
            borderRadius: radius,
            child: Ink(
              height: _resolvedHeight,
              padding: _resolvedPadding,
              decoration: decoration,
              child: Center(
                widthFactor: widget.isFullWidth ? null : 1.0,
                child: childContent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum LikaIconButtonStyle { surface, tinted, translucent, destructive }

/// Accessible 48x48 icon button with optional notification/cart badge.
class LikaIconButton extends StatelessWidget {
  const LikaIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.style = LikaIconButtonStyle.surface,
    this.badgeCount = 0,
    this.iconColor,
    this.size = 48,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final LikaIconButtonStyle style;
  final int badgeCount;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Border? border;

    switch (style) {
      case LikaIconButtonStyle.surface:
        bg = AppColors.surface;
        fg = iconColor ?? AppColors.inkPrimary;
        border = Border.all(color: AppColors.borderSubtle);
      case LikaIconButtonStyle.tinted:
        bg = AppColors.tileGreenBg;
        fg = iconColor ?? AppColors.primary;
      case LikaIconButtonStyle.translucent:
        bg = Colors.black.withValues(alpha: 0.42);
        fg = iconColor ?? Colors.white;
      case LikaIconButtonStyle.destructive:
        bg = AppColors.dangerBg;
        fg = iconColor ?? AppColors.dangerText;
    }

    final btn = Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip ?? '',
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(999),
                child: Ink(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: border,
                  ),
                  child: Icon(icon, size: 20, color: fg),
                ),
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                right: -2,
                top: -2,
                child: AnimatedScale(
                  scale: badgeCount > 0 ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentOrange,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: AppTypography.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return btn;
  }
}

/// Standardized Floating Action Button for LIKA screens.
class LikaFab extends StatelessWidget {
  const LikaFab({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.label,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      return FloatingActionButton.extended(
        onPressed: onPressed,
        tooltip: tooltip,
        backgroundColor: AppColors.primaryBright,
        foregroundColor: Colors.white,
        icon: Icon(icon),
        label: Text(
          label!,
          style: AppTypography.label.copyWith(color: Colors.white),
        ),
      );
    }
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: AppColors.primaryBright,
      foregroundColor: Colors.white,
      child: Icon(icon),
    );
  }
}

/// Offline demo social / quick authentication button with clear label.
class LikaSocialAuthButton extends StatelessWidget {
  const LikaSocialAuthButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Masuk Demo via $label',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            width: 72,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: AppColors.inkPrimary),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
