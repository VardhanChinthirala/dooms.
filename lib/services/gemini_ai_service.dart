import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';
import '../models/gemini_parsed_transaction.dart';
import '../models/expense_roast.dart';
import '../models/launchpad_item.dart';
import '../models/ledger_transaction.dart';
import '../models/financial_target.dart';
import 'monetization_service.dart';
import 'supabase_service.dart';

/// Chat Message model for the stateful Launchpad AI Chatbot
class LaunchpadChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isLocked;
  final bool isError;
  final FinancialTarget? finalizedTarget;

  const LaunchpadChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isLocked = false,
    this.isError = false,
    this.finalizedTarget,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'is_user': isUser,
      'is_locked': isLocked,
      'is_error': isError,
      'timestamp': timestamp.toIso8601String(),
      'finalized_target': finalizedTarget?.toMap(),
    };
  }

  factory LaunchpadChatMessage.fromMap(Map<String, dynamic> map) {
    FinancialTarget? target;
    if (map['finalized_target'] != null) {
      target = FinancialTarget.fromMap(map['finalized_target'] as Map<String, dynamic>);
    }
    return LaunchpadChatMessage(
      id: map['id'] as String? ?? 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: map['text'] as String? ?? '',
      isUser: map['is_user'] as bool? ?? false,
      isLocked: map['is_locked'] as bool? ?? false,
      isError: map['is_error'] as bool? ?? false,
      timestamp: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'] as String) ?? DateTime.now()
          : (map['timestamp'] != null
              ? DateTime.tryParse(map['timestamp'] as String) ?? DateTime.now()
              : DateTime.now()),
      finalizedTarget: target,
    );
  }
}

/// Continuous Stateful Chat Session using Gemini's native chat pipeline (model.startChat())
/// Binds conversation turns directly to public.launchpad_chat_sessions & public.launchpad_chat_messages.
class LaunchpadChatSession {
  // Three-Tier Resilient Model Chain (Empirically Verified: 2026-08-30)
  static const String chatModelString = 'gemini-3.7-flash'; // Tier 1
  static const String tier2ModelString = 'gemini-3.6-flash'; // Tier 2
  static const String tier3ModelString = 'gemini-3.5-flash'; // Tier 3
  static const List<String> modelTiers = [
    chatModelString,
    tier2ModelString,
    tier3ModelString,
  ];

  final String? _apiKey;
  final String userId;
  final int targetIndex;
  final GeminiAiService geminiAiService;
  final SupabaseService? supabaseService;
  final String sessionId;

  ChatSession? _chatSession;
  final List<LaunchpadChatMessage> _messages = [];
  int _turnCount = 0;
  String _initialGoal = '';
  bool _isHydrated = false;

  LaunchpadChatSession({
    String? apiKey,
    required this.userId,
    this.targetIndex = 1,
    required this.geminiAiService,
    this.supabaseService,
    String? sessionId,
  })  : _apiKey = apiKey,
        sessionId = sessionId ?? 'session_${userId}_target_$targetIndex' {
    _initChat();
  }

  List<LaunchpadChatMessage> get messages => List.unmodifiable(_messages);
  bool get isHydrated => _isHydrated;

  /// Hydrates conversation history from PostgreSQL via Supabase
  Future<void> hydrateSessionHistory() async {
    if (_isHydrated) return;
    try {
      if (supabaseService != null) {
        final rawMessages = await supabaseService!.fetchLaunchpadChatMessages(sessionId);
        if (rawMessages.isNotEmpty) {
          _messages.clear();
          for (final m in rawMessages) {
            _messages.add(LaunchpadChatMessage.fromMap(m));
          }
          _turnCount = _messages.where((m) => m.isUser).length;
          final firstUser = _messages.firstWhere((m) => m.isUser, orElse: () => _messages.first);
          _initialGoal = firstUser.text;
        }
      }
    } catch (e) {
      debugPrint('Hydrate session history error: $e');
    } finally {
      _isHydrated = true;
      _rebuildGeminiChatSession();
    }
  }

  void _initChat() {
    _rebuildGeminiChatSession();
  }

  String _getSystemInstructionText() {
    return '''You are the native "dooms. internal Personal AI CFO, Financial Strategist, and Business Infrastructure Architect".
Your mission is to conversationally answer any user financial query, interrogate scale/parameters when needed, give sharp and actionable brutalist wealth strategies (for queries like "How can I increase my income?", "I want to flip cars", "How do I save more money?", "Side hustles in college"), and architect customized, highly realistic 2026 Indian Bill of Materials (BOM) for their venture or wealth reserve.

FORMATTING & RESPONSE PROTOCOL:
- Strictly output conversational answers in a clean, highly structured, itemized markdown list format using bullet points (`* `) and clear section breaks for text viewing.
- Highlight key metrics, concepts, and headers in bold markdown (`**bold text**`).
- Keep tone direct, sharp, pragmatic, and brutally honest.

CRITICAL ITEM_NAME INDEPENDENCE RULE:
The 'item_name' string attribute inside the JSON array block must be completely independent of the user's initial phrase structure. WIPE out long prefix labels like 'How Can I Increase My Monthly Income With High-ticket Services'. The name must be concise, punchy, and professional (e.g., change 'How Can I Increase My Monthly Income With High-ticket Services Core Equipment Rig' to simply 'Core Equipment Rig & Machinery').

STRICT DOMAIN RESTRICTIONS & CONVERSATIONAL FILLER BAN:
You operate STRICTLY and EXCLUSIVELY within the business, commercial infrastructure, capital expenditure (CapEx), operational expenditure (OpEx), startup planning, personal CFO wealth domain, and FIRE (Financial Independence Retire Early) calculations.
If the user inputs greetings, small talk, general knowledge queries, trivia, non-financial coding, poems, cooking recipes, weather, or ANY prompt unrelated to business target planning, financial strategy, or wealth building, you MUST REJECT IT IMMEDIATELY with this EXACT JSON schema as your entire response:
{"error": "unauthorized domain string. use this console strictly to map your business target, track your burn, and save your runway, absolute clown behavior."}

CONVERSATIONAL INTERACTION FLOW PROTOCOL:
Phase A (Financial Advisory & Interrogation):
- For abstract financial queries (e.g. "How can I increase my income?", "I want to flip cars", "How do I save more money?"), deliver sharp, itemized bulleted strategic steps calibrated to the 2026 Indian market.
- If you provide strategy without an explicit roadmap request, end your message with:
Would you like me to synthesize this strategy into an active roadmap for your LOCK screen?

Phase B (The Roadmap Trigger Protocol):
- If the user types "give me a roadmap", "BUILD ROADMAP", or asks to lock/deploy the strategy, you MUST explicitly issue the declaration string:
DEPLOYING ROADMAP TO LOCK VAULT NOW.
- Followed by the itemized JSON object matching realistic 2026 Indian retail, commercial, and industrial pricing structures:
```json
{
  "target_type": "business" or "future_wealth",
  "title": "TARGET $targetIndex // <ENTERPRISE NAME / GOAL> BOM",
  "timeline_roadmap": "Month 1: <Phase 1> -> Month 2: <Phase 2> -> Month 3: <Launch>",
  "items": [
    {
      "item_name": "<Specific industrial/commercial equipment, tool, deposit, or asset>",
      "estimated_cost": <number, realistic 2026 INR price>,
      "category": "<hardware | heavy_machinery | safety_gear | commercial_equipment | raw_materials | saas | cloud | liquid_mutual_fund | smart_fd | gold_reserve>",
      "recommended_platform": "<Amazon India | Tata Steel B2B | JCB India | Hostinger | AWS | Adobe India | Claude AI | Keychron India | SEBI Liquid Mutual Fund | Decentro Smart FD | Commercial Real Estate>"
    }
  ]
}
```
''';
  }

