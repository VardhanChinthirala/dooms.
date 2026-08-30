import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import 'screen2_control_hub/central_control_hub_screen.dart';
import 'screen3_autonomy_hub/autonomy_hub_screen.dart';
import 'screen4_identity_vault/identity_privacy_vault_screen.dart';
import 'screen5_portfolio/portfolio_hub_screen.dart';

/// Master Viewport Scaffold Container
/// Orchestrates 4-screen navigation matrix (Control Hub, Autonomy Hub, Portfolio Hub, Identity Vault)
/// with isolated per-screen headers and Glassy Brutalist bottom dock.
class MainViewportScaffold extends StatefulWidget {
  const MainViewportScaffold({super.key});

  @override
  State<MainViewportScaffold> createState() => _MainViewportScaffoldState();
}

class _MainViewportScaffoldState extends State<MainViewportScaffold> {
  int _currentIndex = 0; // Default to Central Control Hub (Screen 2)
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: AppColors.glideCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          CentralControlHubScreen(),
          AutonomyHubScreen(),
          PortfolioHubScreen(),
          IdentityPrivacyVaultScreen(),
        ],
      ),
      bottomNavigationBar: _buildGlassyBottomDock(context, palette),
    );
  }

  Widget _buildGlassyBottomDock(BuildContext context, AppPalette palette) {
    final navItems = [
      {'label': 'DIAL', 'icon': Icons.dashboard_outlined, 'index': 0},
      {'label': 'CHIEF', 'icon': Icons.all_inclusive, 'index': 1},
      {'label': 'GROW', 'icon': Icons.show_chart, 'index': 2},
      {'label': 'LOCK', 'icon': Icons.shield_outlined, 'index': 3},
    ];

    final isDark = palette.isDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.zero, // Strict brutalist rectilinear aesthetic
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 16.0,
            sigmaY: 16.0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: palette.dockBackground,
              border: Border.all(
                color: palette.border,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? AppColors.pitchBlack.withOpacity(0.8) : Colors.black.withOpacity(0.12),
                  offset: const Offset(0, 4),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: navItems.map((item) {
                    final int index = item['index'] as int;
                    final bool isSelected = _currentIndex == index;

                    final selectedItemBg = isDark ? AppColors.glassSurface : const Color(0x1F000000);
                    final selectedBorder = isDark ? AppColors.neonLime : AppColors.inkBlack;
                    final activeIconColor = isDark ? AppColors.neonLime : AppColors.inkBlack;
                    final unselectedIconColor = palette.textSubtle;

                    return Expanded(
                      child: InkWell(
                        onTap: () => _onTabSelected(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? selectedItemBg : Colors.transparent,
                            border: isSelected
                                ? Border.all(color: selectedBorder, width: 1.5)
                                : null,
                            boxShadow: isSelected && isDark
                                ? AppColors.neonGlow(spread: 0.5, blurRadius: 8.0)
                                : (isSelected
                                    ? [
                                        const BoxShadow(
                                          color: Colors.black12,
                                          offset: Offset(0, 1),
                                          blurRadius: 2,
                                        )
                                      ]
                                    : null),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                color: isSelected ? activeIconColor : unselectedIconColor,
                                size: 19,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['label'] as String,
                                style: AppTypography.monoSmall.copyWith(
                                  fontSize: 8.5,
                                  color: isSelected ? activeIconColor : unselectedIconColor,
                                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
