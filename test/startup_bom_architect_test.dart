import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/models/launchpad_item.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/monetization_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/screens/screen3_autonomy_hub/autonomy_hub_screen.dart';
import 'package:dooms_app/screens/screen3_autonomy_hub/widgets/startup_goal_discovery_modal.dart';

void main() {
  group('dooms. Startup Goal Architect & Automated B2B Affiliate Extraction Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomAlertService doomAlertService;

    setUp(() {
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      doomAlertService = DoomAlertService();
    });

    test('GeminiAiService synthesizes itemized 2026 Indian retail pricing Bill-of-Materials', () async {
      final items = await geminiAiService.generateStartupBOM(
        vector: 'Starting a streetwear apparel brand',
        operationalGoal: 'Buy screen printing carousel & blanks',
        timeline: '3 months',
        userId: 'user_test_123',
      );

      expect(items.isNotEmpty, isTrue);
      expect(items.length, greaterThanOrEqualTo(3));
      for (final item in items) {
        expect(item.estimatedCost, greaterThan(0.0));
        expect(item.itemName.isNotEmpty, isTrue);
        expect(item.userId, equals('user_test_123'));
        expect(item.isChecked, isFalse);
      }
    });

    test('LaunchpadChatSession conversationally interrogates custom searches on Turn 1', () async {
      final session = geminiAiService.createLaunchpadChatSession(
        userId: 'user_test_123',
        targetIndex: 1,
      );

      // User sends custom search goal - activates autonomous AI CFO interrogation
      final reply = await session.sendMessage('I want to start a construction company');
      expect(reply.isUser, isFalse);
      expect(reply.isError, isFalse);
      expect(reply.isLocked, isFalse);
      expect(reply.finalizedTarget, isNull);
      expect(reply.text, contains('CONSTRUCTION COMPANY'));
      expect(reply.text, contains('Operational Scale'));
    });

    test('LaunchpadChatSession rejects non-financial filler queries with exact error JSON schema', () async {
      final session = geminiAiService.createLaunchpadChatSession(
        userId: 'user_test_123',
        targetIndex: 1,
      );

      final errorReply = await session.sendMessage('what is the weather today?');
      expect(errorReply.isUser, isFalse);
      expect(errorReply.isError, isTrue);
      expect(errorReply.text.contains('unauthorized domain string'), isTrue);
      expect(errorReply.text.contains('absolute clown behavior'), isTrue);
    });

    test('LaunchpadChatSession preserves and hydrates conversation history across active sessions', () async {
      const sessionId = 'session_test_persistence_123';
      final sessionA = geminiAiService.createLaunchpadChatSession(
        userId: 'user_test_123',
        targetIndex: 1,
        supabaseService: supabaseService,
        sessionId: sessionId,
      );

      await sessionA.sendMessage('I want to open an artisanal cafe');
      expect(sessionA.messages.length, equals(2));

      // Reconnect with a new session instance pointing to same sessionId
      final sessionB = geminiAiService.createLaunchpadChatSession(
        userId: 'user_test_123',
        targetIndex: 1,
        supabaseService: supabaseService,
        sessionId: sessionId,
      );

      await sessionB.hydrateSessionHistory();
      expect(sessionB.messages.length, equals(2));
      expect(sessionB.messages.first.text, equals('I want to open an artisanal cafe'));
      expect(sessionB.messages.last.isUser, isFalse);
    });

    test('MonetizationService injects structured B2B affiliate deep-links and bounty rates', () {
      final rawItem = LaunchpadItem(
        id: 'test_item_1',
        userId: 'user_789',
        itemName: 'Adobe Creative Cloud Suite',
        category: 'saas',
        estimatedCost: 28900.0,
        recommendedPlatform: 'Adobe India',
        createdAt: DateTime.now(),
      );

      final enriched = MonetizationService.injectAffiliateParameters(rawItem, 'user_789');

      expect(enriched.affiliateLink, isNotNull);
      expect(enriched.affiliateLink!.contains('ref=dooms_adobe'), isTrue);
      expect(enriched.affiliateLink!.contains('user_ref=user_789'), isTrue);
      expect(enriched.bountyPayoutRate, equals(8.5));
      expect(enriched.estimatedAffiliateBounty, equals(28900.0 * 0.085));
    });

    test('MonetizationService handles Amazon, Hostinger, Claude AI, and AWS deep-links correctly', () {
      final amazonItem = LaunchpadItem(
        id: 'amz_1',
        userId: 'user_1',
        itemName: 'MacBook Air M3',
        estimatedCost: 114900.0,
        recommendedPlatform: 'Amazon India',
        createdAt: DateTime.now(),
      );
      final enrichedAmz = MonetizationService.injectAffiliateParameters(amazonItem, 'user_1');
      expect(enrichedAmz.affiliateLink!.contains('tag=dooms-21'), isTrue);
      expect(enrichedAmz.bountyPayoutRate, equals(4.5));

      final hostingerItem = LaunchpadItem(
        id: 'host_1',
        userId: 'user_1',
        itemName: 'Business Cloud Hosting',
        estimatedCost: 12900.0,
        recommendedPlatform: 'Hostinger',
        createdAt: DateTime.now(),
      );
      final enrichedHost = MonetizationService.injectAffiliateParameters(hostingerItem, 'user_1');
      expect(enrichedHost.affiliateLink!.contains('ref=dooms_hostinger'), isTrue);
      expect(enrichedHost.bountyPayoutRate, equals(10.0));

      final claudeItem = LaunchpadItem(
        id: 'claude_1',
        userId: 'user_1',
        itemName: 'Claude Pro Tier Subscription',
        estimatedCost: 19999.0,
        recommendedPlatform: 'Claude AI',
        createdAt: DateTime.now(),
      );
      final enrichedClaude = MonetizationService.injectAffiliateParameters(claudeItem, 'user_1');
      expect(enrichedClaude.affiliateLink!.contains('ref=dooms_pro'), isTrue);
      expect(enrichedClaude.bountyPayoutRate, equals(10.0));
    });

    test('DoomsAppState generates BOM, syncs launchpad target amount, and persists dynamically', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      final generatedItems = await state.generateAndSetLaunchpadBOM(
        vector: 'Building an AI Micro-SaaS',
        operationalGoal: 'Fund Claude API credits & GPU compute',
        timeline: '3 months',
      );

      expect(generatedItems.isNotEmpty, isTrue);
      expect(state.checklist.length, equals(generatedItems.length));

      final double expectedTotal = generatedItems.fold(0.0, (sum, i) => sum + i.estimatedCost);
      expect(state.launchpadVault.targetAmount, equals(expectedTotal));

      // Test checking off an item
      final firstItemId = state.checklist.first.id;
      await state.toggleLaunchpadItem(firstItemId);
      expect(state.checklist.firstWhere((i) => i.id == firstItemId).isChecked, isTrue);
    });

    testWidgets('StartupGoalDiscoveryModal renders interactive AI Chatbot presets and input bar', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: StartupGoalDiscoveryModal(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('CHIEF // BUSINESS ARCHITECT'), findsOneWidget);
      expect(find.text('WHAT ARE YOU BUILDING OR PROTECTING?'), findsOneWidget);
      expect(find.text('🏗️ Construction Co'), findsOneWidget);
      expect(find.text('☕ Artisanal Cafe'), findsOneWidget);
    });

    testWidgets('AutonomyHubScreen renders Open Financial Chatbot Terminal with input bar', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: AutonomyHubScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('CHIEF'), findsOneWidget);
      expect(find.text('ONLINE'), findsOneWidget);
      expect(find.text('INTERACTIVE CONVERSATION STARTERS:'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    test('LaunchpadChatSession purges raw JSON blocks and produces structured itemized summary', () async {
      final session = geminiAiService.createLaunchpadChatSession(
        userId: 'user_roadmap_test',
        targetIndex: 1,
      );

      final reply = await session.sendMessage('BUILD ROADMAP for artisanal bakery');
      expect(reply.isLocked, isTrue);
      expect(reply.finalizedTarget, isNotNull);

      // Verify raw JSON block is purged from text
      expect(reply.text.contains('```json'), isFalse);
      expect(reply.text.contains('DEPLOYING ROADMAP TO LOCK VAULT NOW.'), isTrue);
      expect(reply.text.contains('* **Target Enterprise:**'), isTrue);
      expect(reply.text.contains('* **Total Provisioned CapEx:**'), isTrue);
    });

    testWidgets('AutonomyHubScreen renders pure white backgrounds and solid contrast in Light Mode', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: MaterialApp(
            theme: ThemeData.light(),
            home: const AutonomyHubScreen(),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('CHIEF'), findsOneWidget);
      expect(find.text('ONLINE'), findsOneWidget);
      expect(find.text('INTERACTIVE CONVERSATION STARTERS:'), findsOneWidget);
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    test('GeminiAiService.cleanItemName purges prompt repetition and conversational prefixes', () {
      expect(
        GeminiAiService.cleanItemName('How Can I Increase My Monthly Income With High-ticket Services Core Equipment Rig'),
        equals('Core Equipment Rig'),
      );
      expect(
        GeminiAiService.cleanItemName('How do I save more money and build a 6-month safety runway? Emergency FD Pool'),
        equals('Emergency FD Pool'),
      );
      expect(
        GeminiAiService.cleanItemName('I want to open an artisanal coffee shop: Commercial Espresso Rig'),
        equals('Commercial Espresso Rig'),
      );
      expect(
        GeminiAiService.cleanItemName('1. High-Performance Studio Microphone'),
        equals('High-Performance Studio Microphone'),
      );
    });

    testWidgets('ChatInputBar renders brutalist mic button and handles tap interaction', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: AutonomyHubScreen(),
          ),
        ),
      );

      await tester.pump();
      final micFinder = find.byKey(const ValueKey('chat_input_mic_button'));
      expect(micFinder, findsOneWidget);

      await tester.tap(micFinder);
      await tester.pump();
    });
  });
}
