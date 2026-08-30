import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/painters/dashed_border_painter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../state/dooms_app_state.dart';

/// Screen 2 Dynamic Setup: Daily Spending Envelope Calibration Card
/// Glassy Brutalist interactive calibration card with continuous fluid drag slider (₹200 to ₹10,000),
/// massive bold monospace typography, and an 80ms mechanical 3D lock action syncing directly to Supabase.
/// Integrates Active Mutation State: Dynamically shifts borders to an alternating dashed line pattern
/// when sliding or calibrating parameters.
class DailyEnvelopeCalibrationCard extends StatefulWidget {
  final VoidCallback? onLocked;

  const DailyEnvelopeCalibrationCard({
    super.key,
    this.onLocked,
  });

  @override
  State<DailyEnvelopeCalibrationCard> createState() => _DailyEnvelopeCalibrationCardState();
}

class _DailyEnvelopeCalibrationCardState extends State<DailyEnvelopeCalibrationCard>
    with SingleTickerProviderStateMixin {
  double _currentEnvelope = 1200.0;
  bool _isSliding = false;
  late final AnimationController _pressController;
  late final Animation<double> _pressAnimation;

  final List<double> _quickPresets = [500.0, 1000.0, 2000.0, 3500.0, 5000.0];

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _pressAnimation = CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Future<void> _handleLockEnvelope(DoomsAppState state) async {
    HapticFeedback.heavyImpact();
    await _pressController.forward();
    await _pressController.reverse();

    try {
      await state.updateDailySpendingEnvelope(_currentEnvelope);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.pitchBlack,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: AppColors.neonLime, width: 1.5),
            ),
            content: Row(
              children: [
                const Icon(Icons.lock_outline, color: AppColors.neonLime, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Daily Envelope Locked at ₹${_currentEnvelope.toInt()}/day! Safe Dial updated.',
                    style: AppTypography.monoSmall.copyWith(color: AppColors.pureWhite),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        widget.onLocked?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.doomRed,
            content: Text('Failed to lock envelope: $e', style: AppTypography.monoSmall),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    final currencyFormatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    final borderColor = isDark ? AppColors.neonLime : AppColors.matteCharcoal;

    Widget cardBody = Container(
      decoration: BoxDecoration(
        color: palette.surfaceGlass,
        border: _isSliding
            ? null
            : Border.all(
                color: borderColor,
                width: 1.5,
              ),
        boxShadow: AppColors.brutalistShadow(
          color: isDark ? AppColors.neonLime.withOpacity(0.35) : palette.shadowColor,
          offset: 4.0,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Badge & Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                    child: Text(
                      'SAFE-TO-SPEND ENVELOPE',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isSliding ? 'MUTATING...' : 'CALIBRATION',
                    style: AppTypography.monoSmallOf(context).copyWith(
                      fontSize: 10,
                      letterSpacing: 1.0,
                      fontWeight: _isSliding ? FontWeight.w800 : FontWeight.w600,
                      color: _isSliding ? (isDark ? AppColors.neonLime : AppColors.electricViolet) : palette.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.surfaceHighlight,
                  border: Border.all(color: palette.borderSubtle, width: 1.0),
                ),
                child: Text(
                  _isSliding ? 'ACTIVE MUTATION' : 'UNCONFIGURED',
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: _isSliding ? AppColors.neonLime : AppColors.electricAmber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            'SET YOUR DAILY SPENDING ENVELOPE',
            style: AppTypography.titleMediumOf(context).copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Define your strict daily ceiling. The Safe-to-Spend Dial will calculate burn and trigger behavioral roasts against this exact limit.',
            style: AppTypography.monoSmallOf(context).copyWith(
              fontSize: 11,
              color: palette.textSubtle,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),

          // Massive Monospace Value Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.pitchBlack : const Color(0xFFEAEAEA),
              border: Border.all(
                color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT ENVELOPE TARGET',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: palette.textSubtle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${currencyFormatter.format(_currentEnvelope)} / DAY',
                      style: GoogleFonts.spaceMono(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.neonLime : AppColors.matteCharcoal).withOpacity(0.15),
                    border: Border.all(color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, width: 1.0),
                  ),
                  child: Icon(
                    Icons.speed,
                    color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Fluid Interactive Slider (₹200 to ₹10,000)
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 6,
              activeTrackColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
              inactiveTrackColor: isDark ? const Color(0xFF222222) : const Color(0xFFCCCCCC),
              thumbColor: isDark ? AppColors.pureWhite : AppColors.inkBlack,
              overlayColor: (isDark ? AppColors.neonLime : AppColors.electricViolet).withOpacity(0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 3),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            ),
            child: Slider(
              value: _currentEnvelope,
              min: 200.0,
              max: 10000.0,
              divisions: 98, // In increments of approx ₹100
              onChanged: (val) {
                setState(() {
                  _isSliding = true;
                  _currentEnvelope = (val / 50).round() * 50.0;
                });
              },
              onChangeStart: (_) {
                HapticFeedback.selectionClick();
                setState(() => _isSliding = true);
              },
              onChangeEnd: (_) {
                HapticFeedback.mediumImpact();
                setState(() => _isSliding = false);
              },
            ),
          ),

          // Range Bounds Indicators
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'MIN: ₹200/DAY',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: palette.textSubtle,
                  ),
                ),
                Text(
                  'MAX: ₹10,000/DAY',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: palette.textSubtle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick-Tap Preset Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickPresets.map((preset) {
                final bool isSelected = _currentEnvelope == preset;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _currentEnvelope = preset);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSelected ? (isDark ? AppColors.neonLime : AppColors.matteCharcoal) : palette.surfaceHighlight,
                        border: Border.all(
                          color: isSelected
                              ? (isDark ? AppColors.neonLime : AppColors.matteCharcoal)
                              : (isDark ? AppColors.pureWhite.withOpacity(0.2) : AppColors.inkBlack.withOpacity(0.3)),
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        '₹${preset.toInt()}',
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? (isDark ? AppColors.pitchBlack : AppColors.pureWhite) : palette.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          // =============================================================
          // 3D MECHANICAL LOCK ACTION BUTTON
          // Solid Screaming Neon Lime (#C6FF33), 80ms mechanical compression
          // =============================================================
          GestureDetector(
            onTap: () => _handleLockEnvelope(state),
            child: AnimatedBuilder(
              animation: _pressAnimation,
              builder: (context, child) {
                final double pressProgress = _pressAnimation.value;
                final double offsetVal = 4.0 * (1.0 - pressProgress);

                return Container(
                  height: 52,
                  width: double.infinity,
                  transform: Matrix4.translationValues(
                    pressProgress * 4.0,
                    pressProgress * 4.0,
                    0.0,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                    border: Border.all(
                      color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                      width: 1.5,
                    ),
                    boxShadow: offsetVal > 0.5
                        ? [
                            BoxShadow(
                              color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                              offset: Offset(offsetVal, offsetVal),
                              blurRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, color: isDark ? AppColors.pitchBlack : AppColors.pureWhite, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'LOCK MY DAILY ENVELOPE',
                          style: GoogleFonts.spaceMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (_isSliding) {
      cardBody = CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: borderColor,
          strokeWidth: 1.5,
          dashPattern: const [6.0, 4.0],
        ),
        child: cardBody,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppColors.glassBlurSigma,
            sigmaY: AppColors.glassBlurSigma,
          ),
          child: cardBody,
        ),
      ),
    );
  }
}
