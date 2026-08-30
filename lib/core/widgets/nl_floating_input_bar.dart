import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../services/voice_input_service.dart';
import '../../state/dooms_app_state.dart';

/// Global Natural Language & Voice Floating Action Entry Track
/// Glassy Brutalist floating input bar with 15pt Gaussian blur refraction,
/// 3D mechanical press-and-hold microphone button, live audio oscillation wave,
/// and streaming Gemini 1.5 Flash parsing pipeline.
class NlFloatingInputBar extends StatefulWidget {
  const NlFloatingInputBar({super.key});

  @override
  State<NlFloatingInputBar> createState() => _NlFloatingInputBarState();
}

class _NlFloatingInputBarState extends State<NlFloatingInputBar>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final VoiceInputService _voiceService = VoiceInputService();

  late final AnimationController _micPressController;
  late final Animation<double> _micPressAnimation;

  bool _isListening = false;
  double _soundLevel = 0.0;
  String _liveVoiceTranscript = '';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {});
    });

    _micPressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _micPressAnimation = CurvedAnimation(
      parent: _micPressController,
      curve: Curves.easeOutBack,
    );

    _voiceService.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _micPressController.dispose();
    _voiceService.cancelListening();
    super.dispose();
  }

  Future<void> _handleSubmitText(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    HapticFeedback.mediumImpact();
    _controller.clear();
    _focusNode.unfocus();

    final state = context.read<DoomsAppState>();
    final palette = AppColors.of(context);

    try {
      final parsed = await state.processNaturalLanguageLog(text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: palette.background,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: AppColors.neonLime, width: 1.5),
            ),
            content: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.neonLime, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI Logged: ${parsed.label} • ₹${parsed.amount.toStringAsFixed(0)} (${parsed.category})',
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
        final cleanErr = e.toString().replaceAll('Exception: ', '').replaceAll('ArgumentError: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: palette.background,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: AppColors.doomRed, width: 1.5),
            ),
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.doomRed, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cleanErr,
                    style: AppTypography.monoSmallOf(context).copyWith(
                      color: AppColors.doomRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Press-and-Hold Voice Ingestion Lifecycle
  // ---------------------------------------------------------------------------

  Future<void> _onMicPressStart() async {
    HapticFeedback.heavyImpact();
    _micPressController.forward();

    setState(() {
      _isListening = true;
      _liveVoiceTranscript = '';
      _soundLevel = 0.0;
    });

    await _voiceService.startListening(
      onResult: (transcript) {
        if (mounted) {
          setState(() {
            _liveVoiceTranscript = transcript;
          });
        }
      },
      onSoundLevel: (level) {
        if (mounted) {
          setState(() {
            _soundLevel = level;
          });
        }
      },
    );
  }

  Future<void> _onMicPressEnd() async {
    HapticFeedback.mediumImpact();
    _micPressController.reverse();

    final capturedTranscript = _liveVoiceTranscript;
    await _voiceService.stopListening();

    setState(() {
      _isListening = false;
      _soundLevel = 0.0;
    });

    if (capturedTranscript.trim().isNotEmpty) {
      await _handleSubmitText(capturedTranscript);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final bool isParsing = state.isNlParsing;
    final palette = AppColors.of(context);
    final isDark = palette.isDark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppColors.glassBlurSigma,
            sigmaY: AppColors.glassBlurSigma,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: _isListening
                  ? AppColors.neonLime.withOpacity(0.12)
                  : palette.surfaceGlass,
              border: Border.all(
                color: _isListening
                    ? AppColors.neonLime
                    : (_focusNode.hasFocus
                        ? (isDark ? AppColors.neonLime : AppColors.inkBlack)
                        : palette.border),
                width: AppColors.borderWidth,
              ),
              boxShadow: AppColors.brutalistShadow(
                color: _isListening ? AppColors.neonLime : palette.shadowColor,
                offset: 4.0,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                // Gemini AI Badge / Live Waveform Pill
                if (_isListening)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    color: AppColors.neonLime,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.graphic_eq, color: AppColors.pitchBlack, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'RECORDING (${_soundLevel > 0 ? "${_soundLevel.toStringAsFixed(1)}dB" : "LIVE"})',
                          style: AppTypography.monoSmall.copyWith(
                            fontSize: 9,
                            color: AppColors.pitchBlack,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    color: isDark ? AppColors.pitchBlack : AppColors.inkBlack,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt, color: AppColors.neonLime, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          'DOOMS. INTELLIGENCE TRACK',
                          style: AppTypography.monoSmall.copyWith(
                            fontSize: 9,
                            color: AppColors.neonLime,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 8),

                // Text Input Field (Shifts hint dynamically when listening)
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onSubmitted: (val) => _handleSubmitText(val),
                    style: AppTypography.monoBodyOf(context).copyWith(
                      fontSize: 13,
                      color: palette.textPrimary,
                    ),
                    cursorColor: isDark ? AppColors.neonLime : AppColors.inkBlack,
                    decoration: InputDecoration(
                      hintText: _isListening
                          ? (_liveVoiceTranscript.isNotEmpty
                              ? '"$_liveVoiceTranscript"'
                              : 'LISTENING FOR THE DAMAGE...')
                          : 'e.g. "spent 340 at starbucks", "got 15k gig"',
                      hintStyle: AppTypography.monoSmallOf(context).copyWith(
                        fontSize: 11,
                        color: _isListening ? AppColors.neonLime : palette.textSubtle,
                        fontWeight: _isListening ? FontWeight.w700 : FontWeight.w500,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                      filled: false,
                    ),
                  ),
                ),

                // =============================================================
                // BRUTALIST 3D MECHANICAL MICROPHONE BUTTON
                // 1.5px hard border, Screaming Neon Lime (#C6FF33) accent,
                // Press-and-hold elastic 3D compression curve (easeOutBack)
                // =============================================================
                GestureDetector(
                  onTapDown: (_) => _onMicPressStart(),
                  onTapUp: (_) => _onMicPressEnd(),
                  onTapCancel: () => _onMicPressEnd(),
                  child: AnimatedBuilder(
                    animation: _micPressAnimation,
                    builder: (context, child) {
                      final double pressProgress = _micPressAnimation.value;
                      final double currentOffset = 3.0 * (1.0 - pressProgress);

                      return Container(
                        margin: const EdgeInsets.only(right: 6),
                        transform: Matrix4.translationValues(
                          pressProgress * 3.0,
                          pressProgress * 3.0,
                          0.0,
                        ),
                        decoration: BoxDecoration(
                          color: _isListening ? AppColors.neonLime : palette.surfaceGlass,
                          border: Border.all(
                            color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                            width: 1.5,
                          ),
                          boxShadow: currentOffset > 0.5
                              ? [
                                  BoxShadow(
                                    color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                                    offset: Offset(currentOffset, currentOffset),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        padding: const EdgeInsets.all(7),
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none,
                          color: _isListening
                              ? AppColors.pitchBlack
                              : (isDark ? AppColors.neonLime : AppColors.inkBlack),
                          size: 18,
                        ),
                      );
                    },
                  ),
                ),

                // Text Submit Button / Spinner
                if (isParsing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.neonLime),
                    ),
                  )
                else
                  IconButton(
                    icon: Icon(
                      Icons.arrow_upward,
                      color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                      size: 20,
                    ),
                    onPressed: () => _handleSubmitText(_controller.text),
                    splashRadius: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
