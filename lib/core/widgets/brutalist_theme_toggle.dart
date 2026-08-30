import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../state/dooms_app_state.dart';

/// Compact 3D Mechanical Header Theme Toggle Button
/// Fits in top-right headers across all screens with rotation micro-animation and haptic feedback.
class BrutalistThemeIconButton extends StatefulWidget {
  final bool showLabel;
  final double size;

  const BrutalistThemeIconButton({
    super.key,
    this.showLabel = true,
    this.size = 36.0,
  });

  @override
  State<BrutalistThemeIconButton> createState() => _BrutalistThemeIconButtonState();
}

class _BrutalistThemeIconButtonState extends State<BrutalistThemeIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _rotationAnim = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(DoomsAppState state) {
    HapticFeedback.mediumImpact();
    if (state.isDarkMode) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    state.toggleAppTheme();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final isDark = state.isDarkMode;

    // Sync animation with state if needed
    if (isDark && _controller.value > 0.5) {
      _controller.reverse();
    } else if (!isDark && _controller.value < 0.5) {
      _controller.forward();
    }

    return GestureDetector(
      onTap: () => _handleTap(state),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: AppColors.glideCurve,
        padding: EdgeInsets.symmetric(
          horizontal: widget.showLabel ? 8.0 : 6.0,
          vertical: 4.0,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
          border: Border.all(
            color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? AppColors.neonLime.withOpacity(0.3) : Colors.black,
              offset: const Offset(2.5, 2.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _rotationAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  size: 16,
                  color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
                ),
              ),
            ),
            if (widget.showLabel) ...[
              const SizedBox(width: 6),
              Text(
                isDark ? 'DARK' : 'LIGHT',
                style: AppTypography.brutalistAction.copyWith(
                  fontSize: 10,
                  color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full-Width Interactive Segmented Theme Selector for Screen 4 (Identity Vault)
/// Provides instant visual preview of Obsidian Void (Dark) vs Acid Paper (Light)
class BrutalistThemeSegmentedSwitch extends StatelessWidget {
  const BrutalistThemeSegmentedSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final isDark = state.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // Option 1: OBSIDIAN VOID (DARK)
            Expanded(
              child: _buildThemeCard(
                context: context,
                title: 'OBSIDIAN VOID',
                subtitle: 'Dark // Neon Lime // Cyber Glass',
                isSelected: isDark,
                previewBg: AppColors.pitchBlack,
                previewAccent: AppColors.neonLime,
                previewText: AppColors.pureWhite,
                icon: Icons.nightlight_round,
                onTap: () {
                  if (!isDark) {
                    HapticFeedback.heavyImpact();
                    state.setThemeMode(ThemeMode.dark);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),

            // Option 2: ACID PAPER (LIGHT)
            Expanded(
              child: _buildThemeCard(
                context: context,
                title: 'ACID PAPER',
                subtitle: 'Light // Matte Charcoal // Pure White',
                isSelected: !isDark,
                previewBg: AppColors.pureWhite,
                previewAccent: AppColors.charcoalDark,
                previewText: AppColors.charcoalDark,
                icon: Icons.wb_sunny_outlined,
                onTap: () {
                  if (isDark) {
                    HapticFeedback.heavyImpact();
                    state.setThemeMode(ThemeMode.light);
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildThemeCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isSelected,
    required Color previewBg,
    required Color previewAccent,
    required Color previewText,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = AppColors.isDark(context);
    final activeBorderColor = isSelected
        ? (isDark ? AppColors.neonLime : AppColors.charcoalDark)
        : AppColors.of(context).border;
    final activeBgColor = isSelected
        ? (isDark ? const Color(0x1FC6FF33) : const Color(0x0A000000))
        : AppColors.of(context).surfaceGlass;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: AppColors.glideCurve,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: activeBgColor,
          border: Border.all(
            color: activeBorderColor,
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: isDark
                        ? AppColors.neonLime.withOpacity(0.4)
                        : Colors.black,
                    offset: const Offset(3.5, 3.5),
                    blurRadius: 0,
                  ),
                ]
              : AppColors.brutalistShadow(
                  color: isDark ? Colors.black : const Color(0x33000000),
                  offset: 2.0,
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row with Icon & Active Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? (isDark ? AppColors.neonLime : AppColors.charcoalDark)
                      : AppColors.of(context).textSubtle,
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppColors.neonLime,
                    child: Text(
                      'ACTIVE',
                      style: AppTypography.brutalistAction.copyWith(
                        fontSize: 9,
                        color: AppColors.pitchBlack,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Mini Palette Swatch Preview
            Container(
              height: 28,
              decoration: BoxDecoration(
                color: previewBg,
                border: Border.all(color: previewAccent, width: 1.0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    color: previewAccent,
                  ),
                  Text(
                    'dooms.',
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: previewText,
                    ),
                  ),
                  Container(
                    width: 12,
                    height: 12,
                    color: AppColors.electricViolet,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              title,
              style: AppTypography.titleSmallOf(context).copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? (isDark ? AppColors.neonLime : AppColors.charcoalDark)
                    : AppColors.of(context).textPrimary,
              ),
            ),
            const SizedBox(height: 3),

            // Subtitle
            Text(
              subtitle,
              style: AppTypography.captionOf(context).copyWith(
                fontSize: 10,
                color: AppColors.of(context).textSubtle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
