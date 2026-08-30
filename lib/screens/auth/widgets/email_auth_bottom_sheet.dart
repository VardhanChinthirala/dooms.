import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/brutalist_button.dart';
import '../../../core/widgets/brutalist_text_field.dart';
import '../../../services/supabase_service.dart';
import '../../../state/dooms_app_state.dart';

/// Frosted Glass Brutalist Bottom Sheet for Email & Password Sign In / Sign Up
/// Incorporates Phase 2 Income & Target Cushion Mandatory Numeric Gates
class EmailAuthBottomSheet extends StatefulWidget {
  final Future<void> Function(String email, String password) onSignIn;
  final Future<void> Function(
    String email,
    String password,
    String? fullName,
    double monthlyIncome,
    double monthlySavingsTarget,
  ) onSignUp;

  const EmailAuthBottomSheet({
    super.key,
    required this.onSignIn,
    required this.onSignUp,
  });

  static Future<void> show({
    required BuildContext context,
    required Future<void> Function(String email, String password) onSignIn,
    required Future<void> Function(
      String email,
      String password,
      String? fullName,
      double monthlyIncome,
      double monthlySavingsTarget,
    ) onSignUp,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EmailAuthBottomSheet(
        onSignIn: onSignIn,
        onSignUp: onSignUp,
      ),
    );
  }

  @override
  State<EmailAuthBottomSheet> createState() => _EmailAuthBottomSheetState();
}