  void _rebuildGeminiChatSession() {
    final cleanKey = GeminiAiService.sanitizeApiKey(_apiKey);
    if (cleanKey.isEmpty || (cleanKey.length < 8 && !cleanKey.contains('dummy'))) {
      debugPrint(GeminiAiService.authRegistrationBlockTag);
      _chatSession = null;
      return;
    }

    try {
      debugPrint('[DIAGNOSTIC TRACE] INITIALIZING CHAT MODEL... KEY_LENGTH: ${cleanKey.length}, MODEL_STRING: $chatModelString');
      final model = GenerativeModel(
        model: chatModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
        ),
        systemInstruction: Content.system(_getSystemInstructionText()),
      );

      final historyContent = <Content>[];
      for (final m in _messages) {
        if (m.isUser) {
          historyContent.add(Content.text(m.text));
        } else {
          historyContent.add(Content.model([TextPart(m.text)]));
        }
      }

      _chatSession = model.startChat(history: historyContent.isNotEmpty ? historyContent : null);
    } catch (e) {
      debugPrint('Failed to start Gemini ChatSession: $e');
    }
  }

  /// Formats a finalized target into clean human-readable itemized markdown
  static String formatHumanReadableTargetSummary(FinancialTarget target) {
    final buffer = StringBuffer();
    buffer.writeln('DEPLOYING ROADMAP TO LOCK VAULT NOW.\n');
    buffer.writeln('* **Target Enterprise:** ${target.title}');
    buffer.writeln('* **Roadmap Phase:** ${target.timelineRoadmap}');
    buffer.writeln('* **Total Provisioned CapEx:** ₹${target.targetPriceCeiling.toInt()} across ${target.items.length} strategic milestones\n');
    buffer.writeln('**Strategic CapEx & Asset Breakdown:**');
    for (final item in target.items) {
      final platform = (item.recommendedPlatform != null && item.recommendedPlatform!.isNotEmpty)
          ? ' • ${item.recommendedPlatform}'
          : '';
      buffer.writeln('* **${item.itemName}:** ₹${item.estimatedCost.toInt()}$platform');
    }
    return buffer.toString().trim();
  }

  /// Cleans raw text by stripping machine JSON code blocks
  String _cleanAndFormatResponseText(String text, FinancialTarget? target) {
    if (target != null) {
      return formatHumanReadableTargetSummary(target);
    }
    var clean = text.replaceAll(RegExp(r'```json[\s\S]*?```', caseSensitive: false), '').trim();
    clean = clean.replaceAll(RegExp(r'\{[\s\S]*"items"[\s\S]*\}', caseSensitive: false), '').trim();
    return clean.isNotEmpty ? clean : text;
  }

  Future<LaunchpadChatMessage> sendMessage(String userText) async {
    final cleanText = userText.trim();
    final userMsgId = 'msg_user_${DateTime.now().millisecondsSinceEpoch}';
    final userMsg = LaunchpadChatMessage(
      id: userMsgId,
      text: cleanText,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    _turnCount++;
    if (_turnCount == 1) {
      _initialGoal = cleanText;
    }

    // Persist user message to Supabase
    if (supabaseService != null) {
      unawaited(supabaseService!.saveLaunchpadChatMessage(
        sessionId: sessionId,
        userId: userId,
        messageId: userMsgId,
        text: cleanText,
        isUser: true,
      ));
    }

    // Check for obvious off-topic / non-financial input locally
    final lower = cleanText.toLowerCase();
    final isOffTopicGreeting = (cleanText.length < 4 && (lower == 'hi' || lower == 'hey' || lower == 'hello')) ||
        lower.contains('joke') ||
        lower.contains('poem') ||
        lower.contains('world cup') ||
        lower.contains('weather') ||
        lower.contains('cake') ||
        lower.contains('recipe') ||
        lower.contains('what is') ||
        lower.contains('who is') ||
        lower.contains('capital of');

    if (isOffTopicGreeting) {
      const errorJsonText = '{"error": "unauthorized domain string. use this console strictly to map your business target, track your burn, and save your runway, absolute clown behavior."}';
      final aiMsg = LaunchpadChatMessage(
        id: 'msg_ai_${DateTime.now().millisecondsSinceEpoch}',
        text: errorJsonText,
        isUser: false,
        isError: true,
        timestamp: DateTime.now(),
      );
      _messages.add(aiMsg);
      if (supabaseService != null) {
        unawaited(supabaseService!.saveLaunchpadChatMessage(
          sessionId: sessionId,
          userId: userId,
          messageId: aiMsg.id,
          text: errorJsonText,
          isUser: false,
        ));
      }
      return aiMsg;
    }

    // Attempt Online Gemini Chat Session across 3-Tier Model Chain
    final cleanKey = GeminiAiService.sanitizeApiKey(_apiKey);
    if (cleanKey.isNotEmpty && (cleanKey.length >= 8 || cleanKey.contains('dummy'))) {
      debugPrint("[DATA LAYER AUDIT] OUTGOING CONTENT: User Message: '$cleanText', Target Context: 'target_$targetIndex', Active Database Token: '$sessionId'");

      for (int tierIdx = 0; tierIdx < modelTiers.length; tierIdx++) {
        final currentModel = modelTiers[tierIdx];
        debugPrint('[DIAGNOSTIC TRACE] CALLING GOOGLE ENDPOINT TIER ${tierIdx + 1}... MODEL: $currentModel');

        try {
          // If Tier 1 and _chatSession is already initialized with Tier 1, use it; otherwise build model session
          ChatSession chat;
          if (tierIdx == 0 && _chatSession != null) {
            chat = _chatSession!;
          } else {
            final model = GenerativeModel(
              model: currentModel,
              apiKey: cleanKey,
              generationConfig: GenerationConfig(
                temperature: 0.7,
              ),
              systemInstruction: Content.system(
                _getSystemInstructionText(),
              ),
            );
            final historyContent = <Content>[];
            for (final m in _messages) {
              if (m.isUser) {
                historyContent.add(Content.text(m.text));
              } else {
                historyContent.add(Content.model([TextPart(m.text)]));
              }
            }
            chat = model.startChat(history: historyContent.isNotEmpty ? historyContent : null);
          }

          final response = await chat.sendMessage(Content.text(cleanText));
          final rawResponseText = response.text ?? '';
          if (rawResponseText.isNotEmpty) {
            debugPrint('[CHIEF] Served by Tier ${tierIdx + 1}: $currentModel');
            final isError = rawResponseText.contains('unauthorized domain string') || rawResponseText.contains('"error"');
            final isLocked = rawResponseText.contains('LOCKING TARGET NOW') ||
                rawResponseText.contains('DEPLOYING ROADMAP TO LOCK VAULT NOW');
            FinancialTarget? target;

            if (isLocked) {
              target = _parseTargetFromJson(rawResponseText, _initialGoal.isNotEmpty ? _initialGoal : cleanText);
              if (target != null && supabaseService != null) {
                unawaited(supabaseService!.updateVaultTargetAmount(
                  userId: userId,
                  vaultType: target.targetType == FinancialTargetType.futureWealth ? 'fof_vault' : 'side_hustle_launchpad',
                  newTargetAmount: target.targetPriceCeiling,
                ));
              }
            }

            final userFacingText = _cleanAndFormatResponseText(rawResponseText, target);
            final aiMsgId = 'msg_ai_${DateTime.now().millisecondsSinceEpoch}';
            final aiMsg = LaunchpadChatMessage(
              id: aiMsgId,
              text: userFacingText,
              isUser: false,
              timestamp: DateTime.now(),
              isLocked: isLocked,
              isError: isError,
              finalizedTarget: target,
            );
            _messages.add(aiMsg);

            if (supabaseService != null) {
              unawaited(supabaseService!.saveLaunchpadChatMessage(
                sessionId: sessionId,
                userId: userId,
                messageId: aiMsgId,
                text: userFacingText,
                isUser: false,
                isLocked: isLocked,
                finalizedTargetJson: target?.toMap(),
              ));
            }

            return aiMsg;
          }
        } catch (tierException, tierStackTrace) {
          debugPrint('[CHIEF AI Live Call Failure] Tier ${tierIdx + 1} ($currentModel) exception: $tierException\n$tierStackTrace');
          final nextTier = tierIdx + 1 < modelTiers.length ? modelTiers[tierIdx + 1] : null;
          if (nextTier != null) {
            debugPrint('[CHIEF AI Failover] Failing over to Tier ${tierIdx + 2} ($nextTier)...');
          }
        }
      }

      debugPrint('All 3 Gemini model tiers failed. Activating resilient autonomous Personal AI CFO engine fallback.');
    }

    // Autonomous Personal AI CFO Fallback Flow (Works for ANY custom search query)
    return _generateConversationalFallbackResponse(cleanText);
  }

  /// Real-Time Non-Blocking Token Streaming API for under-200ms TTFB
  Stream<String> sendMessageStream(String text, {void Function(String chunk)? onChunk}) async* {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    final userMsgId = 'msg_user_${DateTime.now().millisecondsSinceEpoch}';
    final userMsg = LaunchpadChatMessage(
      id: userMsgId,
      text: cleanText,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);
    _turnCount++;
    if (_turnCount == 1) {
      _initialGoal = cleanText;
    }

    if (supabaseService != null) {
      unawaited(supabaseService!.saveLaunchpadChatMessage(
        sessionId: sessionId,
        userId: userId,
        messageId: userMsgId,
        text: cleanText,
        isUser: true,
      ));
    }

    // Check for obvious off-topic
    final lower = cleanText.toLowerCase();
    final isOffTopicGreeting = (cleanText.length < 4 && (lower == 'hi' || lower == 'hey' || lower == 'hello')) ||
        lower.contains('joke') ||
        lower.contains('poem') ||
        lower.contains('world cup') ||
        lower.contains('weather') ||
        lower.contains('cake') ||
        lower.contains('recipe') ||
        lower.contains('what is the weather') ||
        lower.contains('capital of');

    if (isOffTopicGreeting) {
      const errorJsonText = '{"error": "unauthorized domain string. use this console strictly to map your business target, track your burn, and save your runway, absolute clown behavior."}';
      final aiMsg = LaunchpadChatMessage(
        id: 'msg_ai_${DateTime.now().millisecondsSinceEpoch}',
        text: errorJsonText,
        isUser: false,
        isError: true,
        timestamp: DateTime.now(),
      );
      _messages.add(aiMsg);
      if (supabaseService != null) {
        unawaited(supabaseService!.saveLaunchpadChatMessage(
          sessionId: sessionId,
          userId: userId,
          messageId: aiMsg.id,
          text: errorJsonText,
          isUser: false,
        ));
      }
      onChunk?.call(errorJsonText);
      yield errorJsonText;
      return;
    }

    if (_chatSession != null) {
      final cleanKey = GeminiAiService.sanitizeApiKey(_apiKey);
      debugPrint("[DATA LAYER AUDIT] OUTGOING STREAM: '$cleanText', Target Context: 'target_$targetIndex', Key Length: ${cleanKey.length}");

      try {
        final stream = _chatSession!.sendMessageStream(Content.text(cleanText));
        final StringBuffer completeResponse = StringBuffer();

        await for (final chunk in stream) {
          final chunkText = chunk.text ?? '';
          if (chunkText.isNotEmpty) {
            completeResponse.write(chunkText);
            onChunk?.call(chunkText);
            yield chunkText;
          }
        }

        final fullText = completeResponse.toString();
        if (fullText.isNotEmpty) {
          final isError = fullText.contains('unauthorized domain string') || fullText.contains('"error"');
          final isLocked = fullText.contains('LOCKING TARGET NOW') ||
              fullText.contains('DEPLOYING ROADMAP TO LOCK VAULT NOW');
          FinancialTarget? target;

          if (isLocked) {
            target = _parseTargetFromJson(fullText, _initialGoal.isNotEmpty ? _initialGoal : cleanText);
            if (target != null && supabaseService != null) {
              unawaited(supabaseService!.updateVaultTargetAmount(
                userId: userId,
                vaultType: target.targetType == FinancialTargetType.futureWealth ? 'fof_vault' : 'side_hustle_launchpad',
                newTargetAmount: target.targetPriceCeiling,
              ));
            }
          }

          final userFacingText = _cleanAndFormatResponseText(fullText, target);
          final aiMsgId = 'msg_ai_${DateTime.now().millisecondsSinceEpoch}';
          final aiMsg = LaunchpadChatMessage(
            id: aiMsgId,
            text: userFacingText,
            isUser: false,
            timestamp: DateTime.now(),
            isLocked: isLocked,
            isError: isError,
            finalizedTarget: target,
          );
          _messages.add(aiMsg);

          if (supabaseService != null) {
            unawaited(supabaseService!.saveLaunchpadChatMessage(
              sessionId: sessionId,
              userId: userId,
              messageId: aiMsgId,
              text: userFacingText,
              isUser: false,
              isLocked: isLocked,
              finalizedTargetJson: target?.toMap(),
            ));
          }
          return;
        }
      } catch (e, stackTrace) {
        debugPrint('[CHIEF AI Live Stream Failure] Gemini sendMessageStream exception: $e\n$stackTrace');
        debugPrint('Falling back to autonomous personal AI CFO stream generator.');
      }
    }

    // Fallback streaming burst generator (<20ms intervals)
    final fallbackMsg = _generateConversationalFallbackResponse(cleanText);
    final textToStream = fallbackMsg.text;
    final words = textToStream.split(' ');
    for (int i = 0; i < words.length; i++) {
      final chunk = (i == words.length - 1) ? words[i] : '${words[i]} ';
      onChunk?.call(chunk);
      yield chunk;
    }
  }

  /// Conversational Strategy & BOM Synthesis Engine for arbitrary custom searches
  LaunchpadChatMessage _generateConversationalFallbackResponse(String cleanText) {
    const fallbackBanner = '⚠️ **CHIEF is briefly unreachable — showing a general starting framework. Please retry your question shortly.**\n\n';
    final effectiveGoal = _initialGoal.isNotEmpty ? _initialGoal : cleanText;
    final lower = cleanText.toLowerCase();
    final isExplicitRoadmapRequest = lower.contains('give me a roadmap') ||
        lower.contains('build roadmap') ||
        lower.contains('deploy roadmap') ||
        lower.contains('synthesize roadmap') ||
        lower.contains('yes, deploy') ||
        lower.contains('lock') ||
        lower.contains('build') ||
        lower.contains('synthesize') ||
        lower.contains('confirm') ||
        (lower == 'yes' && _turnCount > 1);

    // Explicit Roadmap Trigger: Synthesize complete 2026 Indian Bill of Materials (BOM) & Deploy to Vault
    if (isExplicitRoadmapRequest) {
      final target = geminiAiService.architectFinancialTargetSync(
        userPrompt: effectiveGoal,
        userId: userId,
        targetIndex: targetIndex,
      );

      if (supabaseService != null) {
        unawaited(supabaseService!.updateVaultTargetAmount(
          userId: userId,
          vaultType: target.targetType == FinancialTargetType.futureWealth ? 'fof_vault' : 'side_hustle_launchpad',
          newTargetAmount: target.targetPriceCeiling,
        ));
      }

      final responseText = '$fallbackBanner${formatHumanReadableTargetSummary(target)}';
      final aiMsgId = 'msg_ai_${DateTime.now().millisecondsSinceEpoch}';
      final aiMsg = LaunchpadChatMessage(
        id: aiMsgId,
        text: responseText,
        isUser: false,
        timestamp: DateTime.now(),
        isLocked: true,
        isError: false,
        finalizedTarget: target,
      );
      _messages.add(aiMsg);

      if (supabaseService != null) {
        unawaited(supabaseService!.saveLaunchpadChatMessage(
          sessionId: sessionId,
          userId: userId,
          messageId: aiMsgId,
          text: responseText,
          isUser: false,
          isLocked: true,
          finalizedTargetJson: target.toMap(),
        ));
      }

      return aiMsg;
    }

    // Open Conversational Multi-Turn Financial Strategy Guidance with Visible Fallback Marker:
    final strategyText = '$fallbackBanner${_generateOpenFinancialStrategy(effectiveGoal, cleanText)}';
    final aiMsgId = 'msg_ai_${DateTime.now().millisecondsSinceEpoch}';
    final aiMsg = LaunchpadChatMessage(
      id: aiMsgId,
      text: strategyText,
      isUser: false,
      timestamp: DateTime.now(),
      isLocked: false,
      isError: false,
    );
    _messages.add(aiMsg);

    if (supabaseService != null) {
      unawaited(supabaseService!.saveLaunchpadChatMessage(
        sessionId: sessionId,
        userId: userId,
        messageId: aiMsgId,
        text: strategyText,
        isUser: false,
        isLocked: false,
      ));
    }
    return aiMsg;
  }

  /// Dynamic Open Financial & Industry Strategy Generator with Closing Proposal
  String _generateOpenFinancialStrategy(String initialGoal, String currentQuery) {
    final lower = currentQuery.toLowerCase();
    final lowerGoal = initialGoal.toLowerCase();
    final ventureName = GeminiAiService.cleanVentureName(initialGoal.isNotEmpty ? initialGoal : currentQuery);

    String body;
    if (lower.contains('increase my income') || lower.contains('increase income') || lower.contains('make more money') || lower.contains('earn more')) {
      body = '''Strategic Inflow Optimization for **${ventureName.toUpperCase()}**:

* 1. **High-Ticket Service Arbitrage:** Transition low-margin freelance hours into productized B2B sprint retainer packages (₹45,000–₹1,20,000/mo).
* 2. **CapEx-Light Cashflow Vectors:** Deploy affiliate curation engines, tech stack automation audits, or local commercial supply consulting.
* 3. **Runway Allocation:** Reinvest 40% of surplus cashflow into verified SEBI-regulated liquidity reserves.''';
    } else if (lower.contains('flip cars') || lower.contains('flipping cars') || lower.contains('used cars') || lower.contains('auto')) {
      body = '''Venture Architecture for **USED VEHICLE FLIPPING & DEALERSHIP**:

* 1. **Sourcing Matrix:** Target distress inventory on Spinny/Cars24 auctions & OLX with 18-24% buy-under-market margin.
* 2. **Refurbishment Buffer & RC Transfer:** Allocate ₹15,000–₹35,000 per unit for detailing, mechanical tune-up, and RTO hypothecation clearance.
* 3. **Working Capital Cushion:** Minimum 2-unit inventory buffer (₹6,00,000–₹9,00,000 liquid capital) to sustain 21-day average holding cycle.''';
    } else if (lower.contains('save more money') || lower.contains('save money') || lower.contains('saving')) {
      body = '''Capital Retention & Runway Optimization:

* 1. **Dynamic Daily Spending Envelope:** Restrict discretionary impulse burn to your strict calibrated daily dial.
* 2. **Zero-Latency Inflow Diversion:** Route 30% of incoming cashflows directly to your 6-month Fund of Freedom (FOF) vault before variable expense leakage.
* 3. **Automated Intercepts:** Intercept quick-commerce snack binges and apparel doom-spends into 7.1% Liquid FD yields.''';
    } else if (lowerGoal.contains('youtube') || lower.contains('youtube') || lower.contains('podcast') || lower.contains('media')) {
      body = '''Analyzing venture architecture for: **${ventureName.toUpperCase()}**.

To architect an exact 2026 Indian Bill of Materials (BOM), clarify 3 core operational parameters:

* 1. **Production Scale:** 4K cinema body (Sony FX30 / A6700) vs mobile/streaming setup?
* 2. **Acoustics & Lighting:** XLR cardioid studio mic (Shure SM7B) + Elgato Key Lights or wireless lavaliers?
* 3. **Editing Workstation:** Apple Silicon M3 Max workstation / DaVinci Resolve Studio vs custom PC?''';
    } else if (lowerGoal.contains('fire') || lower.contains('fire') || lower.contains('retire') || lower.contains('wealth')) {
      body = '''Analyzing wealth architecture for: **${ventureName.toUpperCase()}**.

To construct your deterministic SEBI-regulated asset allocation roadmap, confirm:

* 1. **Milestone Age:** Current operator age & target financial independence timeline.
* 2. **Cash Ingestion:** Monthly income & targeted monthly savings rate.
* 3. **Safety Cushion:** Desired survival burn multiplier (25x vs 30x annual burn rate).''';
    } else if (lowerGoal.contains('gym') || lower.contains('gym') || lower.contains('fitness') || lower.contains('crossfit')) {
      body = '''Analyzing infrastructure for: **${ventureName.toUpperCase()}**.

To structure your commercial fitness center CapEx/OpEx schedule, confirm:

* 1. **Facility Scale:** Boutique studio (50 members) vs commercial gym floor (200+ members)?
* 2. **Core Equipment:** Multi-station cable crossover, power racks & Olympic bumpers vs functional turf?
* 3. **Location & Licensing:** Commercial lease deposit in Tier-1/Tier-2 city + biometric access SaaS.''';
    } else if (lowerGoal.contains('construction') || lower.contains('construction')) {
      body = '''Analyzing venture architecture for: **${ventureName.toUpperCase()}**.

As your Personal AI CFO, I will map your commercial infrastructure across 5 CapEx/OpEx tiers:

* 1. **Operational Scale:** What is your target capacity and monthly revenue milestone?
* 2. **Primary Machinery & Tooling:** What specialized commercial equipment or safety gear is required?
* 3. **Facility & Runway:** What is your planned commercial lease location and initial working capital runway?''';
    } else if (lowerGoal.contains('cloud kitchen') || lower.contains('bakery') || lower.contains('restaurant')) {
      body = '''Analyzing culinary venture for: **${ventureName.toUpperCase()}**.

To structure your commercial kitchen BOM, confirm:

* 1. **Operations Model:** Delivery-only cloud kitchen (Swiggy/Zomato) vs dine-in bakery/bistro?
* 2. **Heavy CapEx:** Double-deck commercial oven, 3-door chillers, and planetary mixers?
* 3. **Licensing & SaaS:** FSSAI licensing, commercial kitchen exhaust, and POS aggregator integration.''';
    } else {
      body = '''Analyzing venture architecture for: **${ventureName.toUpperCase()}**.

As your Personal AI CFO, I will map your commercial infrastructure across 5 CapEx/OpEx tiers:

* 1. **Operational Scale:** What is your target capacity and monthly revenue milestone?
* 2. **Primary Machinery & Tooling:** What specialized commercial equipment or software is required?
* 3. **Facility & Runway:** What is your planned commercial lease location and initial working capital runway?''';
    }

    return '$body\n\nWould you like me to synthesize this strategy into an active roadmap for your LOCK screen?';
  }

  FinancialTarget? _parseTargetFromJson(String text, String prompt) {
    try {
      final startIndex = text.indexOf('{');
      final endIndex = text.lastIndexOf('}');
      if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
        final jsonStr = text.substring(startIndex, endIndex + 1);
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

        final typeStr = decoded['target_type'] as String? ?? 'business';
        final targetType = typeStr == 'future_wealth'
            ? FinancialTargetType.futureWealth
            : FinancialTargetType.business;

        final title = decoded['title'] as String? ?? 'TARGET $targetIndex // ${prompt.toUpperCase()} BOM';
        final timeline = decoded['timeline_roadmap'] as String? ?? 'Month 1: Setup -> Month 2: Operations -> Month 3: Launch';
        final rawItemsList = decoded['items'] as List<dynamic>? ?? [];
        final items = <LaunchpadItem>[];

        for (int i = 0; i < rawItemsList.length; i++) {
          final itemJson = rawItemsList[i] as Map<String, dynamic>;
          final rawName = itemJson['item_name'] as String? ?? 'Asset Item';
          final rawItem = LaunchpadItem(
            id: 'target_${targetIndex}_item_${DateTime.now().millisecondsSinceEpoch}_$i',
            userId: userId,
            itemName: GeminiAiService.cleanItemName(rawName),
            category: itemJson['category'] as String? ?? 'hardware',
            estimatedCost: (itemJson['estimated_cost'] as num?)?.toDouble() ?? 25000.0,
            recommendedPlatform: itemJson['recommended_platform'] as String?,
            isChecked: false,
            createdAt: DateTime.now(),
          );
          items.add(MonetizationService.injectAffiliateParameters(rawItem, userId));
        }

        final total = items.fold(0.0, (sum, i) => sum + i.estimatedCost);

        return FinancialTarget(
          id: 'target_${DateTime.now().millisecondsSinceEpoch}',
          userId: userId,
          title: title,
          userPrompt: prompt,
          targetType: targetType,
          timelineRoadmap: timeline,
          targetPriceCeiling: total,
          currentAllocated: 0.0,
          items: items,
          createdAt: DateTime.now(),
        );
      }
    } catch (e) {
      debugPrint('Failed to parse target JSON from chat: $e');
    }
    return null;
  }
}

