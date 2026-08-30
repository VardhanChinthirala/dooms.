import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/painters/fluid_capsule_painter.dart';
import '../../core/painters/technical_grid_painter.dart';
import '../../core/widgets/brutalist_button.dart';
import '../../core/widgets/brutalist_card.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../core/widgets/freedom_slider_sheet.dart';
import '../../models/financial_target.dart';
import '../../models/sovereignty_vault.dart';
import '../../state/dooms_app_state.dart';
import 'widgets/bom_checklist_item_card.dart';

/// Screen 4: The 'LOCK' Strategic Milestone Dashboard & Fund of Freedom (FOF) Hub
/// 
/// Re-architected into a pure strategic milestone dashboard:
/// 🎯 Section A (Top): Active "TARGETS & ROADMAPS" carousel shelf displaying AI-generated roadmaps & milestone cards.
/// 🌊 Section B (Below): 120Hz Fund of Freedom (FOF) dual-sine wave liquid fluid painter capsule.
/// All raw profile data fields migrated cleanly to top header profile overlay drawer.
class IdentityPrivacyVaultScreen extends StatefulWidget {
  const IdentityPrivacyVaultScreen({super.key});

  @override
  State<IdentityPrivacyVaultScreen> createState() => _IdentityPrivacyVaultScreenState();
}