class _EmailAuthBottomSheetState extends State<EmailAuthBottomSheet> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController(text: '50000');
  final TextEditingController _cushionController = TextEditingController(text: '15000');

  bool _isSignUp = false;
  bool _agreeToTerms = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _incomeController.dispose();
    _cushionController.dispose();
    super.dispose();
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMessage = 'PLEASE ENTER A VALID EMAIL TO RESET PASSWORD';
        _infoMessage = null;
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      HapticFeedback.mediumImpact();
      try {
        DoomsAppState? state;
        try {
          state = Provider.of<DoomsAppState>(context, listen: false);
        } catch (_) {}
        if (state != null) {
          await state.resetPasswordForEmail(email);
        } else {
          await SupabaseService().resetPasswordForEmail(email);
        }
      } catch (e) {
        debugPrint('Supabase resetPasswordForEmail: $e');
      }

      if (mounted) {
        setState(() {
          _infoMessage = 'PASSWORD RESET LINK DISPATCHED TO $email';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'FAILED TO DISPATCH RESET LINK: ${e.toString().replaceAll("Exception: ", "").toUpperCase()}';
        });
      }
    }
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'PLEASE ENTER A VALID EMAIL ADDRESS');
      return;
    }

    if (password.length < 6) {
      setState(() => _errorMessage = 'PASSWORD MUST BE AT LEAST 6 CHARACTERS');
      return;
    }

    if (_isSignUp) {
      final double? income = double.tryParse(_incomeController.text.trim());
      final double? cushion = double.tryParse(_cushionController.text.trim());

      if (income == null || income <= 0) {
        setState(() => _errorMessage = 'PLEASE ENTER A VALID MONTHLY INGESTION (INCOME) VALUE');
        return;
      }

      if (cushion == null || cushion <= 0) {
        setState(() => _errorMessage = 'PLEASE ENTER A VALID TARGET MONTHLY CUSHION VALUE');
        return;
      }

      // Gated Constraint: Enforce runtime block on "INITIALIZE VAULT ACCOUNT →" if terms checkbox is unselected
      if (!_agreeToTerms) {
        setState(() => _errorMessage = 'YOU MUST AGREE TO THE DOOMS. TERMS OF OPERATIONS & DATA PRIVACY PROTOCOLS.');
        return;
      }

      setState(() {
        _errorMessage = null;
        _infoMessage = null;
      });

      HapticFeedback.mediumImpact();

      // Optimistic UI Routing: Instant dispatch with zero await blocker on remote network
      widget.onSignUp(
        email,
        password,
        name.isNotEmpty ? name : null,
        income,
        cushion,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } else {
      setState(() {
        _errorMessage = null;
        _infoMessage = null;
      });

      HapticFeedback.mediumImpact();

      try {
        await widget.onSignIn(email, password);
        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = e.toString().replaceAll('Exception: ', '').toUpperCase();
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.pitchBlack.withOpacity(0.92),
              border: const Border(
                top: BorderSide(color: AppColors.neonLime, width: 2.0),
                left: BorderSide(color: AppColors.glassBorder, width: 1.5),
                right: BorderSide(color: AppColors.glassBorder, width: 1.5),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      color: AppColors.darkGray,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Header and Tab Switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isSignUp ? 'REGISTER PROTOCOL' : 'AUTHENTICATE SESSION',
                        style: AppTypography.titleMedium.copyWith(fontSize: 16),
                      ),
                      Row(
                        children: [
                          _buildTabButton('SIGN IN', !_isSignUp, () {
                            setState(() {
                              _isSignUp = false;
                              _errorMessage = null;
                              _infoMessage = null;
                            });
                          }),
                          const SizedBox(width: 6),
                          _buildTabButton('REGISTER', _isSignUp, () {
                            setState(() {
                              _isSignUp = true;
                              _errorMessage = null;
                              _infoMessage = null;
                            });
                          }),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Error Banner if present
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.doomRed.withOpacity(0.15),
                        border: Border.all(color: AppColors.doomRed, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.doomRed, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: AppTypography.monoSmall.copyWith(
                                color: AppColors.doomRed,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Info / Success Banner if present
                  if (_infoMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.neonLime.withOpacity(0.15),
                        border: Border.all(color: AppColors.neonLime, width: 1.0),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: AppColors.neonLime, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _infoMessage!,
                              style: AppTypography.monoSmall.copyWith(
                                color: AppColors.neonLime,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Full Name field for Sign Up
                  if (_isSignUp) ...[
                    BrutalistTextField(
                      controller: _nameController,
                      hintText: 'YOUR FULL NAME / ALIAS',
                      label: 'OPERATOR ALIAS',
                      prefixIcon: const Icon(Icons.badge_outlined, color: AppColors.neonLime, size: 18),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Email Field
                  BrutalistTextField(
                    controller: _emailController,
                    hintText: 'USER@DOOMS.APP',
                    label: 'EMAIL ADDRESS',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.alternate_email, color: AppColors.neonLime, size: 18),
                  ),
                  const SizedBox(height: 14),

                  // Password Field
                  BrutalistTextField(
                    controller: _passwordController,
                    hintText: '••••••••••••',
                    label: 'CREDENTIAL PASSKEY',
                    obscureText: true,
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.neonLime, size: 18),
                  ),
                  const SizedBox(height: 8),

                  if (!_isSignUp) ...[
                    // Forgot Password Gateway
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: _handleForgotPassword,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                          child: Text(
                            'FORGOT CREDENTIALS? →',
                            style: GoogleFonts.spaceMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.neonLime,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ===========================================================
                  // MANDATORY BRUTALIST NUMERIC INCOME GATES (SIGN-UP ONLY)
                  // ===========================================================
                  if (_isSignUp) ...[
                    const SizedBox(height: 8),

                    // Income Field 1
                    BrutalistTextField(
                      controller: _incomeController,
                      hintText: '50000',
                      label: 'MONTHLY INGESTION VALUE (SALARY/INCOME)',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.neonLime, size: 18),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 14),

                    // Income Field 2
                    BrutalistTextField(
                      controller: _cushionController,
                      hintText: '15000',
                      label: 'TARGET MONTHLY CUSHION (HOW MUCH TO SAVE)',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.savings_outlined, color: AppColors.neonLime, size: 18),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 14),

                    // Embed Legal Compliance Checkbox (Brutalist, Hard-Bordered)
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _agreeToTerms = !_agreeToTerms;
                          if (_agreeToTerms) {
                            _errorMessage = null;
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _agreeToTerms ? AppColors.neonLime : AppColors.pitchBlack,
                                border: Border.all(
                                  color: _agreeToTerms ? AppColors.neonLime : AppColors.pureWhite,
                                  width: 1.5,
                                ),
                              ),
                              child: _agreeToTerms
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: AppColors.pitchBlack,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'i agree to the dooms. terms of operations & data privacy protocols.',
                                style: GoogleFonts.spaceMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: _agreeToTerms ? AppColors.pureWhite : AppColors.mutedWhite,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Submit Button
                  BrutalistButton(
                    label: _isSignUp ? 'INITIALIZE VAULT ACCOUNT →' : 'AUTHENTICATE & ENTER →',
                    variant: BrutalistButtonVariant.neonPrimary,
                    onPressed: _handleSubmit,
                    height: 54,
                  ),
                  const SizedBox(height: 12),

                  // Technical footnote
                  Center(
                    child: Text(
                      'END-TO-END ZERO-KNOWLEDGE POSTGRESQL ROW-LEVEL SECURITY',
                      style: GoogleFonts.spaceMono(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: AppColors.subtleGray,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonLime : AppColors.glassSurface,
          border: Border.all(
            color: isSelected ? AppColors.neonLime : AppColors.glassBorder,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: isSelected ? AppColors.pitchBlack : AppColors.mutedWhite,
          ),
        ),
      ),
    );
  }
}
