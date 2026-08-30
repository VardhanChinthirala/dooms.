import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/painters/safe_dial_painter.dart';
import '../../core/widgets/brutalist_button.dart';
import '../../core/widgets/brutalist_card.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../core/widgets/doom_intercept_modal.dart';
import '../../core/widgets/dooms_brand_logo.dart';
import '../../models/ledger_transaction.dart';
import '../../state/dooms_app_state.dart';
import '../profile/profile_overlay_sheet.dart';
import 'widgets/brutalist_native_ad_card.dart';
import 'widgets/daily_envelope_calibration_card.dart';

/// Screen 2: The dooms. Central Control Hub
/// Ultra-Clean Minimalist Presentation Layer:
/// Glassy Brutalist Safe-to-Spend Daily Dial (with ambient linear soft pulse on breach) +
/// Dynamic Envelope Card + 3D Mechanical Doom Intercept CTA + Expanded Live Ledger + Theme Switcher.
class CentralControlHubScreen extends StatefulWidget {
  const CentralControlHubScreen({super.key});

  @override
  State<CentralControlHubScreen> createState() => _CentralControlHubScreenState();
}

class _CentralControlHubScreenState extends State<CentralControlHubScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dialAnimationController;

  @override
  void initState() {
    super.initState();
    _dialAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _dialAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final double dailyBudget = state.dailySpendBudget;
    final double todaySpent = state.todaySpent;
    final double safeRemaining = state.safeToSpendDailyRemaining;
    final double totalIntercepted = state.totalInterceptedCapital;
    final bool isEnvelopeConfigured = state.isEnvelopeConfigured;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.accentLime,
          backgroundColor: palette.background,
          onRefresh: () async => await state.loadInitialData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User Status Tag & Persona with Quick Theme Toggle & Profile Avatar
                _buildHeaderStatusRow(context, state),
                const SizedBox(height: 16),

                // DYNAMIC DAILY SPENDING ENVELOPE CALIBRATION CARD (SHOWN ONLY WHEN UNCONFIGURED)
                // UI Layer Conditional Guard: If is_envelope_configured is true, detach completely forever.
                if (!isEnvelopeConfigured) ...[
                  const DailyEnvelopeCalibrationCard(key: ValueKey('envelope_calibration_card')),
                  const SizedBox(height: 16),
                ],

                // SAFE-TO-SPEND DAILY DIAL MODULE (60-SEGMENT MATRIX GAUGE WITH AMBIENT BREACH PULSE)
                _buildSafeToSpendDialCard(
                  context: context,
                  safeRemaining: safeRemaining,
                  dailyBudget: dailyBudget,
                  todaySpent: todaySpent,
                  currencyFormatter: currencyFormatter,
                ),
                const SizedBox(height: 16),

                // TIER 3: SELF-AWARE BRUTALIST NATIVE AD FEED PLACEMENT
                BrutalistNativeAdCard(safeRemaining: safeRemaining),
                const SizedBox(height: 16),

                // MASSIVE HIGH-PRIORITY ACTION BUTTON: "I ALMOST DOOM-SPENT" (3D MECHANICAL PRESS)
                _buildMassiveDoomInterceptButton(context),
                const SizedBox(height: 20),

                // QUICK AGGREGATE SUMMARY TILES (GLASS REFRACTION TILES)
                _buildSummaryStatsRow(
                  context: context,
                  totalIntercepted: totalIntercepted,
                  freedomMonths: state.monthsOfFreedomSecured,
                  currencyFormatter: currencyFormatter,
                ),
                const SizedBox(height: 24),

                // EXPANDED REAL-TIME TRANSACTION LEDGER FEED
                _buildLedgerFeedHeader(context),
                const SizedBox(height: 10),
                _buildLedgerTransactionList(context, state.transactions, currencyFormatter),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStatusRow(BuildContext context, DoomsAppState state) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;
    final String greeting = (state.isLoading || state.profile.fullName.trim().isEmpty)
        ? 'hi, OPERATOR.'
        : 'hi, ${state.profile.fullName.toUpperCase()}.';
    final String initial = state.profile.fullName.trim().isNotEmpty
        ? state.profile.fullName.trim()[0].toUpperCase()
        : 'O';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Brand Logo & Identity Greeting
        Expanded(
          child: Row(
            children: [
              const DoomsBrandLogo(
                size: 26,
                hasBorder: false,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'dooms.',
                      style: GoogleFonts.spaceMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                      ),
                    ),
                    Text(
                      greeting,
                      style: GoogleFonts.spaceMono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                        color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Right: Theme Toggle & Profile Avatar Button
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrutalistThemeIconButton(),
            const SizedBox(width: 8),
            InkWell(
              key: const ValueKey('global_profile_avatar_button'),
              onTap: () {
                HapticFeedback.mediumImpact();
                ProfileOverlaySheet.show(context);
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  border: Border.all(
                    color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                    width: 1.5,
                  ),
                  boxShadow: isDark
                      ? AppColors.neonGlow(spread: 0.2, blurRadius: 4.0)
                      : [
                          const BoxShadow(
                            color: Colors.black12,
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          )
                        ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: GoogleFonts.spaceMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSafeToSpendDialCard({
    required BuildContext context,
    required double safeRemaining,
    required double dailyBudget,
    required double todaySpent,
    required NumberFormat currencyFormatter,
  }) {
    final palette = AppColors.of(context);
    final bool isBreached = dailyBudget > 0 && todaySpent >= dailyBudget;
    final double safeRatio = dailyBudget > 0 ? ((dailyBudget - todaySpent) / dailyBudget).clamp(0.0, 1.0) : 0.0;
    final int bufferPercent = (safeRatio * 100).round();

    final Color statusColor;
    final String statusLabel;
    if (isBreached) {
      statusColor = AppColors.doomRed;
      statusLabel = '🚨 TACTICAL BREACH';
    } else if (safeRatio <= 0.35) {
      statusColor = AppColors.electricAmber;
      statusLabel = '⚠️ RUNWAY TIGHT';
    } else {
      statusColor = palette.accentLime;
      statusLabel = '● BUFFER NOMINAL';
    }

    return BrutalistCard(
      borderColor: isBreached ? AppColors.doomRed : palette.border,
      backgroundColor: palette.surfaceGlass,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        children: [
          // Top Aerospace / HUD Precision Telemetry Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: statusColor,
                    child: Text(
                      'DIAL',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: palette.isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'DIAL // OVERVIEW',
                    style: AppTypography.monoSmall.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  border: Border.all(color: statusColor, width: 1.0),
                ),
                child: Text(
                  isBreached ? 'OVERDRIVE' : '$bufferPercent% BUFFER',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Glassmorphic Spatial Gauge Matrix Canvas (Automotive / Hardware Precision Instrument)
          SizedBox(
            height: 236,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _dialAnimationController,
              builder: (context, _) {
                return CustomPaint(
                  painter: SafeDialPainter(
                    currentSpend: todaySpent,
                    dailyLimit: dailyBudget,
                    animationProgress: _dialAnimationController.value,
                    pulseProgress: _dialAnimationController.value,
                    isDark: palette.isDark,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),

                        // Micro-Telemetry Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: palette.isDark ? const Color(0xFF141414) : const Color(0xFFEEEEEE),
                            border: Border.all(
                              color: statusColor.withOpacity(0.6),
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            statusLabel,
                            style: GoogleFonts.spaceMono(
                              fontSize: 9,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Hero Remaining Currency Metric
                        Text(
                          currencyFormatter.format(safeRemaining),
                          style: AppTypography.heroMetricOf(context).copyWith(
                            color: safeRemaining > 0 ? palette.textPrimary : AppColors.doomRed,
                            fontSize: 36,
                            letterSpacing: -1.0,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 2),

                        Text(
                          'SAFE REMAINING TODAY',
                          style: GoogleFonts.spaceMono(
                            fontSize: 9,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w700,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Dual Telemetry Chips: Spent vs Limit
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: palette.surfaceCard,
                                border: Border.all(color: palette.borderColor, width: 1.0),
                              ),
                              child: Text(
                                'SPENT: ${currencyFormatter.format(todaySpent)}',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: isBreached ? AppColors.doomRed : palette.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: palette.surfaceCard,
                                border: Border.all(color: palette.borderColor, width: 1.0),
                              ),
                              child: Text(
                                'CAP: ${currencyFormatter.format(dailyBudget)}',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                          ],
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
  }

  Widget _buildMassiveDoomInterceptButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: AppColors.isDark(context)
            ? AppColors.neonGlow(color: AppColors.neonLime, spread: 2.0, blurRadius: 16.0)
            : null,
      ),
      child: BrutalistButton(
        label: '⚡ I ALMOST DOOM-SPENT ⚡',
        variant: BrutalistButtonVariant.neonPrimary,
        height: 64,
        shadowOffset: 5.0,
        onPressed: () {
          HapticFeedback.heavyImpact();
          DoomInterceptModal.show(context);
        },
      ),
    );
  }

  Widget _buildSummaryStatsRow({
    required BuildContext context,
    required double totalIntercepted,
    required double freedomMonths,
    required NumberFormat currencyFormatter,
  }) {
    final palette = AppColors.of(context);

    return Row(
      children: [
        // Total Intercepted Capital Box
        Expanded(
          child: BrutalistCard(
            borderColor: palette.accentLime,
            backgroundColor: palette.surfaceGlass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'INTERCEPTED',
                      style: AppTypography.monoSmall.copyWith(
                        color: palette.accentLime,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(Icons.security, color: palette.accentLime, size: 14),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  currencyFormatter.format(totalIntercepted),
                  style: AppTypography.monoHeadlineOf(context).copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(
                  'Redirected to Freedom Fund',
                  style: AppTypography.captionOf(context).copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Freedom Secured Runway Box
        Expanded(
          child: BrutalistCard(
            borderColor: AppColors.electricViolet,
            backgroundColor: palette.surfaceGlass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'FREEDOM POOL',
                      style: AppTypography.monoSmall.copyWith(
                        color: AppColors.electricViolet,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Icon(Icons.timer_outlined, color: AppColors.electricViolet, size: 14),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${freedomMonths.toStringAsFixed(1)} Mo.',
                  style: AppTypography.monoHeadline.copyWith(
                    fontSize: 18,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Autonomous Runway',
                  style: AppTypography.captionOf(context).copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLedgerFeedHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'LIVE LEDGER TRACKER',
          style: AppTypography.titleSmallOf(context).copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          'AUTOMATED UPI INGESTION',
          style: AppTypography.monoSmallOf(context).copyWith(fontSize: 9),
        ),
      ],
    );
  }

  Widget _buildLedgerTransactionList(
    BuildContext context,
    List<LedgerTransaction> transactions,
    NumberFormat currencyFormatter,
  ) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    if (transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        decoration: BoxDecoration(
          color: palette.surfaceGlass,
          border: Border.all(
            color: palette.border,
            width: 1.5,
          ),
          boxShadow: AppColors.brutalistShadow(
            color: palette.shadowColor,
            offset: 3.0,
          ),
        ),
        child: Center(
          child: Text(
            '▲ LEDGER ENGINE IS ACTIVE // ZERO TRANSACTION METRICS RECORDED. LOG A VALUE VIA THE INTELLIGENCE TRACK OR PRESS THE INTERCEPT TARGET BUTTON.',
            style: AppTypography.monoSmallOf(context).copyWith(
              fontSize: 11,
              color: palette.textPrimary,
              letterSpacing: 0.8,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length, // Expanded vertically to show full recent ledger feed
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final tx = transactions[idx];
        final bool isIntercepted = tx.wasDoomSpendIntercepted;
        final bool isInflow = tx.isInflow;

        final Color tagColor = isIntercepted
            ? palette.accentLime
            : (isInflow ? (isDark ? AppColors.cyberCyan : const Color(0xFF0284C7)) : palette.textPrimary);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: palette.surfaceGlass,
            border: Border.all(
              color: isIntercepted ? palette.accentLime : palette.border,
              width: isIntercepted ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              // Icon Badge
              Container(
                padding: const EdgeInsets.all(8),
                color: isIntercepted
                    ? palette.accentLime
                    : (isInflow ? AppColors.cyberCyan.withOpacity(0.2) : palette.surfaceGlass),
                child: Icon(
                  isIntercepted
                      ? Icons.shield
                      : (isInflow ? Icons.arrow_downward : Icons.shopping_bag_outlined),
                  color: isIntercepted ? (isDark ? AppColors.pitchBlack : AppColors.pureWhite) : tagColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),

              // Description & Category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.label ?? tx.category.replaceAll('_', ' ').toUpperCase(),
                      style: AppTypography.titleSmallOf(context).copyWith(
                        fontSize: 13,
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          tx.category.replaceAll('_', ' ').toUpperCase(),
                          style: AppTypography.monoSmall.copyWith(
                            fontSize: 10,
                            color: tagColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isIntercepted) ...[
                          const SizedBox(width: 6),
                          Text(
                            '• INTERCEPTED',
                            style: AppTypography.monoSmall.copyWith(
                              fontSize: 10,
                              color: palette.accentLime,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Amount
              Text(
                '${isInflow ? "+" : (isIntercepted ? "⚡ " : "-")}${currencyFormatter.format(tx.amount)}',
                style: AppTypography.monoHeadline.copyWith(
                  fontSize: 15,
                  color: isIntercepted
                      ? palette.accentLime
                      : (isInflow ? (isDark ? AppColors.cyberCyan : const Color(0xFF0284C7)) : palette.textPrimary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