class _IdentityPrivacyVaultScreenState extends State<IdentityPrivacyVaultScreen>
  with SingleTickerProviderStateMixin {
  late final AnimationController _fluidController;
  int _selectedTargetIndex = 0;

  @override
  void initState() {
    super.initState();
    _fluidController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _fluidController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    DoomsAppState state,
    FinancialTarget target,
  ) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.85),
      isScrollControlled: true,
      builder: (sheetContext) {
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              decoration: BoxDecoration(
                color: isDark ? AppColors.pitchBlack.withOpacity(0.96) : AppColors.pureWhite,
                border: Border(
                  top: const BorderSide(color: AppColors.doomRed, width: 2.5),
                  left: BorderSide(color: palette.borderColor, width: 1.5),
                  right: BorderSide(color: palette.borderColor, width: 1.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.doomRed.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.doomRed,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          color: AppColors.doomRed,
                          child: Text(
                            'DANGER // PURGE',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: AppColors.pureWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'TERMINATE TARGET SLATE',
                          style: GoogleFonts.spaceMono(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '▲ ARE YOU ABSOLUTELY SURE YOU WANT TO TERMINATE THIS TARGET AND PURGE ITS ROADMAP SLATE?',
                      style: GoogleFonts.spaceMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.doomRed,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.surfaceHighlight,
                        border: Border.all(color: palette.borderSubtle, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            target.title,
                            style: GoogleFonts.spaceMono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${target.items.length} items • Roadmap: ${target.timelineRoadmap}',
                            style: GoogleFonts.spaceMono(
                              fontSize: 9.5,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    BrutalistButton(
                      key: const ValueKey('confirm_purge_target_button'),
                      label: 'YES, PURGE IT',
                      variant: BrutalistButtonVariant.doomRed,
                      height: 48,
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        Navigator.of(sheetContext).pop();
                        await state.deleteFinancialTarget(target.id);
                      },
                    ),
                    const SizedBox(height: 10),
                    BrutalistButton(
                      label: 'CANCEL // KEEP TARGET',
                      variant: BrutalistButtonVariant.charcoalDark,
                      height: 44,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    final double safeRemaining = state.safeToSpendDailyRemaining;
    final double monthsSecured = state.monthsOfFreedomSecured;
    final bool isOverBudget = safeRemaining <= 0.0;

    // FOF Vault Metrics
    final SovereigntyVault fofVault = state.fofVault;
    final double fofCurrent = fofVault.currentBalance;
    final double fofTarget = fofVault.targetAmount;
    final double fofProgress = fofTarget > 0 ? (fofCurrent / fofTarget).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===============================================================
              // Minimalist Top Bar: Clean Theme Switcher
              // ===============================================================
              const Align(
                alignment: Alignment.centerRight,
                child: BrutalistThemeIconButton(),
              ),
              const SizedBox(height: 8),

              // ===============================================================
              // 🏷️ RUNWAY STATUS BADGE
              // ===============================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  border: Border.all(
                    color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isOverBudget ? AppColors.electricViolet : palette.accentLime,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'RUNWAY: ${monthsSecured.toStringAsFixed(1)}M SECURED',
                              style: GoogleFonts.spaceMono(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: palette.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOverBudget ? 'STATUS // CRITICAL' : 'STATUS // OPTIMAL',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: isOverBudget ? AppColors.electricViolet : palette.accentLime,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ===============================================================
              // 🎯 SECTION A (TOP): TARGETS & ROADMAPS CAROUSEL SHELF
              // ===============================================================
              _buildTargetsAndRoadmapsSection(
                context: context,
                state: state,
                currencyFormatter: currencyFormatter,
                palette: palette,
                isDark: isDark,
              ),
              const SizedBox(height: 20),

              // ===============================================================
              // 🌊 SECTION B (BELOW): FUND OF FREEDOM (FOF) FLUID CAPSULE MODULE
              // ===============================================================
              _buildFundOfFreedomModule(
                context: context,
                state: state,
                fofVault: fofVault,
                fofCurrent: fofCurrent,
                fofTarget: fofTarget,
                fofProgress: fofProgress,
                monthsSecured: monthsSecured,
                currencyFormatter: currencyFormatter,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Section A: TARGETS & ROADMAPS Shelf
  Widget _buildTargetsAndRoadmapsSection({
    required BuildContext context,
    required DoomsAppState state,
    required NumberFormat currencyFormatter,
    required AppPalette palette,
    required bool isDark,
  }) {
    final targets = state.targets;
    final bool hasTargets = targets.isNotEmpty;
    final safeIndex = (hasTargets && _selectedTargetIndex < targets.length)
        ? _selectedTargetIndex
        : 0;
    final currentTarget = hasTargets ? targets[safeIndex] : null;

    return BrutalistCard(
      borderColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
      backgroundColor: palette.surfaceGlass,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section A Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                    child: Text(
                      'TARGETS',
                      style: AppTypography.brutalistAction.copyWith(
                        fontSize: 12,
                        color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'TARGETS & ROADMAPS',
                    style: AppTypography.titleMediumOf(context).copyWith(fontSize: 13),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.surfaceHighlight,
                  border: Border.all(color: palette.borderSubtle, width: 1.0),
                ),
                child: Text(
                  hasTargets ? '${targets.length} ACTIVE' : '0 CONFIGURED',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: palette.accentLime,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Multi-target selector tabs
          if (hasTargets && targets.length > 1) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < targets.length; i++) ...[
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        state.switchTarget(i);
                        setState(() => _selectedTargetIndex = i);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: _selectedTargetIndex == i
                              ? (isDark ? AppColors.neonLime : AppColors.inkBlack)
                              : palette.surfaceHighlight,
                          border: Border.all(
                            color: _selectedTargetIndex == i
                                ? AppColors.neonLime
                                : palette.border,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          'TARGET ${i + 1}: ${targets[i].targetType == FinancialTargetType.futureWealth ? "WEALTH" : "BUSINESS"}',
                          style: GoogleFonts.spaceMono(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: _selectedTargetIndex == i
                                ? (isDark ? AppColors.pitchBlack : AppColors.pureWhite)
                                : palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Target Content or Empty State
          if (!hasTargets) ...[
            _buildEmptyRoadmapShelf(context, palette, isDark),
          ] else if (currentTarget != null) ...[
            _buildTargetMilestoneCard(context, state, currentTarget, currencyFormatter, palette, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyRoadmapShelf(BuildContext context, AppPalette palette, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceHighlight,
        border: Border.all(color: palette.borderSubtle, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.alt_route, color: AppColors.neonLime, size: 22),
              const SizedBox(width: 8),
              Text(
                'NO ACTIVE ROADMAPS CONFIGURED',
                style: GoogleFonts.spaceMono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Consult the CHIEF Open Chatbot terminal to formulate your customized 2026 enterprise startup plan, car flipping strategy, or FIRE early retirement roadmap. Type "give me a roadmap" to deploy targets directly here.',
            style: AppTypography.monoSmallOf(context).copyWith(fontSize: 10.5, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetMilestoneCard(
    BuildContext context,
    DoomsAppState state,
    FinancialTarget target,
    NumberFormat currencyFormatter,
    AppPalette palette,
    bool isDark,
  ) {
    final double ceiling = target.targetPriceCeiling > 0 ? target.targetPriceCeiling : target.totalCalculatedCost;
    final double saved = target.currentAllocated;
    final double progress = ceiling > 0 ? (saved / ceiling).clamp(0.0, 1.0) : 0.0;
    final int readyPercentage = (progress * 100).toInt();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceGlass,
        border: Border.all(color: palette.border, width: 1.5),
      ),
      child: CustomPaint(
        painter: TechnicalGridPainter(
          gridSize: 20.0,
          gridColor: palette.borderSubtle,
          isDark: isDark,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Target Title & Roadmap Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target.title,
                        style: GoogleFonts.spaceMono(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ROADMAP: ${target.timelineRoadmap.toUpperCase()}',
                        style: GoogleFonts.spaceMono(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      color: target.targetType == FinancialTargetType.futureWealth
                          ? AppColors.electricViolet
                          : AppColors.neonLime,
                      child: Text(
                        target.targetType == FinancialTargetType.futureWealth ? 'WEALTH VAULT' : 'BUSINESS CapEx',
                        style: GoogleFonts.spaceMono(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: target.targetType == FinancialTargetType.futureWealth
                              ? AppColors.pureWhite
                              : AppColors.pitchBlack,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Sharp Brutalist Delete Button
                    InkWell(
                      key: ValueKey('delete_target_button_${target.id}'),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showDeleteConfirmationDialog(context, state, target);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: palette.surfaceHighlight,
                          border: Border.all(
                            color: AppColors.doomRed,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: AppColors.doomRed,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Progress Metrics & Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ACCUMULATED: ${currencyFormatter.format(saved)}',
                  style: GoogleFonts.spaceMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  'TARGET: ${currencyFormatter.format(ceiling)} ($readyPercentage%)',
                  style: GoogleFonts.spaceMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.neonLime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Visual Progress Bar
            Container(
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFE0E0E0),
                border: Border.all(color: palette.borderSubtle, width: 1.0),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  color: AppColors.neonLime,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Itemized Bill of Materials (BOM) Checklist Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ITEMIZED BILL OF MATERIALS (BOM)',
                  style: GoogleFonts.spaceMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: palette.accentLime,
                  ),
                ),
                Text(
                  '${target.items.where((i) => i.isChecked).length}/${target.items.length} PROVISIONED',
                  style: GoogleFonts.spaceMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // BOM Items List - Sanitized & Solid-Plate Layered Cards
            ...target.items.map(
              (item) => BOMChecklistItemCard(
                item: item,
                state: state,
                currencyFormatter: currencyFormatter,
                palette: palette,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Section B: 120Hz FUND OF FREEDOM (FOF) Capsule Module
  Widget _buildFundOfFreedomModule({
    required BuildContext context,
    required DoomsAppState state,
    required SovereigntyVault fofVault,
    required double fofCurrent,
    required double fofTarget,
    required double fofProgress,
    required double monthsSecured,
    required NumberFormat currencyFormatter,
  }) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return BrutalistCard(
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
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                      child: Text(
                        'LOCK',
                        style: AppTypography.brutalistAction.copyWith(
                          fontSize: 12,
                          color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'LOCK // SECURITY OVERVIEW',
                        style: AppTypography.titleMediumOf(context).copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const ValueKey('fof_calibrate_button'),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  FreedomSliderSheet.show(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: palette.surfaceGlass,
                    border: Border.all(
                      color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune, color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        'CALIBRATE',
                        style: AppTypography.monoSmall.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Fluid Wave Capsule Viewport
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 86,
                height: 170,
                decoration: BoxDecoration(
                  color: palette.surfaceHighlight,
                  border: Border.all(color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, width: 1.5),
                ),
                child: AnimatedBuilder(
                  animation: _fluidController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: FluidCapsulePainter(
                        fillPercentage: fofProgress,
                        wavePhase: _fluidController.value * 2 * math.pi,
                        monthsOfFreedom: monthsSecured,
                        targetMonths: 6.0,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SOVEREIGNTY RUNWAY', style: AppTypography.monoSmallOf(context).copyWith(fontSize: 10)),
                    const SizedBox(height: 4),
                    Text(
                      '${monthsSecured.toStringAsFixed(1)} MONTHS',
                      style: AppTypography.brandDisplayOf(context).copyWith(
                        fontSize: 26,
                        color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                        letterSpacing: -1.0,
                      ),
                    ),
                    Text('OF FREEDOM SECURED', style: AppTypography.monoSmall.copyWith(fontSize: 10.5, color: palette.textPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Divider(color: palette.borderSubtle, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('CURRENT:', style: AppTypography.monoSmallOf(context).copyWith(fontSize: 9.5)),
                        Text(currencyFormatter.format(fofCurrent), style: AppTypography.monoBodyOf(context).copyWith(fontSize: 11.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('TARGET (6 MOS):', style: AppTypography.monoSmallOf(context).copyWith(fontSize: 9.5)),
                        Text(currencyFormatter.format(fofTarget), style: AppTypography.monoSmallOf(context).copyWith(fontSize: 10.5)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('BURN RATE:', style: AppTypography.monoSmallOf(context).copyWith(fontSize: 9.5)),
                        Text('${currencyFormatter.format(state.profile.survivalBurnRate)}/mo', style: AppTypography.monoSmall.copyWith(fontSize: 10.5, color: AppColors.doomRed)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Yield / Partner B2B Ingestion Layer Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: palette.surfaceHighlight,
              border: Border.all(color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance, color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, size: 14),
                    const SizedBox(width: 6),
                    Text('LIQUID FD PARTNER (0.75% TRAIL)', style: AppTypography.monoSmallOf(context).copyWith(fontSize: 9)),
                  ],
                ),
                Text(
                  currencyFormatter.format(fofVault.b2bPartnerAllocation),
                  style: AppTypography.monoSmall.copyWith(color: isDark ? AppColors.neonLime : AppColors.electricViolet, fontWeight: FontWeight.w800, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
