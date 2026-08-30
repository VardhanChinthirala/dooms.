import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brutalist_button.dart';
import '../../core/widgets/brutalist_theme_toggle.dart';
import '../../models/financial_target.dart';
import '../../services/gemini_ai_service.dart';
import '../../state/dooms_app_state.dart';
import 'widgets/chat_input_bar.dart';

/// Screen 3: The 'CHIEF' Open Financial Chatbot & Autonomous AI CFO Terminal
/// 
/// Re-architected into a live open conversational chat viewport:
/// 💬 Live scrolling ListView of multi-turn conversational message bubbles.
/// ⌨️ Pinned bottom BrutalistTextField input bar for arbitrary financial & venture queries.
/// 🚀 Automated "YES, DEPLOY" roadmap synthesis trigger deploying directly to Screen 4 (LOCK).
class AutonomyHubScreen extends StatefulWidget {
  const AutonomyHubScreen({super.key});

  @override
  State<AutonomyHubScreen> createState() => _AutonomyHubScreenState();
}

class _AutonomyHubScreenState extends State<AutonomyHubScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  LaunchpadChatSession? _chatSession;
  bool _isAITyping = false;
  bool _isHydrating = true;

  final List<Map<String, String>> _quickStarters = [
    {
      'label': '📈 INCREASE MY INCOME',
      'query': 'How can I increase my monthly income with high-ticket services?',
    },
    {
      'label': '🛡️ 6-MONTH RUNWAY',
      'query': 'How do I save more money and build a 6-month safety runway?',
    },
    {
      'label': '🚗 FLIP USED CARS',
      'query': 'I want to flip cars in Pune. What is the CapEx and margin structure?',
    },
    {
      'label': '☕ ARTISANAL CAFE',
      'query': 'I want to open an artisanal coffee shop in Indiranagar Bangalore.',
    },
    {
      'label': '⚡ RETIRE EARLY (FIRE)',
      'query': 'I want to retire fast with a deterministic FIRE roadmap.',
    },
    {
      'label': '🤖 AI Micro-SaaS',
      'query': 'I want to launch an AI Micro-SaaS with Claude API & GPU compute.',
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

      // Hydrate stateful session history
      await _chatSession!.hydrateSessionHistory();

      if (mounted) {
        setState(() {
          _isHydrating = false;
        });
        _scrollToBottom();
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSendMessage([String? queryOverride]) async {
    final text = (queryOverride ?? _inputController.text).trim();
    if (text.isEmpty || _isAITyping || _chatSession == null) return;

    _inputController.clear();
    HapticFeedback.lightImpact();

    setState(() {
      _isAITyping = true;
    });
    _scrollToBottom();

    try {
      final response = await _chatSession!.sendMessage(text);
      if (mounted) {
        final state = Provider.of<DoomsAppState>(context, listen: false);
        if (response.isLocked && response.finalizedTarget != null) {
          // Synchronize newly synthesized target directly into app state
          await state.addSynthesizedTarget(response.finalizedTarget!);
        }

        setState(() {
          _isAITyping = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAITyping = false;
        });
      }
    }
  }

  Future<void> _handleDeployRoadmap() async {
    HapticFeedback.heavyImpact();
    await _handleSendMessage('BUILD ROADMAP');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();
    final palette = AppColors.of(context);
    final isDark = palette.isDark;
    final messages = _chatSession?.messages ?? [];

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // ===============================================================
            // CHIEF Terminal Header Bar
            // ===============================================================
            _buildTerminalHeader(context, palette, isDark),

            // ===============================================================
            // Live Scrolling Message Viewport
            // ===============================================================
            Expanded(
              child: _isHydrating
                  ? Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: palette.accentLime,
                      ),
                    )
                  : (messages.isEmpty
                      ? _buildEmptyStateStarters(context, palette, isDark)
                      : _buildChatListView(context, palette, state, messages)),
            ),

            // ===============================================================
            // Pinned Bottom Interactive Brutalist Input Bar
            // ===============================================================
            _buildPinnedBottomInputBar(context, palette, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTerminalHeader(BuildContext context, AppPalette palette, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: palette.surfaceGlass,
        border: Border(bottom: BorderSide(color: palette.border, width: 1.0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: isDark ? AppColors.neonLime : AppColors.inkBlack,
                child: Text(
                  'CHIEF',
                  style: AppTypography.brutalistAction.copyWith(
                    fontSize: 11,
                    color: isDark ? AppColors.pitchBlack : AppColors.pureWhite,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'CHIEF // OPEN FINANCIAL TERMINAL',
                style: AppTypography.titleMediumOf(context).copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.surfaceHighlight,
                  border: Border.all(color: palette.borderSubtle, width: 1.0),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.neonLime,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'ONLINE',
                      style: GoogleFonts.spaceMono(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const BrutalistThemeIconButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateStarters(BuildContext context, AppPalette palette, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            'CHIEF // AUTONOMOUS AI CFO',
            style: GoogleFonts.spaceMono(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: isDark ? AppColors.neonLime : AppColors.electricViolet,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ask any abstract financial, venture, or wealth query. CHIEF delivers 2026 Indian economic strategies and deploys live roadmaps directly into your LOCK vault.',
            style: AppTypography.monoSmallOf(context).copyWith(
              fontSize: 11,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'INTERACTIVE CONVERSATION STARTERS:',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: palette.accentLime,
            ),
          ),
          const SizedBox(height: 12),
          ..._quickStarters.map((starter) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => _handleSendMessage(starter['query']!),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.surfaceGlass,
                    border: Border.all(color: palette.border, width: 1.2),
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
                              starter['label']!,
                              style: GoogleFonts.spaceMono(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              starter['query']!,
                              style: GoogleFonts.spaceMono(
                                fontSize: 9.5,
                                color: palette.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 14, color: palette.accentLime),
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

  Widget _buildChatListView(
    BuildContext context,
    AppPalette palette,
    DoomsAppState state,
    List<LaunchpadChatMessage> messages,
  ) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: messages.length + (_isAITyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && _isAITyping) {
          return _buildTypingIndicator(palette);
        }

        final msg = messages[index];
        return _buildChatBubble(context, palette, state, msg);
      },
    );
  }

  Widget _buildChatBubble(
    BuildContext context,
    AppPalette palette,
    DoomsAppState state,
    LaunchpadChatMessage msg,
  ) {
    final isDark = palette.isDark;

    // User Bubble (Right Aligned)
    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
            border: Border.all(
              color: isDark ? AppColors.neonLime : AppColors.charcoalDark,
              width: 1.2,
            ),
            boxShadow: AppColors.brutalistShadow(
              color: isDark ? Colors.black : const Color(0x33000000),
              offset: 2.0,
            ),
          ),
          child: Text(
            msg.text,
            style: GoogleFonts.spaceMono(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.pureWhite : const Color(0xFF111111),
            ),
          ),
        ),
      );
    }

    // Error / Domain Rejection Bubble
    if (msg.isError) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16, right: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                color: const Color(0xFFFF3366),
                child: Text(
                  'CHIEF // DOMAIN VIOLATION',
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: AppColors.pureWhite,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1F080C) : const Color(0xFFFFEEEE),
                  border: Border.all(color: const Color(0xFFFF3366), width: 1.5),
                  boxShadow: AppColors.brutalistShadow(
                    color: const Color(0xFFFF3366).withOpacity(0.3),
                    offset: 2.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF3366), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        msg.text,
                        style: GoogleFonts.spaceMono(
                          fontSize: 10.5,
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

    // AI CFO Bubble (Left Aligned)
    final bool hasRoadmapOffer = msg.text.contains('Would you like me to synthesize this strategy into an active roadmap for your LOCK screen?');
    final bool isRoadmapDeployed = msg.text.contains('DEPLOYING ROADMAP TO LOCK VAULT NOW') || msg.isLocked;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  color: isRoadmapDeployed
                      ? AppColors.neonLime
                      : (isDark ? AppColors.pureWhite : AppColors.inkBlack),
                  child: Text(
                    isRoadmapDeployed ? 'ROADMAP DEPLOYED' : 'CHIEF CFO',
                    style: GoogleFonts.spaceMono(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: isRoadmapDeployed
                          ? AppColors.pitchBlack
                          : (isDark ? AppColors.pitchBlack : AppColors.pureWhite),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  DateFormat('HH:mm').format(msg.timestamp),
                  style: GoogleFonts.spaceMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.subtleGray : const Color(0xFF666666),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                // Absolute Pure White (#FFFFFF) in Light Mode, Glass Surface in Dark Mode
                color: isDark ? AppColors.glassSurface : AppColors.pureWhite,
                border: Border.all(
                  color: isRoadmapDeployed
                      ? (isDark ? AppColors.neonLime : AppColors.electricViolet)
                      : (isDark ? AppColors.glassBorder : AppColors.charcoalDark),
                  width: isRoadmapDeployed ? 1.8 : 1.2,
                ),
                boxShadow: AppColors.brutalistShadow(
                  color: isRoadmapDeployed
                      ? (isDark ? AppColors.neonLime.withOpacity(0.3) : AppColors.electricViolet.withOpacity(0.2))
                      : (isDark ? Colors.black : const Color(0x33000000)),
                  offset: 3.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // High-Contrast Custom Markdown Body Rendering
                  _buildFormattedMarkdownText(context, msg.text, palette, isDark),

                  // Interactive Roadmap Deployment Confirmation Card
                  if (isRoadmapDeployed && msg.finalizedTarget != null) ...[
                    const SizedBox(height: 14),
                    _buildDeployedTargetCard(context, palette, msg.finalizedTarget!, currencyFormatter),
                  ],

                  // Interactive "YES, DEPLOY" Button Trigger
                  if (hasRoadmapOffer && !_isAITyping) ...[
                    const SizedBox(height: 14),
                    BrutalistButton(
                      label: '⚡ YES, DEPLOY ROADMAP TO LOCK SCREEN →',
                      variant: isDark ? BrutalistButtonVariant.neonPrimary : BrutalistButtonVariant.electricViolet,
                      height: 46,
                      onPressed: () => _handleDeployRoadmap(),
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

  /// High-Fidelity Custom Markdown Renderer for AAA-grade light/dark contrast
  Widget _buildFormattedMarkdownText(
    BuildContext context,
    String text,
    AppPalette palette,
    bool isDark,
  ) {
    final lines = text.split('\n');
    final List<Widget> lineWidgets = [];

    final Color bodyColor = isDark ? AppColors.pureWhite : const Color(0xFF111111);
    final Color boldColor = isDark ? AppColors.pureWhite : const Color(0xFF000000);
    final Color bulletColor = isDark ? AppColors.neonLime : AppColors.electricViolet;

    for (int i = 0; i < lines.length; i++) {
      final rawLine = lines[i];
      final trimmed = rawLine.trim();

      if (trimmed.isEmpty) {
        lineWidgets.add(const SizedBox(height: 6));
        continue;
      }

      // Check if line is an itemized bullet
      final bool isBullet = trimmed.startsWith('* ') || trimmed.startsWith('- ') || trimmed.startsWith('• ');
      final String lineText = isBullet ? trimmed.substring(2).trim() : rawLine;

      final spans = _parseInlineMarkdownSpans(
        lineText,
        defaultColor: bodyColor,
        boldColor: boldColor,
        fontSize: 11.5,
      );

      if (isBullet) {
        lineWidgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '▪ ',
                  style: GoogleFonts.spaceMono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: bulletColor,
                  ),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: spans),
                    style: GoogleFonts.spaceMono(
                      fontSize: 11.5,
                      height: 1.45,
                      color: bodyColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        lineWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text.rich(
              TextSpan(children: spans),
              style: GoogleFonts.spaceMono(
                fontSize: 11.5,
                height: 1.45,
                color: bodyColor,
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: lineWidgets,
    );
  }

  /// Parses inline **bold tokens** into bold Pure Black (#000000) / Pure White TextSpans
  List<InlineSpan> _parseInlineMarkdownSpans(
    String text, {
    required Color defaultColor,
    required Color boldColor,
    double fontSize = 11.5,
  }) {
    final List<InlineSpan> spans = [];
    final RegExp boldRegex = RegExp(r'\*\*(.*?)\*\*');
    int currentIndex = 0;

    for (final match in boldRegex.allMatches(text)) {
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: text.substring(currentIndex, match.start),
            style: GoogleFonts.spaceMono(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: defaultColor,
            ),
          ),
        );
      }

      final boldText = match.group(1) ?? '';
      spans.add(
        TextSpan(
          text: boldText,
          style: GoogleFonts.spaceMono(
            fontSize: fontSize,
            fontWeight: FontWeight.w900, // Ultra-heavy pure bold
            color: boldColor,
          ),
        ),
      );

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(currentIndex),
          style: GoogleFonts.spaceMono(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: defaultColor,
          ),
        ),
      );
    }

    return spans;
  }

  Widget _buildDeployedTargetCard(
    BuildContext context,
    AppPalette palette,
    FinancialTarget target,
    NumberFormat formatter,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.isDark ? const Color(0xFF0E1A0E) : const Color(0xFFEAF5EA),
        border: Border.all(color: AppColors.neonLime, width: 1.2),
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
                    color: palette.isDark ? AppColors.neonLime : AppColors.inkBlack,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                formatter.format(target.targetPriceCeiling),
                style: GoogleFonts.spaceMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: palette.isDark ? AppColors.pureWhite : AppColors.inkBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'ROADMAP: ${target.timelineRoadmap}',
            style: GoogleFonts.spaceMono(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '✓ ${target.items.length} items provisioned into LOCK screen strategic milestones.',
            style: GoogleFonts.spaceMono(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: palette.accentLime,
            ),
          ),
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
          color: palette.surfaceGlass,
          border: Border.all(color: palette.border, width: 1.0),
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
              'CHIEF is formulating financial strategy & 2026 pricing...',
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

  Widget _buildPinnedBottomInputBar(BuildContext context, AppPalette palette, bool isDark) {
    return ChatInputBar(
      controller: _inputController,
      focusNode: _focusNode,
      isAITyping: _isAITyping,
      palette: palette,
      isDark: isDark,
      onSubmitted: (val) => _handleSendMessage(val),
      onSend: () => _handleSendMessage(),
    );
  }
}
