import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/dooms_brand_logo.dart';

/// Phase 1: The Typographic Marquee Splash Screen
/// 2500ms lifespan ticker block running a smooth linear lower-case logo tape
/// at 60fps/120Hz across a pure white (#FFFFFF) brutalist canvas.
/// Fades out smoothly upon expiration to expose the Authentication Gateway.
class DoomsMarqueeSplash extends StatefulWidget {
  final VoidCallback onSplashComplete;

  const DoomsMarqueeSplash({
    super.key,
    required this.onSplashComplete,
  });

  @override
  State<DoomsMarqueeSplash> createState() => _DoomsMarqueeSplashState();
}

class _DoomsMarqueeSplashState extends State<DoomsMarqueeSplash>
    with TickerProviderStateMixin {
  late final AnimationController _marqueeController;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  Timer? _lifespanTimer;

  @override
  void initState() {
    super.initState();

    // 1. Continuous Linear Marquee Scrolling Controller (60fps/120Hz)
    _marqueeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();

    // 2. Smooth Exit Fade Controller
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // 3. Strict 2500ms Lifespan Duration Block
    _lifespanTimer = Timer(const Duration(milliseconds: 2500), () async {
      if (mounted) {
        await _fadeController.forward();
        if (mounted) {
          widget.onSplashComplete();
        }
      }
    });
  }

  @override
  void dispose() {
    _lifespanTimer?.cancel();
    _marqueeController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1.0, end: 0.0).animate(_fadeAnimation),
      child: Scaffold(
        backgroundColor: AppColors.paperWhite,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Top Status Ticker
                  Positioned(
                    top: 24,
                    left: 24,
                    right: 24,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SYSTEM BOOT // V2.0',
                          style: GoogleFonts.spaceMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: AppColors.inkBlack,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.inkBlack,
                            border: Border.all(color: AppColors.inkBlack, width: 1.0),
                          ),
                          child: Text(
                            'STANDALONE SOVEREIGN',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: AppColors.paperWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center Typographic Marquee Tape Canvas with Official Brand Logo
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Official Brand Logo
                        const DoomsBrandLogo(
                          size: 92.0,
                          hasBorder: true,
                          hasShadow: true,
                        ),
                        const SizedBox(height: 24),

                        // Marquee Tape Row 1 (Left to Right / Continuous)
                        _buildMarqueeTape(
                          controller: _marqueeController,
                          text: 'dooms.  dooms.  dooms.  dooms.  dooms.  ',
                          textStyle: GoogleFonts.spaceGrotesk(
                            fontSize: 54,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -2.5,
                            height: 1.0,
                            color: AppColors.inkBlack,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Subtitle Ribbon
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.neonLime,
                            border: Border.all(color: AppColors.inkBlack, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.inkBlack,
                                offset: Offset(4, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            'BEHAVIORAL FINANCE INTERCEPTOR',
                            style: GoogleFonts.spaceMono(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: AppColors.inkBlack,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Marquee Tape Row 2 (Reverse Outlined)
                        _buildMarqueeTape(
                          controller: _marqueeController,
                          reverse: true,
                          text: 'autonomy.  sovereignty.  freedom.  runway.  ',
                          textStyle: GoogleFonts.spaceGrotesk(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.0,
                            height: 1.0,
                            color: AppColors.charcoalInk.withOpacity(0.55),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Technical Telemetry Ticker
                  Positioned(
                    bottom: 24,
                    left: 24,
                    right: 24,
                    child: Column(
                      children: [
                        // Progress Bar Barcode
                        LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: AppColors.paperBorder.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.inkBlack),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ENCRYPTED ZERO-KNOWLEDGE LEDGER',
                              style: GoogleFonts.spaceMono(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: AppColors.slateSubtle,
                              ),
                            ),
                            Text(
                              'INITIALIZING...',
                              style: GoogleFonts.spaceMono(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMarqueeTape({
    required AnimationController controller,
    required String text,
    required TextStyle textStyle,
    bool reverse = false,
  }) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final double progress = reverse ? (1.0 - controller.value) : controller.value;
        return ClipRect(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Transform.translate(
              offset: Offset(-progress * 400, 0),
              child: Row(
                children: [
                  Text(text, style: textStyle),
                  Text(text, style: textStyle),
                  Text(text, style: textStyle),
                  Text(text, style: textStyle),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
