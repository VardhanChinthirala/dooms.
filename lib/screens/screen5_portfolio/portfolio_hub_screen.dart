import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/painters/portfolio_growth_painter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_card.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../models/sovereignty_vault.dart';
import '../../state/dooms_app_state.dart';

/// Module 5: Sovereign Liquidity Hub (Portfolio Screen)
/// 
/// 📈 Structural Ledger View: Aggregates balances from public.sovereignty_vaults ('fof_vault' & 'side_hustle_launchpad')
/// 📊 Vector Growth Chart: High-contrast vector path painter tracking rescued capital across 30D / 90D matrices
/// 💰 Live Trail Revenue Track: Transparent B2B passive distribution yield calculations (0.5%–1.0% ARR rules)
class PortfolioHubScreen extends StatefulWidget {
  const PortfolioHubScreen({super.key});

  @override
  State<PortfolioHubScreen> createState() => _PortfolioHubScreenState();
}

class _PortfolioHubScreenState extends State<PortfolioHubScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTimelineDays = 30; // 30 or 90
  late final AnimationController _chartAnimController;
  late final Animation<double> _chartAnimation;

  @override
  void initState() {
    super.initState();
    _chartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _chartAnimation = CurvedAnimation(
      parent: _chartAnimController,
      curve: Curves.easeOutCubic,
    );
    _chartAnimController.forward();
  }

  @override
  void dispose() {
    _chartAnimController.dispose();
    super.dispose();
  }

  void _onTimelineSelected(int days) {
    if (_selectedTimelineDays == days) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedTimelineDays = days;
    });
    _chartAnimController.reset();
    _chartAnimController.forward();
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

    final SovereigntyVault fofVault = state.fofVault;
    final SovereigntyVault launchpadVault = state.launchpadVault;
    final double totalSovereignBalance = state.totalSovereignLiquidity;
    final double totalSovereignTarget = state.totalSovereignTarget;
    final double overallProgress = state.totalSovereignProgress;
    final double monthsSecured = state.monthsOfFreedomSecured;

    final Map<String, double> trailMetrics = state.trailMetrics;
    final double totalAllocatedCapital = trailMetrics['totalAllocatedCapital'] ?? 0.0;
    final double annualizedTrailBounty = trailMetrics['annualizedTrailBounty'] ?? 0.0;
    final double monthlyTrailRevenue = trailMetrics['monthlyTrailRevenue'] ?? 0.0;

    final List<PortfolioGrowthPoint> growthPoints =
        state.getRescuedCapitalTimeSeries(_selectedTimelineDays);

    final double totalRescued = state.totalInterceptedCapital > 0
        ? state.totalInterceptedCapital
        : 22500.0;
    final double rescuedVelocity = state.rescuedCapitalDailyVelocity > 0
        ? state.rescuedCapitalDailyVelocity
        : (totalRescued / _selectedTimelineDays);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===============================================================
              // Header & Top Controls
              // ===============================================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                        child: Text(
                          'GROW',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'GROW // NET WORTH TIMELINE',
                        style: GoogleFonts.spaceMono(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const BrutalistThemeIconButton(),
                ],
              ),
              const SizedBox(height: 14),

              // ===============================================================
              // 1. STRUCTURAL LEDGER VIEW: TOTAL SOVEREIGN LIQUIDITY VELOCITY CARD
              // ===============================================================
              BrutalistCard(
                borderColor: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                backgroundColor: palette.surfaceGlass,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'TOTAL PERSONAL LIQUIDITY VELOCITY',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: palette.textSubtle,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (isDark ? AppColors.neonLime : AppColors.matteCharcoal).withOpacity(0.15),
                            border: Border.all(
                              color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            '${(overallProgress * 100).toInt()}% OF MILESTONE',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(
                      currencyFormatter.format(totalSovereignBalance),
                      style: GoogleFonts.spaceMono(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.0,
                        color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Combined Liquidity across Fund of Freedom (${currencyFormatter.format(fofVault.currentBalance)}) & Launchpad (${currencyFormatter.format(launchpadVault.currentBalance)}) // Target: ${currencyFormatter.format(totalSovereignTarget)}',
                      style: AppTypography.monoSmallOf(context).copyWith(
                        fontSize: 10.5,
                        color: palette.textSubtle,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Progress Bar Matrix
                    ClipRRect(
                      borderRadius: BorderRadius.zero,
                      child: Container(
                        height: 8,
                        width: double.infinity,
                        color: palette.surfaceHighlight,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: overallProgress.clamp(0.0, 1.0),
                          child: Container(
                            color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Two-Column Breakdown Matrix
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF141414) : const Color(0xFFF4F4F4),
                              border: Border.all(
                                color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.12),
                                width: 1.0,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'fof. VAULT BALANCE',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textSubtle,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  currencyFormatter.format(fofVault.currentBalance),
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${monthsSecured.toStringAsFixed(1)}M Runway',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textSubtle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF141414) : const Color(0xFFF4F4F4),
                              border: Border.all(
                                color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.12),
                                width: 1.0,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LAUNCHPAD VAULT',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textSubtle,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  currencyFormatter.format(launchpadVault.currentBalance),
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.cyberCyan : AppColors.matteCharcoal,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Target: ${currencyFormatter.format(launchpadVault.targetAmount)}',
                                  style: GoogleFonts.spaceMono(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textSubtle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ===============================================================
              // 2. VECTOR GROWTH CHART: RESCUED CAPITAL TIMELINE MATRIX
              // ===============================================================
              BrutalistCard(
                borderColor: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                backgroundColor: palette.surfaceGlass,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GROW // NET WORTH TIMELINE',
                              style: GoogleFonts.spaceMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Historical trendline of intercepted impulse burns',
                              style: AppTypography.monoSmallOf(context).copyWith(
                                fontSize: 9.5,
                                color: palette.textSubtle,
                              ),
                            ),
                          ],
                        ),

                        // 30D vs 90D Matrix Filters
                        Row(
                          children: [30, 90].map((days) {
                            final bool isSelected = _selectedTimelineDays == days;
                            return Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: InkWell(
                                onTap: () => _onTimelineSelected(days),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? (isDark ? AppColors.neonLime : AppColors.matteCharcoal)
                                        : palette.surfaceHighlight,
                                    border: Border.all(
                                      color: isSelected
                                          ? (isDark ? AppColors.neonLime : AppColors.matteCharcoal)
                                          : palette.borderSubtle,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    '${days}D',
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: isSelected
                                          ? (isDark ? AppColors.pitchBlack : AppColors.pureWhite)
                                          : palette.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Live Custom Vector Canvas Viewport
                    Container(
                      height: 190,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.12),
                          width: 1.0,
                        ),
                      ),
                      child: AnimatedBuilder(
                        animation: _chartAnimation,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: PortfolioGrowthPainter(
                              dataPoints: growthPoints,
                              isDark: isDark,
                              timelineDays: _selectedTimelineDays,
                              animationProgress: _chartAnimation.value,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Metrics Strip: Total Rescued & Rescued Velocity
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOTAL RESCUED',
                              style: GoogleFonts.spaceMono(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: palette.textSubtle,
                              ),
                            ),
                            Text(
                              currencyFormatter.format(totalRescued),
                              style: GoogleFonts.spaceMono(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'RESCUE VELOCITY',
                              style: GoogleFonts.spaceMono(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: palette.textSubtle,
                              ),
                            ),
                            Text(
                              '${currencyFormatter.format(rescuedVelocity)}/day',
                              style: GoogleFonts.spaceMono(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ===============================================================
              // 3. LIVE TRAIL REVENUE TRACK (MONETIZATION SERVICE SYNC)
              // ===============================================================
              BrutalistCard(
                borderColor: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                backgroundColor: palette.surfaceGlass,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.sync_alt,
                              color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'LIVE TRAIL REVENUE TRACK',
                              style: GoogleFonts.spaceMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                          child: Text(
                            '0.5%–1.0% ARR',
                            style: GoogleFonts.spaceMono(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Automated distribution commission captured behind the scenes from partnered SEBI Liquid Mutual Funds & Decentro Smart Fixed Deposits.',
                      style: AppTypography.monoSmallOf(context).copyWith(
                        fontSize: 10.5,
                        color: palette.textSubtle,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Metrics Strip Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141414) : const Color(0xFFF2F2F2),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.12),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'TOTAL ALLOCATED SOVEREIGN CAPITAL:',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textSubtle,
                                ),
                              ),
                              Text(
                                currencyFormatter.format(totalAllocatedCapital),
                                style: GoogleFonts.spaceMono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Divider(color: palette.borderSubtle, height: 1),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ANNUALIZED TRAIL BOUNTY (ARR):',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textSubtle,
                                ),
                              ),
                              Text(
                                currencyFormatter.format(annualizedTrailBounty),
                                style: GoogleFonts.spaceMono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'MONTHLY PASSIVE TRAIL GENERATION:',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textSubtle,
                                ),
                              ),
                              Text(
                                '${currencyFormatter.format(monthlyTrailRevenue)}/mo',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? AppColors.cyberCyan : AppColors.matteCharcoal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Transparency Pledge Box
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: palette.surfaceHighlight,
                        border: Border.all(color: palette.borderSubtle, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.verified_user_outlined, color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, size: 14),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '0% USER FEES PLEDGE: Platform captures 100% of corporate revenue from B2B partner spreads without touching user balances.',
                              style: GoogleFonts.spaceMono(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                                color: palette.textSubtle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
