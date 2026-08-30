import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'brutalist_text_field.dart';
import '../../state/dooms_app_state.dart';

/// Glassy Brutalist Modal Bottom Sheet for Intercepting Impulse Doom-Spends
/// Features Dual-Button 3D Mechanical Press Targets (FOF vs. Launchpad)
/// compressing 4px along the 3D axis with haptic feedback on Curves.easeOutBack.
class DoomInterceptModal extends StatefulWidget {
  const DoomInterceptModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (ctx) => const DoomInterceptModal(),
    );
  }

  @override
  State<DoomInterceptModal> createState() => _DoomInterceptModalState();
}

class _DoomInterceptModalState extends State<DoomInterceptModal> {
  final TextEditingController _amountController = TextEditingController(text: '850');
  final TextEditingController _labelController = TextEditingController();
  String _selectedCategory = 'quick_commerce';
  String? _successTargetName;
  bool _isSuccess = false;

  final List<Map<String, dynamic>> _presets = [
    {'label': 'Zepto Munchies', 'amount': 350.0, 'category': 'quick_commerce'},
    {'label': 'Swiggy Cravings', 'amount': 650.0, 'category': 'food'},
    {'label': 'Zara Drop Sale', 'amount': 2499.0, 'category': 'clothing'},
    {'label': 'Midnight SNKRS', 'amount': 4999.0, 'category': 'clothing'},
    {'label': 'Steam Game Sale', 'amount': 1200.0, 'category': 'entertainment'},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _handleIntercept(String vaultType) async {
    final double? amount = double.tryParse(_amountController.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid impulse amount')),
      );
      return;
    }

    final targetName = vaultType == 'fof_vault' ? 'Fund of Freedom' : 'Side-Hustle Launchpad';
    HapticFeedback.heavyImpact();
    setState(() {
      _isSuccess = true;
      _successTargetName = targetName;
    });

    final state = context.read<DoomsAppState>();
    final String label = _labelController.text.trim().isNotEmpty
        ? _labelController.text.trim()
        : 'Intercepted ${_selectedCategory.replaceAll('_', ' ')} impulse';

    await state.interceptDoomSpend(
      amount: amount,
      category: _selectedCategory,
      label: label,
      targetVaultType: vaultType,
    );

    await Future.delayed(const Duration(milliseconds: 1300));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppColors.glassBlurSigma,
          sigmaY: AppColors.glassBlurSigma,
        ),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 20,
            right: 20,
            top: 24,
          ),
          decoration: BoxDecoration(
            color: isDark ? AppColors.pitchBlack.withOpacity(0.92) : AppColors.paperWhite.withOpacity(0.96),
            border: Border(
              top: const BorderSide(color: AppColors.neonLime, width: 3.0),
              left: BorderSide(color: palette.border, width: AppColors.borderWidth),
              right: BorderSide(color: palette.border, width: AppColors.borderWidth),
            ),
          ),
          child: _isSuccess
              ? _buildSuccessView(palette)
              : SingleChildScrollView(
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
                                color: AppColors.neonLime,
                                child: Text(
                                  'INTERCEPT ENGINE',
                                  style: AppTypography.brutalistAction.copyWith(fontSize: 12, color: AppColors.pitchBlack),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('// DUAL TARGET ROUTING', style: AppTypography.monoSmallOf(context)),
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
                        'HIJACK THE IMPULSE.',
                        style: AppTypography.titleLargeOf(context).copyWith(letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Route intercepted capital directly into your Freedom Fund or Side-Hustle Launchpad before dopamine takes over.',
                        style: AppTypography.bodyRegularOf(context),
                      ),
                      const SizedBox(height: 18),

                      // Quick Presets Wrap
                      Text('FREQUENT DOOM-SPEND TRIGGERS', style: AppTypography.monoSmallOf(context)),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _presets.map((p) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _amountController.text = (p['amount'] as double).toStringAsFixed(0);
                                    _selectedCategory = p['category'] as String;
                                    _labelController.text = p['label'] as String;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: palette.surfaceGlass,
                                    border: Border.all(
                                      color: palette.border,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        p['label'] as String,
                                        style: AppTypography.monoSmallOf(context).copyWith(color: palette.textPrimary),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        currencyFormatter.format(p['amount']),
                                        style: AppTypography.monoSmall.copyWith(
                                          color: AppColors.neonLime,
                                          fontWeight: FontWeight.w700,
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
                      const SizedBox(height: 18),

                      // Amount Input
                      BrutalistTextField(
                        controller: _amountController,
                        label: 'Impulse Amount (INR)',
                        hintText: 'e.g. 1500',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.neonLime, size: 20),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      const SizedBox(height: 14),

                      // Optional Label
                      BrutalistTextField(
                        controller: _labelController,
                        label: 'What were you about to buy? (Optional)',
                        hintText: 'e.g. Zara oversized hoodie, Midnight Swiggy biryani',
                      ),
                      const SizedBox(height: 14),

                      // Category Selector Chips
                      Text('SPEND CATEGORY', style: AppTypography.monoSmallOf(context)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'quick_commerce',
                          'clothing',
                          'food',
                          'entertainment',
                          'travel',
                        ].map((cat) {
                          final bool isSelected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(
                              cat.replaceAll('_', ' ').toUpperCase(),
                              style: AppTypography.monoSmall.copyWith(
                                color: isSelected ? AppColors.pitchBlack : palette.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.neonLime,
                            backgroundColor: palette.surfaceGlass,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                              side: BorderSide(
                                color: isSelected ? AppColors.neonLime : palette.border,
                                width: 1.0,
                              ),
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCategory = cat);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // =======================================================
                      // DUAL-BUTTON 3D MECHANICAL SAVING TARGETS
                      // Accented in Screaming Neon Lime (#C6FF33) with Curves.easeOutBack (4px compression)
                      // =======================================================
                      Text(
                        'CHOOSE CAPITAL REDIRECTION TARGET:',
                        style: GoogleFonts.spaceMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          // Button 1: Freedom Fund
                          Expanded(
                            child: _Mechanical3DButton(
                              label: 'LOCK TO\nFREEDOM FUND',
                              icon: Icons.shield_outlined,
                              isDark: isDark,
                              onPressed: () => _handleIntercept('fof_vault'),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Button 2: Side-Hustle Launchpad
                          Expanded(
                            child: _Mechanical3DButton(
                              label: 'LOCK TO\nLAUNCHPAD',
                              icon: Icons.rocket_launch_outlined,
                              isDark: isDark,
                              onPressed: () => _handleIntercept('side_hustle_launchpad'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildSuccessView(AppPalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.neonLime,
              border: Border.all(color: palette.isDark ? AppColors.pureWhite : AppColors.inkBlack, width: 2.0),
              boxShadow: AppColors.neonGlow(color: AppColors.neonLime, spread: 2.0),
            ),
            child: const Icon(Icons.shield_outlined, color: AppColors.pitchBlack, size: 40),
          ),
          const SizedBox(height: 20),
          Text(
            'IMPULSE INTERCEPTED.',
            style: AppTypography.brandDisplay.copyWith(fontSize: 26, color: AppColors.neonLime),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '₹${_amountController.text} successfully locked into ${_successTargetName ?? "your Vault"}.',
            style: AppTypography.monoBodyOf(context),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Autonomous Balance Synchronized • Yield Routing Active',
            style: AppTypography.monoSmall.copyWith(color: AppColors.electricViolet),
          ),
        ],
      ),
    );
  }
}

/// 3D Mechanical Hard-Bordered Press Button Accented in Screaming Neon Lime (#C6FF33)
/// Compresses 4px down along its 3D axis on Curves.easeOutBack with haptic feedback.
class _Mechanical3DButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isDark;
  final VoidCallback onPressed;

  const _Mechanical3DButton({
    required this.label,
    required this.icon,
    required this.isDark,
    required this.onPressed,
  });

  @override
  State<_Mechanical3DButton> createState() => _Mechanical3DButtonState();
}

class _Mechanical3DButtonState extends State<_Mechanical3DButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _pressAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.mediumImpact();
        _pressController.forward();
      },
      onTapUp: (_) {
        _pressController.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _pressAnimation,
        builder: (context, child) {
          final double progress = _pressAnimation.value;
          final double currentOffset = 4.0 * (1.0 - progress);

          return Transform.translate(
            offset: Offset(progress * 4.0, progress * 4.0),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.neonLime,
                border: Border.all(
                  color: AppColors.pitchBlack,
                  width: 2.0,
                ),
                boxShadow: currentOffset > 0.4
                    ? [
                        BoxShadow(
                          color: widget.isDark ? AppColors.pureWhite : AppColors.inkBlack,
                          offset: Offset(currentOffset, currentOffset),
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: 18, color: AppColors.pitchBlack),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      widget.label,
                      style: GoogleFonts.spaceMono(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: AppColors.pitchBlack,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