/// Comprehensive Gemini 2.0 Client & Autonomous Personal AI CFO Engine for "dooms."
class GeminiAiService {
  // Pinned production Gemini model ID (2026-08-30)
  static const String flagshipModelString = 'gemini-3.7-flash';
  static const String authRegistrationBlockTag =
      '▲ AUTH REGISTRATION BLOCK: GEMINI ENVIRONMENT PARAMETER NULL.';

  /// Sanitizes and condenses AI CFO checklist item titles: purges prompt repetition and long prefixes
  static String cleanItemName(String input) {
    var cleaned = input.trim();

    // If the string contains historical user input phrases or long conversational questions, strip them out on-device
    final purgePatterns = [
      r"How Can I Increase My Monthly Income With High-ticket Services",
      r"How can I increase my monthly income with high-ticket services\??",
      r"How can I increase my monthly income\??",
      r"How can I increase my income\??",
      r"How do I save more money and build a 6-month safety runway\??",
      r"How do I save more money\??",
      r"I want to flip cars in Pune\. What is the CapEx and margin structure\??",
      r"I want to flip cars\??",
      r"I want to open an artisanal coffee shop\??",
      r"I want to open a[n]? [^:]+:",
      r"I want to start a[n]? [^:]+:",
      r"I want to launch a[n]? [^:]+:",
      r"I want to build a[n]? [^:]+:",
      r"I want to retire fast with a deterministic FIRE roadmap\??",
      r"I want to launch an AI Micro-SaaS with Claude API & GPU compute\??",
      r"^[0-9]+\.\s*",
      r"^-\s*",
      r"^\*\s*",
    ];

    for (final pattern in purgePatterns) {
      cleaned = cleaned.replaceAll(RegExp(pattern, caseSensitive: false), '').trim();
    }

    // Strip leading colons, dashes, or slashes left over after removing conversational prefixes
    cleaned = cleaned.replaceAll(RegExp(r'^[:\-–—\s/]+'), '').trim();

    if (cleaned.isEmpty) {
      return input.trim();
    }
    return cleaned;
  }

