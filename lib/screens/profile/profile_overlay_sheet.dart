import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/painters/dashed_border_painter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_button.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../state/dooms_app_state.dart';

/// Slide-Up Personal Profile Configuration & Identity Drawer
/// Houses operator alias, cashflow archetype, monthly income, survival burn rate,
/// and primary 3D mechanical "TERMINATE VAULT CONNECTION" sign-out target.
class ProfileOverlaySheet extends StatefulWidget {
  const ProfileOverlaySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (ctx) => const ProfileOverlaySheet(),
    );
  }

  @override
  State<ProfileOverlaySheet> createState() => _ProfileOverlaySheetState();
}

class _ProfileOverlaySheetState extends State<ProfileOverlaySheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _savePressController;
  late final Animation<double> _savePressAnimation;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _savingsTargetController = TextEditingController();

  String _selectedIncomeStyle = 'freelance_gig';
  bool _isSaving = false;
  bool _isComputingAI = false;
  bool _isInitialized = false;
  bool _isFormMutating = false;

  @override
  void initState() {
    super.initState();
    _savePressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _savePressAnimation = CurvedAnimation(
      parent: _savePressController,
      curve: Curves.easeOutBack,
    );

    _nameController.addListener(_onFormFieldMutated);
    _incomeController.addListener(_onFormFieldMutated);
    _savingsTargetController.addListener(_onFormFieldMutated);
  }

  void _onFormFieldMutated() {
    if (!_isFormMutating && mounted) {
      setState(() => _isFormMutating = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final profile = context.read<DoomsAppState>().profile;
      _nameController.text = profile.fullName;
      _selectedIncomeStyle = profile.incomeStyle;
      _incomeController.text = profile.monthlyIncome.toInt().toString();
      _savingsTargetController.text = profile.monthlySavingsTarget.toInt().toString();
      _isInitialized = true;
      _isFormMutating = false;
    }
  }

  @override
  void dispose() {
    _savePressController.dispose();
    _nameController.removeListener(_onFormFieldMutated);
    _incomeController.removeListener(_onFormFieldMutated);
    _savingsTargetController.removeListener(_onFormFieldMutated);
    _nameController.dispose();
    _incomeController.dispose();
    _savingsTargetController.dispose();
    super.dispose();
  }

  Future<void> _handleComputeSurvivalViaAI(DoomsAppState state) async {
    setState(() => _isComputingAI = true);
    HapticFeedback.heavyImpact();

    try {
      final double computedRate = await state.computeSurvivalBurnRateViaAI();

      if (mounted) {
        setState(() => _isComputingAI = false);
        final palette = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: palette.background,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: palette.accentLime, width: 1.5),
            ),
            content: Row(
              children: [
                Icon(Icons.auto_awesome, color: palette.accentLime, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI Survival Burn Rate Calibrated: ₹${NumberFormat("#,##,###").format(computedRate)}/mo',
                    style: AppTypography.monoSmallOf(context).copyWith(color: palette.textPrimary),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isComputingAI = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.doomRed,
            content: Text('AI calculation exception: $e', style: AppTypography.monoSmall),
          ),
        );
      }
    }
  }

  Future<void> _handleSaveProfile(DoomsAppState state) async {
    final name = _nameController.text.trim();
    final double income = double.tryParse(_incomeController.text.trim()) ?? state.profile.monthlyIncome;
    final double savingsTarget = double.tryParse(_savingsTargetController.text.trim()) ?? state.profile.monthlySavingsTarget;

    if (name.isEmpty) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.doomRed,
          content: Text('Please enter a valid full name.', style: AppTypography.monoSmall),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.heavyImpact();

    try {
      await state.updateUserProfiling(
        fullName: name,
        incomeStyle: _selectedIncomeStyle,
        financialPersona: state.profile.financialPersona,
        vulnerability: state.profile.doomSpendVulnerability,
        monthlyIncome: income,
        monthlySavingsTarget: savingsTarget,
      );

      await state.updateDailySpendingEnvelope(state.profile.dailySpendingEnvelope ?? 0.0);

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isFormMutating = false;
        });
        final palette = AppColors.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: palette.background,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: palette.accentLime, width: 1.5),
            ),
            content: Row(
              children: [
                Icon(Icons.check_circle, color: palette.accentLime, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Profile & Financial Cushion parameters updated!',
                    style: AppTypography.monoSmallOf(context).copyWith(color: palette.textPrimary),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.doomRed,
            content: Text('Profile update error: $e', style: AppTypography.monoSmall),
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
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final Color formBorderColor = isDark ? AppColors.neonLime : AppColors.matteCharcoal;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    Widget formBox = Container(
      decoration: BoxDecoration(
        color: palette.surfaceGlass,
        border: _isFormMutating
            ? null
            : Border.all(
                color: formBorderColor,
                width: 1.5,
              ),
        boxShadow: AppColors.brutalistShadow(
          color: palette.shadowColor,
          offset: 4.0,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PROFILE CONFIGURATION',
                style: GoogleFonts.spaceMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: isDark ? AppColors.pitchBlack : AppColors.paperSurface,
                child: Text(
                  _isFormMutating ? 'MUTATING // UNSAVED' : 'AI CFO SECURED',
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: _isFormMutating ? AppColors.electricAmber : palette.textSubtle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Field 1: Full Name
          _buildFieldLabel(context, '01 // OPERATOR ALIAS / NAME'),
          const SizedBox(height: 6),
          _buildGlassyTextField(
            context: context,
            controller: _nameController,
            hintText: 'Enter your full name or alter-ego handle',
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: 14),

          // Field 2: Income Style Dropdown
          _buildFieldLabel(context, '02 // CASHFLOW ARCHETYPE'),
          const SizedBox(height: 6),
          _buildIncomeStyleDropdown(context, palette),
          const SizedBox(height: 14),

          // Field 3: Monthly Income & Cushion
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(context, '03 // MONTHLY INCOME'),
                    const SizedBox(height: 6),
                    _buildGlassyTextField(
                      context: context,
                      controller: _incomeController,
                      hintText: '50000',
                      prefixText: '₹ ',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(context, '04 // TARGET CUSHION'),
                    const SizedBox(height: 6),
                    _buildGlassyTextField(
                      context: context,
                      controller: _savingsTargetController,
                      hintText: '15000',
                      prefixText: '₹ ',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Field 4: AI Survival Burn Rate Evaluator
          _buildFieldLabel(context, '05 // REGIONAL SURVIVAL BURN RATE'),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141414) : const Color(0xFFF2F2F2),
              border: Border.all(
                color: (isDark ? AppColors.neonLime : AppColors.matteCharcoal),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CALCULATED SURVIVAL CEILING:',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textSubtle,
                      ),
                    ),
                    Text(
                      '${currencyFormatter.format(state.profile.survivalBurnRate)} / MO',
                      style: GoogleFonts.spaceMono(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.neonLime : AppColors.electricViolet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Interactive AI Computation Button
                InkWell(
                  onTap: _isComputingAI ? null : () => _handleComputeSurvivalViaAI(state),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                      border: Border.all(
                        color: isDark ? AppColors.pitchBlack : AppColors.inkBlack,
                        width: 1.5,
                      ),
                      boxShadow: AppColors.brutalistShadow(
                        color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                        offset: 2.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.psychology_outlined,
                          color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isComputingAI
                              ? 'EVALUATING VIA GEMINI 2.0 FLASH...'
                              : '🤖 COMPUTE SURVIVAL CEILING VIA AI',
                          style: GoogleFonts.spaceMono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3D Mechanical "SAVE CHANGES" Button
          GestureDetector(
            onTapDown: (_) => _savePressController.forward(),
            onTapUp: (_) {
              _savePressController.reverse();
              _handleSaveProfile(state);
            },
            onTapCancel: () => _savePressController.reverse(),
            child: AnimatedBuilder(
              animation: _savePressAnimation,
              builder: (context, child) {
                final double pressProgress = _savePressAnimation.value;
                final double currentOffset = 4.0 * (1.0 - pressProgress);

                return Container(
                  width: double.infinity,
                  transform: Matrix4.translationValues(
                    pressProgress * 4.0,
                    pressProgress * 4.0,
                    0.0,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.neonLime : AppColors.matteCharcoal,
                    border: Border.all(
                      color: isDark ? AppColors.pitchBlack : AppColors.inkBlack,
                      width: 1.5,
                    ),
                    boxShadow: currentOffset > 0.5
                        ? [
                            BoxShadow(
                              color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                              offset: Offset(currentOffset, currentOffset),
                              blurRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Center(
                    child: Text(
                      _isSaving ? 'SAVING PROFILE...' : 'SAVE CHANGES →',
                      style: GoogleFonts.spaceMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (_isFormMutating) {
      formBox = CustomPaint(
        foregroundPainter: DashedBorderPainter(
          color: formBorderColor,
          strokeWidth: 1.5,
          dashPattern: const [6.0, 4.0],
        ),
        child: formBox,
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.90,
            decoration: BoxDecoration(
              color: isDark ? AppColors.pitchBlack.withOpacity(0.97) : AppColors.pureWhite,
              border: Border(
                top: BorderSide(color: palette.accentLime, width: 2.5),
                left: BorderSide(color: palette.borderColor, width: 1.5),
                right: BorderSide(color: palette.borderColor, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.accentLime.withOpacity(0.25),
                  blurRadius: 24,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top Header Bar
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  decoration: BoxDecoration(
                    color: palette.surfaceCard,
                    border: Border(bottom: BorderSide(color: palette.borderColor, width: 1.0)),
                  ),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: palette.accentLime,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  color: palette.accentLime,
                                  child: Text(
                                    'IDENTITY',
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      color: palette.isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'OPERATOR PROFILE // VAULT IDENTITY',
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: palette.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const BrutalistThemeIconButton(),
                              const SizedBox(width: 6),
                              IconButton(
                                icon: Icon(Icons.close, color: palette.textPrimary, size: 20),
                                onPressed: () => Navigator.of(context).pop(),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable Profile Form Body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: formBox,
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Base CTA: 🛑 SINGLE UNAMBIGUOUS EXIT CTA: "TERMINATE VAULT CONNECTION"
                        BrutalistButton(
                          label: 'TERMINATE VAULT CONNECTION',
                          variant: BrutalistButtonVariant.doomRed,
                          height: 52,
                          shadowOffset: 4.0,
                          onPressed: () async {
                            HapticFeedback.heavyImpact();
                            Navigator.of(context).pop();
                            await state.signOut();
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(BuildContext context, String label) {
    return Text(
      label,
      style: GoogleFonts.spaceMono(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: AppColors.of(context).textPrimary,
      ),
    );
  }

  Widget _buildGlassyTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String hintText,
    String? prefixText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : const Color(0xFFF7F7F7),
        border: Border.all(
          color: isDark ? AppColors.neonLime.withOpacity(0.4) : AppColors.matteCharcoal,
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: GoogleFonts.spaceMono(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
        cursorColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
        decoration: InputDecoration(
          hintText: hintText,
          prefixText: prefixText,
          prefixStyle: GoogleFonts.spaceMono(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.neonLime : AppColors.electricViolet,
          ),
          hintStyle: GoogleFonts.spaceMono(
            fontSize: 11,
            color: palette.textSubtle,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildIncomeStyleDropdown(BuildContext context, AppPalette palette) {
    final isDark = palette.isDark;

    final Map<String, String> archetypeLabels = {
      'freelance_gig': 'FREELANCE / GIG RUNNER (Variable Inflows)',
      'fixed_salary': 'SALARIED OPERATOR (Structured Paydays)',
      'pocket_money': 'STUDENT HUSTLER (Allowance & Side-Gigs)',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : const Color(0xFFF7F7F7),
        border: Border.all(
          color: isDark ? AppColors.neonLime.withOpacity(0.4) : AppColors.matteCharcoal,
          width: 1.5,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedIncomeStyle,
          isExpanded: true,
          dropdownColor: isDark ? AppColors.pitchBlack : AppColors.paperSurface,
          icon: Icon(Icons.arrow_drop_down, color: isDark ? AppColors.neonLime : AppColors.matteCharcoal),
          style: GoogleFonts.spaceMono(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedIncomeStyle = newValue;
                _isFormMutating = true;
              });
            }
          },
          items: archetypeLabels.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
        ),
      ),
    );
  }
}
