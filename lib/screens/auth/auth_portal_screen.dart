import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_button.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../core/widgets/dooms_brand_logo.dart';
import '../../state/dooms_app_state.dart';
import 'widgets/email_auth_bottom_sheet.dart';

/// Phase 2: Frosted Glass Brutalist Authentication Portal Screen
/// Minimalist presentation layer with zero telemetry clutter.
/// Features a dynamic theme canvas (Absolute Black #000000 in Dark, Pure White #FFFFFF in Light)
/// Primary Action: "CONTINUE WITH EMAIL →" (Frosted credentials bottom sheet)
class AuthPortalScreen extends StatefulWidget {
  const AuthPortalScreen({super.key});

  @override
  State<AuthPortalScreen> createState() => _AuthPortalScreenState();
}

class _AuthPortalScreenState extends State<AuthPortalScreen> {
  String? _errorMessage;

  void _handleEmailAuth(BuildContext context, DoomsAppState state) {
    setState(() => _errorMessage = null);
    state.clearAuthError();
    HapticFeedback.mediumImpact();
    EmailAuthBottomSheet.show(
      context: context,
      onSignIn: (email, password) async {
        await state.signInWithEmail(email: email, password: password);
      },
      onSignUp: (email, password, fullName, monthlyIncome, monthlySavingsTarget) async {
        state.submitRegistrationForm(
          email: email,
          password: password,
          fullName: fullName,
          monthlyIncome: monthlyIncome,
          monthlySavingsTarget: monthlySavingsTarget,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Background Subtle Geometric Grid Accents
            Positioned.fill(
              child: Opacity(
                opacity: isDark ? 0.04 : 0.06,
                child: CustomPaint(
                  painter: _AuthGridPainter(gridColor: palette.textPrimary),
                ),
              ),
            ),

            // Top Status Bar
            Positioned(
              top: 16,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const DoomsBrandLogo(
                        size: 26,
                        hasBorder: false,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: AppColors.neonLime,
                        child: Text(
                          'AUTH.GATE',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppColors.pitchBlack,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('dooms.', style: AppTypography.brandDisplayOf(context).copyWith(fontSize: 20)),
                    ],
                  ),
                  const BrutalistThemeIconButton(),
                ],
              ),
            ),

            // Main Authentication Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 64),

                  // Official Logo Hero Badge
                  const DoomsBrandLogo(
                    size: 64.0,
                    hasBorder: true,
                    hasShadow: true,
                  ),
                  const SizedBox(height: 16),

                  // Eyebrow Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.surfaceGlass,
                      border: Border.all(color: palette.accentLime, width: 1.0),
                    ),
                    child: Text(
                      'SECURE IDENTITY PROTOCOL // PHASE 2',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hero Title
                  Text(
                    'HIJACK DOOM SPENDING.\nRECLAIM AUTONOMY.',
                    style: AppTypography.brandDisplayOf(context).copyWith(
                      fontSize: 30,
                      height: 1.05,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Subtitle Description
                  Text(
                    'A ruthless behavioral finance engine for Indian Gen Z. Transform micro-leak dopamine purchases into an impenetrable Fund of Freedom.',
                    style: AppTypography.bodyRegularOf(context).copyWith(
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),

                  // High-Visibility Brutalist Error Display Banner (Local & State Rollback)
                  if ((_errorMessage ?? state.authErrorMessage) != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.doomRed.withOpacity(0.18),
                        border: Border.all(color: AppColors.doomRed, width: 2.0),
                        boxShadow: isDark ? AppColors.neonGlow(color: AppColors.doomRed, spread: 0.8, blurRadius: 10.0) : null,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.doomRed, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage ?? state.authErrorMessage!,
                              style: AppTypography.monoSmall.copyWith(
                                color: isDark ? AppColors.pureWhite : AppColors.doomRed,
                                fontWeight: FontWeight.w800,
                                fontSize: 10.5,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.doomRed, size: 16),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() => _errorMessage = null);
                              state.clearAuthError();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],

                  const Spacer(),

                  // ===========================================================
                  // PRIMARY AUTHENTICATION ACTION: CONTINUE WITH EMAIL
                  // ===========================================================
                  BrutalistButton(
                    label: 'CONTINUE WITH EMAIL →',
                    variant: BrutalistButtonVariant.neonPrimary,
                    onPressed: () => _handleEmailAuth(context, state),
                    height: 56,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthGridPainter extends CustomPainter {
  final Color gridColor;

  _AuthGridPainter({required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0;

    const double step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthGridPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor;
}