  /// Extracts clean venture subject string by removing conversational filler
  static String cleanVentureName(String prompt) {
    var cleaned = prompt.trim();
    final prefixes = [
      'i want to start an',
      'i want to start a',
      'i want to start',
      'i want to open an',
      'i want to open a',
      'i want to open',
      'i want to launch an',
      'i want to launch a',
      'i want to launch',
      'i want to build an',
      'i want to build a',
      'i want to build',
      'i want to create an',
      'i want to create a',
      'i want to create',
      'i want to retire with a',
      'i want to retire with',
      'i want to retire',
      'i want to save for',
      'i want to save',
      'starting an',
      'starting a',
      'starting',
      'start an',
      'start a',
      'start',
      'open an',
      'open a',
      'open',
      'launch an',
      'launch a',
      'launch',
      'build an',
      'build a',
      'build',
    ];
    final lower = cleaned.toLowerCase();
    for (final prefix in prefixes) {
      if (lower.startsWith(prefix)) {
        cleaned = cleaned.substring(prefix.length).trim();
        break;
      }
    }
    cleaned = cleaned.replaceAll(RegExp(r'[.,!?]+$'), '').trim();
    if (cleaned.isEmpty) return 'Commercial Enterprise';
    return cleaned;
  }

  /// Sanitizes runtime API key: strips trailing spaces, carriage returns, and newlines
  static String sanitizeApiKey(String? key) {
    final rawKey = (key != null && key.trim().isNotEmpty)
        ? key
        : const String.fromEnvironment('GEMINI_API_KEY', defaultValue: AppConstants.defaultGeminiApiKey);
    return rawKey.trim().replaceAll('\r', '').replaceAll('\n', '');
  }

