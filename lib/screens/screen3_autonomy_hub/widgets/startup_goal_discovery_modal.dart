import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/brutalist_button.dart';
import '../../../models/financial_target.dart';
import '../../../services/gemini_ai_service.dart';
import '../../../state/dooms_app_state.dart';

/// Multi-Target Interactive AI Startup Architect & Personal CFO Chatbot Modal
/// Re-architected with continuous Gemini ChatSession (`model.startChat()`),
/// stateful PostgreSQL persistence across active sessions,
/// multi-turn conversational clarifying questions (scale, geography, equipment),
/// and finalized 2026 Indian BOM synthesis upon "LOCKING TARGET NOW."
class StartupGoalDiscoveryModal extends StatefulWidget {
  final String? initialPrompt;

  const StartupGoalDiscoveryModal({
    super.key,
    this.initialPrompt,
  });

  static Future<void> show(BuildContext context, {String? initialPrompt}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (ctx) => StartupGoalDiscoveryModal(initialPrompt: initialPrompt),
    );
  }

  @override
  State<StartupGoalDiscoveryModal> createState() => _StartupGoalDiscoveryModalState();
}

class _StartupGoalDiscoveryModalState extends State<StartupGoalDiscoveryModal> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _inputFocus = FocusNode();

  LaunchpadChatSession? _chatSession;
  bool _isAITyping = false;
  bool _isHydrating = true;
  FinancialTarget? _lockedTarget;

  final List<Map<String, dynamic>> _quickPresets = [
    {
      'label': '🎥 YouTube Studio',
      'prompt': 'I want to start a high-production YouTube channel with 4K camera and studio audio.',
      'type': 'business',
    },
    {
      'label': '🔥 FIRE Fast-Track',
      'prompt': 'I want to retire fast with a deterministic FIRE roadmap.',
      'type': 'wealth',
    },
    {
      'label': '🏗️ Construction Co',
      'prompt': 'I want to start a construction company.',
      'type': 'business',
    },
    {
      'label': '☕ Artisanal Cafe',
      'prompt': 'I want to open an artisanal cafe.',
      'type': 'business',
    },
    {
      'label': '🤖 AI Micro-SaaS',
      'prompt': 'I want to launch an AI Micro-SaaS with Claude API & GPU compute.',
      'type': 'business',
    },
    {
      'label': '👕 Streetwear Brand',
      'prompt': 'I want to start an independent streetwear clothing brand.',
      'type': 'business',
    },
    {
      'label': '🛡️ Future Wealth Cushion',
      'prompt': 'I want to save money for the future.',
      'type': 'wealth',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = Provider.of<DoomsAppState>(context, listen: false);
      _chatSession = state.geminiAiService.createLaunchpadChatSession(
        userId: state.currentUserId,
        targetIndex: state.targets.length + 1,
        supabaseService: state.supabaseService,
      );

      // Hydrate stateful message history from Supabase
      await _chatSession!.hydrateSessionHistory();

      if (mounted) {
        setState(() {
          _isHydrating = false;
          // Check if previous session was already locked
          final lockedMsg = _chatSession!.messages.where((m) => m.isLocked && m.finalizedTarget != null);
          if (lockedMsg.isNotEmpty) {
            _lockedTarget = lockedMsg.last.finalizedTarget;
          }
        });
        _scrollToBottom();

        if (widget.initialPrompt != null &&
            widget.initialPrompt!.trim().isNotEmpty &&
            _chatSession!.messages.isEmpty) {
          _handleSendMessage(widget.initialPrompt!);
        }
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSendMessage([String? overrideText]) async {
    final text = (overrideText ?? _textController.text).trim();
    if (text.isEmpty || _isAITyping || _chatSession == null) return;

    _textController.clear();
    HapticFeedback.lightImpact();

    setState(() {
      _isAITyping = true;
    });
    _scrollToBottom();

    try {
      final response = await _chatSession!.sendMessage(text);
      if (mounted) {
        setState(() {
          _isAITyping = false;
          if (response.isError) {
            _lockedTarget = null;
          } else if (response.isLocked && response.finalizedTarget != null) {
            _lockedTarget = response.finalizedTarget;
          }
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAITyping = false;
          _lockedTarget = null;
        });
      }
    }
  }

  Future<void> _handleActivateTarget(DoomsAppState state) async {
    if (_lockedTarget == null) return;

    HapticFeedback.heavyImpact();
    await state.addSynthesizedTarget(_lockedTarget!);

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.pitchBlack,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: AppColors.neonLime, width: 1.5),
          ),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.neonLime, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Target "${_lockedTarget!.title}" locked into Autonomy Hub & Launchpad Vault!',
                  style: AppTypography.monoSmall.copyWith(color: AppColors.pureWhite),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final messages = _chatSession?.messages ?? [];

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.88,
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
                _buildModalHeader(context, palette),

                // Main Conversational Body
                Expanded(
                  child: _isHydrating
                      ? Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            color: palette.accentLime,
                          ),
                        )
                      : (messages.isEmpty
                          ? _buildEmptyStatePresets(context, palette)
                          : _buildChatFeed(context, palette, state, messages)),
                ),

                // Bottom Fixed Input Bar
                _buildChatInputBar(context, palette),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModalHeader(BuildContext context, AppPalette palette) {
    return Container(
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: palette.accentLime,
                    child: Text(
                      'CHIEF',
                      style: GoogleFonts.spaceMono(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: palette.isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'CHIEF // BUSINESS ARCHITECT',
                    style: GoogleFonts.spaceMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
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
    );
  }

  Widget _buildEmptyStatePresets(BuildContext context, AppPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            'WHAT ARE YOU BUILDING OR PROTECTING?',
            style: AppTypography.brandDisplayOf(context).copyWith(
              fontSize: 22,
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The AI CFO will interview you conversationally to understand your scale, Indian geography, and equipment needs before formulating your customized 2026 Bill of Materials (BOM).',
            style: AppTypography.monoSmall.copyWith(
              fontSize: 11,
              color: palette.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'SELECT A LAUNCHPAD TARGET OR TYPE BELOW:',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: palette.accentLime,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(_quickPresets.length, (index) {
            final p = _quickPresets[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => _handleSendMessage(p['prompt'] as String),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.surfaceCard,
                    border: Border.all(color: palette.borderColor, width: 1.2),
                    boxShadow: AppColors.brutalistShadow(color: palette.shadowColor, offset: 2.0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['label'] as String,
                              style: GoogleFonts.spaceMono(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p['prompt'] as String,
                              style: GoogleFonts.spaceMono(
                                fontSize: 10,
                                color: palette.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: 16, color: palette.accentLime),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChatFeed(
    BuildContext context,
    AppPalette palette,
    DoomsAppState state,
    List<LaunchpadChatMessage> messages,
  ) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: messages.length + (_isAITyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && _isAITyping) {
          return _buildTypingIndicator(palette);
        }

        final msg = messages[index];
        return _buildMessageBubble(context, palette, state, msg);
      },
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    AppPalette palette,
    DoomsAppState state,
    LaunchpadChatMessage msg,
  ) {
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: palette.isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8E8E8),
            border: Border.all(color: palette.accentLime, width: 1.2),
            boxShadow: AppColors.brutalistShadow(color: palette.shadowColor, offset: 2.0),
          ),
          child: Text(
            msg.text,
            style: GoogleFonts.spaceMono(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
        ),
      );
    }

    // Domain Rejection / Access Denied / Error Bubble
    if (msg.isError) {
      final String badgeText = msg.text.contains('▲ ACCESS DENIED')
          ? 'AI CFO // ACCESS DENIED'
          : (msg.text.contains('unauthorized domain')
              ? 'AI CFO // DOMAIN VIOLATION'
              : 'AI CFO // SYSTEM FAULT');

      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16, right: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    color: const Color(0xFFFF3366),
                    child: Text(
                      badgeText,
                      style: GoogleFonts.spaceMono(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: AppColors.pureWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('HH:mm').format(msg.timestamp),
                    style: GoogleFonts.spaceMono(fontSize: 8, color: palette.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.isDark ? const Color(0xFF1F080C) : const Color(0xFFFFEEEE),
                  border: Border.all(color: const Color(0xFFFF3366), width: 1.5),
                  boxShadow: AppColors.brutalistShadow(
                    color: const Color(0xFFFF3366).withOpacity(0.35),
                    offset: 3.0,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF3366), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        msg.text,
                        style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFF3366),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // AI Message (Conversational Interrogation or Finalized BOM Lock)
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  color: palette.accentLime,
                  child: Text(
                    'AI CFO',
                    style: GoogleFonts.spaceMono(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: palette.isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormat('HH:mm').format(msg.timestamp),
                  style: GoogleFonts.spaceMono(fontSize: 8, color: palette.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceCard,
                border: Border.all(
                  color: msg.isLocked ? palette.accentLime : palette.borderColor,
                  width: msg.isLocked ? 1.8 : 1.0,
                ),
                boxShadow: AppColors.brutalistShadow(
                  color: msg.isLocked ? palette.accentLime.withOpacity(0.3) : palette.shadowColor,
                  offset: 3.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: GoogleFonts.spaceMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: palette.textPrimary,
                      height: 1.4,
                    ),
                  ),

                  // If Target is locked, render itemized BOM card and activate button
                  if (msg.isLocked && msg.finalizedTarget != null) ...[
                    const SizedBox(height: 14),
                    _buildLockedTargetPreview(context, palette, msg.finalizedTarget!, currencyFormatter),
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: '⚡ ACTIVATE & OVERWRITE LAUNCHPAD VAULT →',
                      variant: BrutalistButtonVariant.neonPrimary,
                      onPressed: () => _handleActivateTarget(state),
                      height: 48,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedTargetPreview(
    BuildContext context,
    AppPalette palette,
    FinancialTarget target,
    NumberFormat formatter,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.isDark ? const Color(0xFF0F0F0F) : const Color(0xFFF3F3F3),
        border: Border.all(color: palette.borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  target.title,
                  style: GoogleFonts.spaceMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: palette.accentLime,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                formatter.format(target.targetPriceCeiling),
                style: GoogleFonts.spaceMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'ROADMAP: ${target.timelineRoadmap}',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 8),
          ...target.items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '• ${item.itemName} (${item.recommendedPlatform ?? "Partner"})',
                      style: GoogleFonts.spaceMono(fontSize: 10, color: palette.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatter.format(item.estimatedCost),
                    style: GoogleFonts.spaceMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(AppPalette palette) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surfaceCard,
          border: Border.all(color: palette.borderColor, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: palette.accentLime,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'AI CFO is formulating questions & 2026 pricing...',
              style: GoogleFonts.spaceMono(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInputBar(BuildContext context, AppPalette palette) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        border: Border(top: BorderSide(color: palette.borderColor, width: 1.0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: palette.isDark ? const Color(0xFF141414) : const Color(0xFFEBEBEB),
                border: Border.all(
                  color: _inputFocus.hasFocus ? palette.accentLime : palette.borderColor,
                  width: 1.0,
                ),
              ),
              child: TextField(
                controller: _textController,
                focusNode: _inputFocus,
                textInputAction: TextInputAction.send,
                onSubmitted: (val) => _handleSendMessage(val),
                style: GoogleFonts.spaceMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
                cursorColor: palette.accentLime,
                decoration: InputDecoration(
                  hintText: 'Answer questions, state location or goal...',
                  hintStyle: GoogleFonts.spaceMono(
                    fontSize: 11,
                    color: palette.textSecondary.withOpacity(0.7),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _isAITyping ? null : () => _handleSendMessage(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: palette.accentLime,
                border: Border.all(color: palette.borderColor, width: 1.2),
                boxShadow: AppColors.brutalistShadow(color: palette.shadowColor, offset: 2.0),
              ),
              child: Center(
                child: Icon(
                  Icons.arrow_upward,
                  size: 20,
                  color: palette.isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
