import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../painters/dashed_border_painter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'brutalist_button.dart';
import '../../state/dooms_app_state.dart';

/// Glassy Brutalist Interactive Configuration Sheet for Survival Burn Rate & Freedom Runway
/// 15pt Gaussian blur hardware refraction, glass metrics readout, active mutation state with dashed line layer,
/// and real-time slider parallax.
class FreedomSliderSheet extends StatefulWidget {
  const FreedomSliderSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (ctx) => const FreedomSliderSheet(),
    );
  }

  @override
  State<FreedomSliderSheet> createState() => _FreedomSliderSheetState();
}

class _FreedomSliderSheetState extends State<FreedomSliderSheet> {
  late double _currentBurnRate;
  late double _targetMonths;
  bool _isSliding = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<DoomsAppState>();
    _currentBurnRate = state.profile.survivalBurnRate;
    _targetMonths = 6.0;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    final double computedMonths = _currentBurnRate > 0
        ? (state.fofVault.currentBalance / _currentBurnRate)
        : 0.0;

    final double targetTotal = _currentBurnRate * _targetMonths;
    final borderColor = isDark ? AppColors.neonLime : AppColors.matteCharcoal;

    Widget metricBox = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceGlass,
        border: _isSliding
            ? null
            : Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isSliding ? 'MUTATING SURVIVAL BURN' : 'MONTHLY SURVIVAL BURN',
                style: AppTypography.monoSmallOf(context).copyWith(
                  fontWeight: FontWeight.w700,
                  color: _isSliding ? (isDark ? AppColors.neonLime : AppColors.electricViolet) : palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                currencyFormatter.format(_currentBurnRate),
                style: AppTypography.monoHeadlineOf(context).copyWith(fontSize: 24),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${computedMonths.toStringAsFixed(1)} MONTHS',
                  style: AppTypography.brutalistAction.copyWith(
                    fontSize: 16,
                    color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  ),
                ),
                Text(
                  'RUNWAY SECURED',
                  style: AppTypography.monoSmall.copyWith(
                    fontSize: 9,
                    color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (_isSliding) {
      metricBox = CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: borderColor,
          strokeWidth: 1.5,
          dashPattern: const [6.0, 4.0],
        ),
        child: metricBox,
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppColors.glassBlurSigma,
          sigmaY: AppColors.glassBlurSigma,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.pitchBlack.withOpacity(0.90) : AppColors.paperWhite.withOpacity(0.95),
            border: Border(
              top: BorderSide(color: isDark ? AppColors.neonLime : AppColors.matteCharcoal, width: 3.0),
              left: BorderSide(color: palette.border, width: AppColors.borderWidth),
              right: BorderSide(color: palette.border, width: AppColors.borderWidth),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                        child: Text(
                          'fof. ENGINE CONFIG',
                          style: AppTypography.brutalistAction.copyWith(
                            fontSize: 12,
                            color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isSliding ? '// ACTIVE MUTATION' : '// SURVIVAL CALCULATION',
                        style: AppTypography.monoSmallOf(context).copyWith(
                          color: _isSliding ? (isDark ? AppColors.neonLime : AppColors.electricViolet) : palette.textSubtle,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: palette.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                'SURVIVAL BURN RATE',
                style: AppTypography.titleLargeOf(context),
              ),
              const SizedBox(height: 4),
              Text(
                'How much hard capital do you strictly need per month for rent, food & wifi?',
                style: AppTypography.bodyRegularOf(context),
              ),
              const SizedBox(height: 20),

              // Realtime Reading Metric Glass Box with Active Mutation state
              metricBox,
              const SizedBox(height: 20),

              // Slider Control
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
                  inactiveTrackColor: palette.borderSubtle,
                  thumbColor: isDark ? AppColors.pureWhite : AppColors.matteCharcoal,
                  overlayColor: (isDark ? AppColors.neonLime : AppColors.electricViolet).withOpacity(0.25),
                  trackHeight: 6,
                ),
                child: Slider(
                  value: _currentBurnRate,
                  min: 5000.0,
                  max: 100000.0,
                  divisions: 95,
                  onChanged: (val) {
                    setState(() {
                      _isSliding = true;
                      _currentBurnRate = val;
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('₹5,000 / mo (Minimalist)', style: AppTypography.monoSmallOf(context)),
                  Text('₹1,00,000 / mo (Metropolis)', style: AppTypography.monoSmallOf(context)),
                ],
              ),
              const SizedBox(height: 24),

              // Target Runway Selection Chips
              Text('DESIRED FREEDOM RUNWAY TARGET', style: AppTypography.monoSmallOf(context)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [3.0, 6.0, 12.0].map((months) {
                  final bool isSelected = _targetMonths == months;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _targetMonths = months);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? (isDark ? AppColors.neonLime : AppColors.matteCharcoal) : palette.surfaceGlass,
                            border: Border.all(
                              color: isSelected ? (isDark ? AppColors.pureWhite : AppColors.inkBlack) : palette.border,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${months.toInt()} MONTHS',
                            style: AppTypography.monoSmall.copyWith(
                              color: isSelected ? (isDark ? AppColors.pitchBlack : AppColors.pureWhite) : palette.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'Target Fund Pool needed: ${currencyFormatter.format(targetTotal)}',
                style: AppTypography.monoSmall.copyWith(color: isDark ? AppColors.neonLime : AppColors.electricViolet),
              ),
              const SizedBox(height: 24),

              // Save Button
              BrutalistButton(
                label: 'APPLY SURVIVAL BENCHMARK →',
                variant: BrutalistButtonVariant.neonPrimary,
                onPressed: () async {
                  HapticFeedback.heavyImpact();
                  await state.updateSurvivalBurnRate(_currentBurnRate);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