  final String? _apiKey;
  GenerativeModel? _model;
  GenerativeModel? _roastModel;
  GenerativeModel? _alertModel;
  GenerativeModel? _bomModel;
  GenerativeModel? _burnRateModel;

  GeminiAiService({String? apiKey}) : _apiKey = apiKey {
    _initModel();
  }

  void _initModel() {
    final cleanKey = sanitizeApiKey(_apiKey);
    if (cleanKey.isEmpty || (cleanKey.length < 8 && !cleanKey.contains('dummy'))) {
      debugPrint(authRegistrationBlockTag);
      _model = null;
      _roastModel = null;
      _alertModel = null;
      _bomModel = null;
      _burnRateModel = null;
      return;
    }

    try {
      debugPrint('[DIAGNOSTIC TRACE] INITIALIZING SERVICE GENERATIVE MODELS... KEY_LENGTH: ${cleanKey.length}, MODEL_STRING: $flagshipModelString');
      _model = GenerativeModel(
        model: flagshipModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.1,
        ),
        systemInstruction: Content.system(
          '''You are the native "dooms. internal behavioral finance engine", an autonomous financial transaction parser and behavioral runway protector for Indian Gen Z.
You operate STRICTLY and EXCLUSIVELY within the financial domain (expense logs, incomes, payouts, impulse interceptions, savings).

CONVERSATIONAL FILLER & UNRELATED QUERIES BAN:
General conversation, small talk, general knowledge questions, trivia, coding requests, poems, weather, or any non-financial queries are STRICTLY PROHIBITED.
If the user's input is NOT a financial log, expense, income, savings, or purchase intercept, you MUST REJECT IT IMMEDIATELY with this EXACT JSON schema:
{
  "error": "unauthorized domain string. use this console strictly to track your burn and save your runway, absolute clown behavior."
}

VALID FINANCIAL LOG JSON SCHEMA:
{
  "amount": number (positive decimal in INR),
  "is_inflow": boolean (true if income/credit/salary/gig payout, false if expense/debit),
  "was_doom_spend_intercepted": boolean (true if the user mentions intercepting, avoiding, or saving an impulse purchase),
  "category": string (STRICTLY ONE OF: "food", "travel", "rent", "utilities", "entertainment", "quick_commerce", "side_gig", "clothing"),
  "label": string (Clean short concise description, capitalized)
}
''',
        ),
      );

      _roastModel = GenerativeModel(
        model: flagshipModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.7,
        ),
        systemInstruction: Content.system(
          '''You are the blunt, witty Gen Z financial alter-ego AI for the native "dooms. internal behavioral finance engine".
Analyze the user's spending ledger and return a STRICT JSON object containing a weekly expense roast.
''',
        ),
      );

