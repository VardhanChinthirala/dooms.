import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

/// Re-Engineered Brutalist Bottom Chat Input Bar with Microphone Trigger
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isAITyping;
  final AppPalette palette;
  final bool isDark;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSend;
  final VoidCallback? onMicTap;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isAITyping,
    required this.palette,
    required this.isDark,
    this.onSubmitted,
    this.onSend,
    this.onMicTap,
  });

  void _handleMicPressed() {
    HapticFeedback.mediumImpact();
    debugPrint("[DIAGNOSTIC TRACE] INITIALIZING ON-DEVICE SPEECH-TO-TEXT LISTEN CHANNEL... AUDIO CHANNELS OPEN.");
    onMicTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        // Solid background plate layer
        color: isDark ? const Color(0xFF111111) : AppColors.pureWhite,
        // Explicit 1.5px solid Matte Charcoal / border frame
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.glassBorder : AppColors.charcoalDark,
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Text Input Box with 1.5px frame and inner padding
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
                border: Border.all(
                  color: focusNode.hasFocus
                      ? (isDark ? AppColors.neonLime : AppColors.electricViolet)
                      : (isDark ? AppColors.glassBorder : AppColors.charcoalDark),
                  width: 1.5,
                ),
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: onSubmitted,
                style: GoogleFonts.spaceMono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.pureWhite : const Color(0xFF111111),
                ),
                cursorColor: isDark ? AppColors.neonLime : AppColors.electricViolet,
                decoration: InputDecoration(
                  hintText: 'Ask financial query or type "give me a roadmap"...',
                  hintStyle: GoogleFonts.spaceMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.subtleGray : const Color(0xFF666666),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Brutalist Voice Microphone Icon Button (Icons.mic)
          InkWell(
            key: const ValueKey('chat_input_mic_button'),
            onTap: _handleMicPressed,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
                border: Border.all(
                  color: isDark ? AppColors.pureWhite : AppColors.charcoalDark,
                  width: 1.5,
                ),
                boxShadow: AppColors.brutalistShadow(
                  color: isDark ? Colors.black : const Color(0x33000000),
                  offset: 2.0,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.mic,
                  size: 20,
                  color: isDark ? AppColors.pureWhite : const Color(0xFF111111),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send Arrow Button
          InkWell(
            key: const ValueKey('chat_input_send_button'),
            onTap: isAITyping ? null : onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
                border: Border.all(
                  color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  width: 1.5,
                ),
                boxShadow: AppColors.brutalistShadow(
                  color: isDark ? AppColors.pureWhite : AppColors.inkBlack,
                  offset: 2.0,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_upward,
                  size: 20,
                  color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
