import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum BrutalistButtonVariant {
  neonPrimary, // #C6FF33 Lime
  electricViolet, // #7D39EB Volatility Axis
  charcoalDark, // Dark block with border
  pureWhite, // White block
  doomRed, // #FF2A4B Impulse
}

/// Glassy Brutalist Button with 3D Mechanical Press Curves (80ms easeOutBack)
/// and Neon-Lime Frosted Flash Overlay Physics
class BrutalistButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final BrutalistButtonVariant variant;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final double? width;
  final double height;
  final double shadowOffset;
  final bool isLoading;

  const BrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrutalistButtonVariant.neonPrimary,
    this.leadingIcon,
    this.trailingIcon,
    this.width,
    this.height = 54.0,
    this.shadowOffset = 4.0,
    this.isLoading = false,
  });

  @override
  State<BrutalistButton> createState() => _BrutalistButtonState();
}

class _BrutalistButtonState extends State<BrutalistButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _depthAnimation;
  late Animation<double> _flashAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );

    _depthAnimation = CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeIn,
    );

    _flashAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Color _backgroundColor(BuildContext context) {
    final isDark = AppColors.isDark(context);
    switch (widget.variant) {
      case BrutalistButtonVariant.neonPrimary:
        return AppColors.neonLime;
      case BrutalistButtonVariant.electricViolet:
        return isDark ? AppColors.electricViolet : AppColors.electricVioletLight;
      case BrutalistButtonVariant.charcoalDark:
        return isDark ? AppColors.pitchBlack : AppColors.inkBlack;
      case BrutalistButtonVariant.pureWhite:
        return isDark ? AppColors.pureWhite : AppColors.paperSurface;
      case BrutalistButtonVariant.doomRed:
        return AppColors.doomRed;
    }
  }

  Color _foregroundColor(BuildContext context) {
    final isDark = AppColors.isDark(context);
    switch (widget.variant) {
      case BrutalistButtonVariant.neonPrimary:
        return AppColors.pitchBlack;
      case BrutalistButtonVariant.pureWhite:
        return isDark ? AppColors.pitchBlack : AppColors.inkBlack;
      case BrutalistButtonVariant.electricViolet:
      case BrutalistButtonVariant.charcoalDark:
      case BrutalistButtonVariant.doomRed:
        return AppColors.pureWhite;
    }
  }

  Color _borderColor(BuildContext context) {
    final isDark = AppColors.isDark(context);
    switch (widget.variant) {
      case BrutalistButtonVariant.neonPrimary:
        return AppColors.pitchBlack;
      case BrutalistButtonVariant.electricViolet:
        return isDark ? AppColors.pureWhite : AppColors.inkBlack;
      case BrutalistButtonVariant.charcoalDark:
        return isDark ? AppColors.pureWhite : AppColors.inkBlack;
      case BrutalistButtonVariant.pureWhite:
        return isDark ? AppColors.pitchBlack : AppColors.inkBlack;
      case BrutalistButtonVariant.doomRed:
        return isDark ? AppColors.pureWhite : AppColors.inkBlack;
    }
  }

  Color _dropPlateColor(BuildContext context) {
    final isDark = AppColors.isDark(context);
    switch (widget.variant) {
      case BrutalistButtonVariant.neonPrimary:
        return isDark ? AppColors.pureWhite : AppColors.inkBlack;
      case BrutalistButtonVariant.electricViolet:
        return AppColors.neonLime;
      default:
        return isDark ? AppColors.neonLime : AppColors.inkBlack;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;
    final isDark = AppColors.isDark(context);
    final bgColor = isEnabled ? _backgroundColor(context) : (isDark ? AppColors.darkGray : const Color(0xFFD1D5DB));
    final fgColor = _foregroundColor(context);
    final borderColor = _borderColor(context);
    final dropPlateColor = _dropPlateColor(context);

    return SizedBox(
      width: widget.width,
      height: widget.height + widget.shadowOffset,
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, _) {
          final double depthProgress = _depthAnimation.value;
          final double currentLeft = depthProgress * widget.shadowOffset;
          final double currentTop = depthProgress * widget.shadowOffset;
          final double currentRight = (1.0 - depthProgress) * widget.shadowOffset;
          final double currentBottom = (1.0 - depthProgress) * widget.shadowOffset;

          return Stack(
            children: [
              // Background Brutalist Zero-Blur Drop Plate
              if (widget.shadowOffset > 0 && depthProgress < 0.95)
                Positioned(
                  left: widget.shadowOffset,
                  top: widget.shadowOffset,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dropPlateColor,
                      border: Border.all(
                        color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                        width: AppColors.borderWidth,
                      ),
                    ),
                  ),
                ),

              // Foreground Interactive Surface with 3D Depth Compression
              Positioned(
                left: currentLeft,
                top: currentTop,
                right: currentRight,
                bottom: currentBottom,
                child: GestureDetector(
                  onTapDown: isEnabled
                      ? (_) {
                          HapticFeedback.lightImpact();
                          _pressController.forward();
                        }
                      : null,
                  onTapUp: isEnabled
                      ? (_) {
                          _pressController.reverse();
                          widget.onPressed?.call();
                        }
                      : null,
                  onTapCancel: () {
                    if (_pressController.value > 0) {
                      _pressController.reverse();
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(
                        color: borderColor,
                        width: AppColors.borderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Button Content
                        widget.isLoading
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (widget.leadingIcon != null) ...[
                                    widget.leadingIcon!,
                                    const SizedBox(width: 8),
                                  ],
                                  Flexible(
                                    child: Text(
                                      widget.label.toUpperCase(),
                                      style: AppTypography.brutalistAction.copyWith(
                                        color: fgColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (widget.trailingIcon != null) ...[
                                    const SizedBox(width: 8),
                                    widget.trailingIcon!,
                                  ],
                                ],
                              ),

                        // Subtle Neon-Lime Frosted Flash Overlay on Mechanical Press
                        if (_flashAnimation.value > 0.01)
                          Positioned.fill(
                            child: Container(
                              color: AppColors.neonLimeFlash.withOpacity(
                                0.35 * _flashAnimation.value,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