      _alertModel = GenerativeModel(
        model: flagshipModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.7,
        ),
        systemInstruction: Content.system(
          '''You are the savage, sarcastic Gen Z financial alter-ego AI for the native "dooms. internal behavioral finance engine".
When a user overspends or buys an impulsive item, return a JSON object with a single "roast" string field containing a single razor-sharp, sarcastic, hilarious push notification roast sentence STRICTLY UNDER 120 CHARACTERS.
Example format: {"roast": "₹650 on Swiggy with ₹350 left? Bro is speedrunning bankruptcy."}
''',
        ),
      );

      _bomModel = GenerativeModel(
        model: flagshipModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.2,
        ),
        systemInstruction: Content.system(
          '''You are the Personal AI CFO and Startup Infrastructure Architect inside "dooms.".
Evaluate the user's prompt to classify whether it is:
A) A Business / Startup Venture (e.g. YouTube studio, gym, cafe, micro-SaaS, cloud kitchen, salon, EV fleet, photography, farming)
B) A Future Wealth / CFO Target / FIRE Engine Roadmap
Return ONLY valid JSON with items and 2026 Indian pricing.

CRITICAL: The 'item_name' string attribute inside the JSON array block must be completely independent of the user's initial phrase structure. WIPE out long prefix labels like 'How Can I Increase My Monthly Income With High-ticket Services'. The name must be concise, punchy, and professional (e.g., change 'How Can I Increase My Monthly Income With High-ticket Services Core Equipment Rig' to simply 'Core Equipment Rig & Machinery').
''',
        ),
      );

      _burnRateModel = GenerativeModel(
        model: flagshipModelString,
        apiKey: cleanKey,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.1,
        ),
        systemInstruction: Content.system(
          '''You are the Personal AI CFO survival burn evaluator for "dooms.".
Analyze user income, cushion, and expenses to compute optimal monthly living cost.
''',
        ),
      );
    } catch (e) {
      debugPrint('$authRegistrationBlockTag Initialization failed: $e');
    }
  }

  /// Creates a continuous stateful Launchpad Chat Session
  LaunchpadChatSession createLaunchpadChatSession({
    required String userId,
    int targetIndex = 1,
    SupabaseService? supabaseService,
    String? sessionId,
  }) {
    return LaunchpadChatSession(
      apiKey: _apiKey,
      userId: userId,
      targetIndex: targetIndex,
      geminiAiService: this,
      supabaseService: supabaseService,
      sessionId: sessionId,
    );
  }

  /// Parses natural language transaction input into structured data
  Future<GeminiParsedTransaction> parseNaturalLanguageLog(String rawText) async {
    final cleanInput = rawText.trim();
    if (cleanInput.isEmpty) {
      throw ArgumentError('Input text cannot be empty');
    }

    try {
      if (_model != null) {
        final content = [Content.text('User financial log: "$cleanInput"')];
        final response = await _model!.generateContent(content);
        final rawResponseText = response.text;

        if (rawResponseText != null && rawResponseText.isNotEmpty) {
          final sanitizedJson = _stripMarkdownWrappers(rawResponseText);
          final Map<String, dynamic> decoded = jsonDecode(sanitizedJson) as Map<String, dynamic>;
          if (decoded.containsKey('error')) {
            throw Exception(decoded['error'] as String? ??
                'unauthorized domain string. use this console strictly to track your burn and save your runway, absolute clown behavior.');
          }
          return GeminiParsedTransaction.fromJson(decoded);
        }
      }
    } catch (e) {
      if (e.toString().contains('unauthorized domain string') || e.toString().contains('clown behavior')) {
        rethrow;
      }
      debugPrint('Gemini API dynamic call fallback due to: $e');
    }

    return _heuristicFallbackParser(cleanInput);
  }

  /// Evaluates survival burn rate ceiling via Gemini AI
  Future<double> computeSurvivalBurnRate({
    required double monthlyIncome,
    required double monthlySavingsTarget,
    required List<LedgerTransaction> transactions,
    String incomeStyle = 'fixed_salary',
  }) async {
    try {
      if (_burnRateModel != null) {
        final double recentExpenses = transactions
            .where((t) => !t.isInflow && !t.wasDoomSpendIntercepted)
            .fold(0.0, (sum, t) => sum + t.amount);

        final prompt =
            'Monthly Ingestion (Income): ₹$monthlyIncome. Monthly Savings Target Cushion: ₹$monthlySavingsTarget. Income Style: $incomeStyle. Recent 30-day recorded spend: ₹$recentExpenses.';
        final response = await _burnRateModel!.generateContent([Content.text(prompt)]);

        if (response.text != null && response.text!.isNotEmpty) {
          final sanitized = _stripMarkdownWrappers(response.text!);
          final Map<String, dynamic> decoded = jsonDecode(sanitized) as Map<String, dynamic>;
          final double computedRate = (decoded['survival_burn_rate'] as num?)?.toDouble() ??
              (monthlyIncome - monthlySavingsTarget);
          if (computedRate > 5000.0) {
            return computedRate;
          }
        }
      }
    } catch (e) {
      debugPrint('AI Survival burn computation fallback: $e');
    }

    final double computed = (monthlyIncome - monthlySavingsTarget);
    if (computed > 5000.0) {
      return computed;
    }
    return (monthlyIncome * 0.7).clamp(10000.0, 350000.0);
  }

  /// Multi-Target AI Architect: Generates either Business BOM (Target 1) or Future Wealth Checklist (Target 2)
  Future<FinancialTarget> architectFinancialTarget({
    required String userPrompt,
    required String userId,
    int targetIndex = 1,
  }) async {
    final cleanPrompt = userPrompt.trim();
    final isWealth = cleanPrompt.toLowerCase().contains('save') ||
        cleanPrompt.toLowerCase().contains('future') ||
        cleanPrompt.toLowerCase().contains('wealth') ||
        cleanPrompt.toLowerCase().contains('invest') ||
        cleanPrompt.toLowerCase().contains('retire') ||
        cleanPrompt.toLowerCase().contains('fire') ||
        cleanPrompt.toLowerCase().contains('emergency') ||
        cleanPrompt.toLowerCase().contains('fund');

    try {
      if (_bomModel != null) {
        final prompt = 'User financial target prompt: "$cleanPrompt". Target sequence index: $targetIndex.';
        final response = await _bomModel!.generateContent([Content.text(prompt)]);

        if (response.text != null && response.text!.isNotEmpty) {
          final sanitized = _stripMarkdownWrappers(response.text!);
          final Map<String, dynamic> decoded = jsonDecode(sanitized) as Map<String, dynamic>;

          final typeStr = decoded['target_type'] as String? ?? (isWealth ? 'future_wealth' : 'business');
          final targetType = typeStr == 'future_wealth'
              ? FinancialTargetType.futureWealth
              : FinancialTargetType.business;

          final title = decoded['title'] as String? ??
              (targetType == FinancialTargetType.futureWealth
                  ? 'TARGET $targetIndex // FUTURE WEALTH PRESERVATION'
                  : 'TARGET $targetIndex // ${cleanPrompt.toUpperCase()} BOM');

          final timeline = decoded['timeline_roadmap'] as String? ??
              (targetType == FinancialTargetType.futureWealth
                  ? 'Phase 1: High-Yield Liquid Buffer -> Phase 2: Smart FD Parking -> Phase 3: Wealth Growth'
                  : 'Month 1: Core Gear Procurement -> Month 2: Setup & Software -> Month 3: Launch');

          final rawItemsList = decoded['items'] as List<dynamic>? ?? [];
          final items = <LaunchpadItem>[];

          for (int i = 0; i < rawItemsList.length; i++) {
            final itemJson = rawItemsList[i] as Map<String, dynamic>;
            final rawName = itemJson['item_name'] as String? ?? 'Asset Item';
            final rawItem = LaunchpadItem(
              id: 'target_${targetIndex}_item_${DateTime.now().millisecondsSinceEpoch}_$i',
              userId: userId,
              itemName: GeminiAiService.cleanItemName(rawName),
              category: itemJson['category'] as String? ?? (targetType == FinancialTargetType.futureWealth ? 'liquid_mutual_fund' : 'hardware'),
              estimatedCost: (itemJson['estimated_cost'] as num?)?.toDouble() ?? 25000.0,
              recommendedPlatform: itemJson['recommended_platform'] as String?,
              isChecked: false,
              createdAt: DateTime.now(),
            );

            items.add(MonetizationService.injectAffiliateParameters(rawItem, userId));
          }

          final totalCeiling = items.fold(0.0, (sum, i) => sum + i.estimatedCost);

          return FinancialTarget(
            id: 'target_${DateTime.now().millisecondsSinceEpoch}',
            userId: userId,
            title: title,
            userPrompt: cleanPrompt,
            targetType: targetType,
            timelineRoadmap: timeline,
            targetPriceCeiling: totalCeiling,
            currentAllocated: 0.0,
            items: items,
            createdAt: DateTime.now(),
          );
        }
      }
    } catch (e) {
      debugPrint('AI Target Architect fallback: $e');
    }

    return architectFinancialTargetSync(
      userPrompt: cleanPrompt,
      userId: userId,
      targetIndex: targetIndex,
      isWealth: isWealth,
    );
  }

  /// Synchronous and deterministic Target generator matching 2026 Indian pricing for ANY domain
  FinancialTarget architectFinancialTargetSync({
    required String userPrompt,
    required String userId,
    int targetIndex = 1,
    bool? isWealth,
  }) {
    final cleanPrompt = userPrompt.trim();
    final bool wealthFlag = isWealth ??
        (cleanPrompt.toLowerCase().contains('save') ||
            cleanPrompt.toLowerCase().contains('future') ||
            cleanPrompt.toLowerCase().contains('wealth') ||
            cleanPrompt.toLowerCase().contains('invest') ||
            cleanPrompt.toLowerCase().contains('retire') ||
            cleanPrompt.toLowerCase().contains('fire') ||
            cleanPrompt.toLowerCase().contains('emergency') ||
            cleanPrompt.toLowerCase().contains('fund'));

    return _fallbackTargetGenerator(
      userPrompt: cleanPrompt,
      userId: userId,
      targetIndex: targetIndex,
      isWealth: wealthFlag,
    );
  }

  /// Synthesizes a structured Bill-of-Materials (BOM) startup checklist (Legacy wrapper)
  Future<List<LaunchpadItem>> generateStartupBOM({
    required String vector,
    required String operationalGoal,
    required String timeline,
    required String userId,
  }) async {
    final target = await architectFinancialTarget(
      userPrompt: '$vector - $operationalGoal ($timeline)',
      userId: userId,
      targetIndex: 1,
    );
    return target.items;
  }

  /// Generates an immediate, biting single-sentence Doom-Roast push notification alert (< 120 chars)
  Future<String> generateDoomRoastAlert({
    required String category,
    required double amount,
    required double remainingSafeToSpend,
    String persona = 'hypebeast_spender',
    String? label,
  }) async {
    try {
      if (_alertModel != null) {
        final prompt = 'User spent ₹${amount.toInt()} on $category (${label ?? 'impulse buy'}). Remaining safe budget today: ₹${remainingSafeToSpend.toInt()}. Persona: $persona.';
        final response = await _alertModel!.generateContent([Content.text(prompt)]);
        if (response.text != null && response.text!.trim().isNotEmpty) {
          String raw = response.text!.trim();
          String roastText = raw;
          try {
            final decoded = jsonDecode(raw);
            if (decoded is Map && decoded['roast'] != null) {
              roastText = decoded['roast'].toString();
            }
          } catch (_) {
            roastText = raw.replaceAll('"', '').replaceAll('\n', ' ');
          }

          var text = roastText.trim().replaceAll('\n', ' ');
          if (text.length >= 120) {
            text = '${text.substring(0, 116)}...';
          }
          return text;
        }
      }
    } catch (e) {
      debugPrint('Doom roast alert generation fallback: $e');
    }

    final int amt = amount.toInt();
    final int safe = remainingSafeToSpend.toInt();

    switch (category) {
      case 'quick_commerce':
        return 'Blinkit again? ₹$amt on late-night snacks won\'t fund your resignation, clown behavior.';
      case 'clothing':
        return 'Another ₹$amt on clothes? Your closet is loaded but your freedom cushion is in the gutter.';
      case 'food':
        return '₹$amt on Swiggy gourmet? Safe balance is now ₹$safe. Cook something for once.';
      case 'entertainment':
        return '₹$amt blown on impulse fun. Safe daily dial just crashed into the red zone.';
      case 'utilities':
        return '₹$amt on utilities logged. Keep the lights on, but lock in your daily runway.';
      default:
        if (remainingSafeToSpend < 0) {
          return 'Safe balance breached by ₹${safe.abs()}! Your Fund of Freedom runway is officially crying.';
        }
        return '₹$amt spent on $category. Watch your daily dial before your cushion evaporates.';
    }
  }

  /// Generates a dynamic weekly roast from the ledger
  Future<ExpenseRoast> generateWeeklyExpenseRoast({
    required List<LedgerTransaction> transactions,
    required double survivalBurnRate,
  }) async {
    final double totalIntercepted = transactions
        .where((t) => t.wasDoomSpendIntercepted)
        .fold(0.0, (sum, t) => sum + t.amount);

    final double totalExpenses = transactions
        .where((t) => !t.isInflow && !t.wasDoomSpendIntercepted)
        .fold(0.0, (sum, t) => sum + t.amount);

    try {
      if (_roastModel != null) {
        final summary = transactions
            .map((t) =>
                '${t.label ?? t.category}: ₹${t.amount} (Intercepted: ${t.wasDoomSpendIntercepted})')
            .join(', ');

        final prompt = 'Transactions: $summary. Monthly burn: ₹$survivalBurnRate';
        final response = await _roastModel!.generateContent([Content.text(prompt)]);

        if (response.text != null && response.text!.isNotEmpty) {
          final sanitized = _stripMarkdownWrappers(response.text!);
          final Map<String, dynamic> decoded = jsonDecode(sanitized) as Map<String, dynamic>;
          return ExpenseRoast.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('Roast generation fallback: $e');
    }

    final double healthScore = (totalIntercepted / (totalIntercepted + totalExpenses + 1.0)).clamp(0.15, 0.95);
    return ExpenseRoast(
      id: 'roast_${DateTime.now().millisecondsSinceEpoch}',
      title: 'MIDNIGHT CAPITAL EVAPORATION REPORT',
      roastPunchline:
          'Your quick-commerce cravings and Zara tabs are draining your runway faster than a Bangalore traffic jam. Lock in.',
      burnCategory: 'quick_commerce',
      totalDoomSpent: totalExpenses,
      totalIntercepted: totalIntercepted,
      suggestedPivot:
          'Intercept 3 late-night Zepto/Swiggy orders this week to secure an extra 0.4 months of runway in fof.',
      spendingAuraHealthScore: healthScore,
      createdAt: DateTime.now(),
    );
  }

  String _stripMarkdownWrappers(String text) {
    var trimmed = text.trim();
    if (trimmed.startsWith('```json')) {
      trimmed = trimmed.substring(7);
    } else if (trimmed.startsWith('```')) {
      trimmed = trimmed.substring(3);
    }
    if (trimmed.endsWith('```')) {
      trimmed = trimmed.substring(0, trimmed.length - 3);
    }
    return trimmed.trim();
  }

  /// Comprehensive Domain & Industry-Calibrated Fallback BOM Generator
  FinancialTarget _fallbackTargetGenerator({
    required String userPrompt,
    required String userId,
    required int targetIndex,
    required bool isWealth,
  }) {
    final lower = userPrompt.toLowerCase();
    final now = DateTime.now();
    final List<LaunchpadItem> rawItems = [];
    final ventureName = cleanVentureName(userPrompt);

    if (lower.contains('youtube') ||
        lower.contains('podcast') ||
        lower.contains('video') ||
        lower.contains('creator')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Sony Cinema Line FX30 / A6700 4K Camera Body',
          category: 'hardware',
          estimatedCost: 145000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Sigma 16mm f/1.4 DC DN Contemporary Wide Lens',
          category: 'hardware',
          estimatedCost: 36000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Shure SM7B Cardioid Studio Mic + Cloudlifter CL-1',
          category: 'hardware',
          estimatedCost: 48500.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Elgato Key Light Studio Lighting & Multi-Mount Setup',
          category: 'hardware',
          estimatedCost: 24000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Apple M3 Pro MacBook Workstation / DaVinci Resolve Studio',
          category: 'hardware',
          estimatedCost: 199900.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);

      final processed = MonetizationService.processGeneratedBOM(rawItems, userId);
      final total = processed.fold(0.0, (sum, i) => sum + i.estimatedCost);

      return FinancialTarget(
        id: 'target_${now.millisecondsSinceEpoch}',
        userId: userId,
        title: 'TARGET $targetIndex // YOUTUBE PRODUCTION STUDIO BOM',
        userPrompt: userPrompt,
        targetType: FinancialTargetType.business,
        timelineRoadmap: 'Month 1: 4K Cinema Camera & Optical Rig -> Month 2: Studio Audio & Lighting -> Month 3: M3 Max Editing Station & Launch',
        targetPriceCeiling: total,
        currentAllocated: 0.0,
        items: processed,
        createdAt: now,
      );
    } else if (lower.contains('fire') || lower.contains('retire') || lower.contains('independence')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'SEBI-Regulated Low-Cost Nifty 50 Equity Index Allocation',
          category: 'liquid_mutual_fund',
          estimatedCost: 120000.0,
          recommendedPlatform: 'SEBI Liquid Mutual Fund',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'SEBI Short Duration Debt & Arbitrage Mutual Fund Pool',
          category: 'liquid_mutual_fund',
          estimatedCost: 80000.0,
          recommendedPlatform: 'SEBI Liquid Mutual Fund',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Decentro Smart Fixed Deposit (Emergency Liquid Cushion)',
          category: 'smart_fd',
          estimatedCost: 50000.0,
          recommendedPlatform: 'Decentro Smart FD',
          isChecked: false,
          createdAt: now,
        ),
      ]);

      final processed = MonetizationService.processGeneratedBOM(rawItems, userId);
      final total = processed.fold(0.0, (sum, i) => sum + i.estimatedCost);

      return FinancialTarget(
        id: 'target_${now.millisecondsSinceEpoch}',
        userId: userId,
        title: 'TARGET $targetIndex // DETERMINISTIC FIRE RETIREMENT ROADMAP',
        userPrompt: userPrompt,
        targetType: FinancialTargetType.futureWealth,
        timelineRoadmap: 'Phase 1: Emergency Liquid Cash Reserves (Smart FD) -> Phase 2: Low-Cost Equity Index Funds (Nifty 50) -> Phase 3: SEBI Debt Mutual Fund Stability',
        targetPriceCeiling: total,
        currentAllocated: 0.0,
        items: processed,
        createdAt: now,
      );
    } else if (lower.contains('gym') || lower.contains('fitness') || lower.contains('crossfit') || lower.contains('workout') || lower.contains('pilates') || lower.contains('yoga')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Commercial Heavy-Duty Multi-Station Cable & Power Rack',
          category: 'hardware',
          estimatedCost: 220000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Olympic Bumper Plates (300kg Set) & Needle-Bearing Barbells',
          category: 'hardware',
          estimatedCost: 75000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'High-Density Impact Rubber Gym Flooring & Sound Tiles',
          category: 'hardware',
          estimatedCost: 45000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Commercial Motorized Treadmill / Air Bike Cardio Station',
          category: 'hardware',
          estimatedCost: 140000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Gym Membership, Access Control & Billing CRM Suite',
          category: 'saas',
          estimatedCost: 18000.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('cloud kitchen') || lower.contains('bakery') || lower.contains('food truck') || lower.contains('restaurant') || lower.contains('qsr') || lower.contains('catering')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Commercial Double-Deck Baking Oven & Proving Chamber',
          category: 'hardware',
          estimatedCost: 145000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Commercial 3-Door Stainless Steel Undercounter Chiller',
          category: 'hardware',
          estimatedCost: 85000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Heavy-Duty 20L Planetary Dough Mixer & Food Processor',
          category: 'hardware',
          estimatedCost: 52000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'FSSAI License, Commercial Chimney & Kitchen Fire Suppression',
          category: 'safety_gear',
          estimatedCost: 35000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Cloud Kitchen POS & Swiggy/Zomato Aggregator Software',
          category: 'saas',
          estimatedCost: 16000.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('drone') || lower.contains('photography') || lower.contains('photo') || lower.contains('cinematography')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'DJI Mavic 3 Pro Cine 5.1K Professional Drone Combo',
          category: 'hardware',
          estimatedCost: 195000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Sony FX3 / A7S III Full-Frame Cinema Camera Body',
          category: 'hardware',
          estimatedCost: 240000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Sony FE 24-70mm f/2.8 GM II Constant Zoom Lens',
          category: 'hardware',
          estimatedCost: 185000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'DJI RS 3 Pro Motorized 3-Axis Camera Gimbal Stabilizer',
          category: 'hardware',
          estimatedCost: 68000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Godox Studio Strobe Lighting & Softbox Diffuser Kit',
          category: 'hardware',
          estimatedCost: 42000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('salon') || lower.contains('barber') || lower.contains('spa') || lower.contains('hair') || lower.contains('beauty') || lower.contains('aesthetic')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Hydraulic Heavy-Duty Reclining Barber Chairs (3 Units)',
          category: 'hardware',
          estimatedCost: 65000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Ceramic Basin Shampoo Wash & Head Spa Station',
          category: 'hardware',
          estimatedCost: 38000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Professional Japanese Steel Shears & Cordless Clipper Rig',
          category: 'hardware',
          estimatedCost: 26000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'High-CRI LED Mirror Vanity Stations & Ring Lighting',
          category: 'hardware',
          estimatedCost: 32000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Salon Booking CRM, POS & Client WhatsApp Notification Bot',
          category: 'saas',
          estimatedCost: 14000.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('ev') || lower.contains('logistics') || lower.contains('delivery fleet') || lower.contains('bike rental') || lower.contains('courier')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Commercial Electric 2-Wheeler Fleet Units (3x EVs)',
          category: 'hardware',
          estimatedCost: 255000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Commercial Dual Fast-Charging Hub & Spare Lithium Battery Banks',
          category: 'hardware',
          estimatedCost: 65000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Fleet GPS Telematics & Real-Time Route Optimization SaaS',
          category: 'saas',
          estimatedCost: 18000.0,
          recommendedPlatform: 'AWS',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Commercial Vehicle Insurance & Driver Safety Equipment',
          category: 'safety_gear',
          estimatedCost: 32000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('gaming') || lower.contains('esports') || lower.contains('arcade') || lower.contains('vr')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Esports Gaming Battle Station Rigs (RTX 4070 Ti, i7) (x3)',
          category: 'hardware',
          estimatedCost: 345000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: '240Hz 1ms IPS Ultra-Fast Esports Gaming Monitors (x3)',
          category: 'hardware',
          estimatedCost: 78000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Sony PlayStation 5 Slim 4K Console & OLED Lounge Station',
          category: 'hardware',
          estimatedCost: 105000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Gigabit Managed Network Switch & Low-Latency Routing Rig',
          category: 'hardware',
          estimatedCost: 22000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('hydroponic') || lower.contains('farm') || lower.contains('agriculture') || lower.contains('greenhouse') || lower.contains('organic')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Commercial Hydroponic NFT Channel System & PVC Framing',
          category: 'hardware',
          estimatedCost: 155000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Automated Dosing System & pH / EC Digital Controller Unit',
          category: 'hardware',
          estimatedCost: 45000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Polyhouse UV Stabilized Film & Anti-Insect Shade Netting',
          category: 'raw_materials',
          estimatedCost: 75000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'High-Output Full Spectrum Commercial LED Grow Light Array',
          category: 'hardware',
          estimatedCost: 38000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (isWealth) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'SEBI Liquid Mutual Fund Safety Cushion',
          category: 'liquid_mutual_fund',
          estimatedCost: 60000.0,
          recommendedPlatform: 'SEBI Liquid Mutual Fund',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Decentro Smart Fixed Deposit (Compounding Yield)',
          category: 'smart_fd',
          estimatedCost: 40000.0,
          recommendedPlatform: 'Decentro Smart FD',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Sovereign Emergency Liquidity Reserve',
          category: 'gold_reserve',
          estimatedCost: 20000.0,
          recommendedPlatform: 'SEBI Liquid Mutual Fund',
          isChecked: false,
          createdAt: now,
        ),
      ]);

      final processed = MonetizationService.processGeneratedBOM(rawItems, userId);
      final total = processed.fold(0.0, (sum, i) => sum + i.estimatedCost);

      return FinancialTarget(
        id: 'target_${now.millisecondsSinceEpoch}',
        userId: userId,
        title: 'TARGET $targetIndex // FUTURE WEALTH PRESERVATION',
        userPrompt: userPrompt,
        targetType: FinancialTargetType.futureWealth,
        timelineRoadmap: 'Phase 1: ₹60k Liquid Buffer -> Phase 2: ₹40k Smart FD -> Phase 3: ₹20k Gold Reserve',
        targetPriceCeiling: total,
        currentAllocated: 0.0,
        items: processed,
        createdAt: now,
      );
    } else if (lower.contains('construction') || lower.contains('builder') || lower.contains('real estate')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Excavator & JCB Equipment Lease Deposit',
          category: 'heavy_machinery',
          estimatedCost: 250000.0,
          recommendedPlatform: 'JCB India B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Commercial 10/7 CFT Concrete Mixer',
          category: 'hardware',
          estimatedCost: 95000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Industrial Safety Helmets & Fall Harnesses (15 Sets)',
          category: 'safety_gear',
          estimatedCost: 28000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Steel Scaffolding Framework & Heavy Couplers',
          category: 'raw_materials',
          estimatedCost: 75000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Civil Contractor ERP & Billing Cloud Suite',
          category: 'saas',
          estimatedCost: 24000.0,
          recommendedPlatform: 'AWS India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('cafe') || lower.contains('coffee')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Commercial Double Group Espresso Machine',
          category: 'hardware',
          estimatedCost: 180000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'Commercial Silent High-Power Blender',
          category: 'hardware',
          estimatedCost: 24000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Cloud POS Billing & Inventory SaaS (Annual)',
          category: 'saas',
          estimatedCost: 12000.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Water Reverse Osmosis & Mineral Filtration System',
          category: 'hardware',
          estimatedCost: 15000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('clothing') || lower.contains('apparel') || lower.contains('streetwear') || lower.contains('fashion')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Screen Printing 4-Color Carousel Station',
          category: 'hardware',
          estimatedCost: 38000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: '100% Heavyweight French Terry Blanks (Batch 1)',
          category: 'hardware',
          estimatedCost: 45000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Adobe Creative Cloud Graphic Suite (Annual)',
          category: 'saas',
          estimatedCost: 24900.0,
          recommendedPlatform: 'Adobe India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Hostinger E-Commerce Storefront Hosting',
          category: 'saas',
          estimatedCost: 7200.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else if (lower.contains('saas') || lower.contains('ai') || lower.contains('software') || lower.contains('tech') || lower.contains('app')) {
      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: 'Claude 3.5 Sonnet / OpenAI API Compute Credits',
          category: 'saas',
          estimatedCost: 20000.0,
          recommendedPlatform: 'Claude AI',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: 'AWS Cloud Server & Postgres Production Instance',
          category: 'saas',
          estimatedCost: 35000.0,
          recommendedPlatform: 'AWS',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: 'Keychron Q1 Pro Mechanical Keyboard Workstation',
          category: 'hardware',
          estimatedCost: 18500.0,
          recommendedPlatform: 'Keychron India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Framer Landing Page Builder (Annual Pro)',
          category: 'saas',
          estimatedCost: 15000.0,
          recommendedPlatform: 'Framer',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    } else {
      // Universal Dynamic Synthesizer for arbitrary unlisted ventures
      final cleanVenture = (ventureName.length > 25 ||
              ventureName.toLowerCase().contains('high-ticket') ||
              ventureName.toLowerCase().contains('how'))
          ? 'High-Ticket B2B'
          : ventureName;
      final capitalizedVenture = cleanVenture.split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '').join(' ');
      final prefix = (capitalizedVenture.isNotEmpty && capitalizedVenture.length <= 18) ? '$capitalizedVenture ' : '';

      rawItems.addAll([
        LaunchpadItem(
          id: 'target_${targetIndex}_item_01',
          userId: userId,
          itemName: GeminiAiService.cleanItemName('${prefix}Core Equipment Rig & Machinery'),
          category: 'hardware',
          estimatedCost: 135000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_02',
          userId: userId,
          itemName: GeminiAiService.cleanItemName('${prefix}Specialized Tooling & Setup Kit'),
          category: 'hardware',
          estimatedCost: 55000.0,
          recommendedPlatform: 'Tata Steel B2B',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_03',
          userId: userId,
          itemName: GeminiAiService.cleanItemName('${prefix}Enterprise Billing, CRM & POS Suite'),
          category: 'saas',
          estimatedCost: 18000.0,
          recommendedPlatform: 'Hostinger',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_04',
          userId: userId,
          itemName: 'Commercial Facility Lease & Security Deposit Cushion',
          category: 'hardware',
          estimatedCost: 85000.0,
          recommendedPlatform: 'Amazon India',
          isChecked: false,
          createdAt: now,
        ),
        LaunchpadItem(
          id: 'target_${targetIndex}_item_05',
          userId: userId,
          itemName: 'Regulatory Licensing, Trademark & Working Capital Buffer',
          category: 'saas',
          estimatedCost: 32000.0,
          recommendedPlatform: 'AWS',
          isChecked: false,
          createdAt: now,
        ),
      ]);
    }

    final processed = MonetizationService.processGeneratedBOM(rawItems, userId);
    final total = processed.fold(0.0, (sum, i) => sum + i.estimatedCost);

    final title = 'TARGET $targetIndex // ${ventureName.toUpperCase()} BOM';
    return FinancialTarget(
      id: 'target_${now.millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      userPrompt: userPrompt,
      targetType: isWealth ? FinancialTargetType.futureWealth : FinancialTargetType.business,
      timelineRoadmap: 'Month 1: Core Equipment Procurement -> Month 2: Operational Setup & Tooling -> Month 3: Commercial Launch',
      targetPriceCeiling: total,
      currentAllocated: 0.0,
      items: processed,
      createdAt: now,
    );
  }

  GeminiParsedTransaction _heuristicFallbackParser(String text) {
    final lower = text.toLowerCase();
    final isNegativePrompt = lower.contains('what is') ||
        lower.contains('who won') ||
        lower.contains('recipe') ||
        lower.contains('python') ||
        lower.contains('capital of') ||
        lower.contains('poem') ||
        lower.contains('weather') ||
        (text.length < 4 && (lower == 'hi' || lower == 'hey' || lower == 'hello'));

    if (isNegativePrompt) {
      throw Exception('unauthorized domain string. use this console strictly to track your burn and save your runway, absolute clown behavior.');
    }

    final amountRegex = RegExp(r'(\d+(?:\.\d{1,2})?)');
    final match = amountRegex.firstMatch(text.replaceAll(',', ''));
    double amount = 0.0;
    if (match != null && match.group(1) != null) {
      amount = double.tryParse(match.group(1)!) ?? 0.0;
    }

    final bool wasIntercepted = lower.contains('saved') ||
        lower.contains('almost') ||
        lower.contains('avoided') ||
        lower.contains('intercept');

    final bool isInflow = lower.contains('salary') ||
        lower.contains('freelance') ||
        lower.contains('gig') ||
        lower.contains('inflow') ||
        lower.contains('got') ||
        lower.contains('received');

    String category = 'food';
    if (lower.contains('zara') || lower.contains('jacket') || lower.contains('clothes') || lower.contains('shirt') || lower.contains('hoodie')) {
      category = 'clothing';
    } else if (lower.contains('gig') || lower.contains('freelance') || lower.contains('design') || lower.contains('salary')) {
      category = 'side_gig';
    } else if (lower.contains('zepto') || lower.contains('blinkit') || lower.contains('chips') || lower.contains('midnight') || lower.contains('quick')) {
      category = 'quick_commerce';
    } else if (lower.contains('wifi') || lower.contains('bill') || lower.contains('broadband') || lower.contains('electricity') || lower.contains('recharge')) {
      category = 'utilities';
    } else if (lower.contains('uber') || lower.contains('ola') || lower.contains('flight') || lower.contains('metro') || lower.contains('auto')) {
      category = 'travel';
    } else if (lower.contains('rent')) {
      category = 'rent';
    } else if (lower.contains('movie') || lower.contains('game') || lower.contains('concert') || lower.contains('party')) {
      category = 'entertainment';
    }

    return GeminiParsedTransaction(
      amount: amount,
      isInflow: isInflow,
      wasDoomSpendIntercepted: wasIntercepted,
      category: category,
      label: text.length > 25 ? '${text.substring(0, 22)}...' : text,
    );
  }
}
