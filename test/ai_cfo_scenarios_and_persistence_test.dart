import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/models/financial_target.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Hardened Multi-Turn AI CFO Chat Scenarios & Memory Preservation Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService aiService;

    setUp(() {
      SupabaseService.resetLocalCache();
      supabaseService = SupabaseService();
      aiService = GeminiAiService(apiKey: 'dummy_key');
    });

    test('Scenario A: YouTube Studio Venture synthesizes 2026 Indian BOM with tag=dooms-21', () {
      const userGoal = 'I want to start a YouTube studio and podcast';
      final FinancialTarget target = aiService.architectFinancialTargetSync(
        userPrompt: userGoal,
        userId: 'test_creator_1',
        targetIndex: 1,
      );

      expect(target.targetType, equals(FinancialTargetType.business));
      expect(target.title, contains('YOUTUBE'));
      expect(target.items.isNotEmpty, isTrue);

      // Check itemization and affiliate parameter injection
      final hasSonyCamera = target.items.any((i) => i.itemName.contains('Sony') || i.itemName.contains('Camera'));
      final hasShureMic = target.items.any((i) => i.itemName.contains('Shure') || i.itemName.contains('Mic'));
      expect(hasSonyCamera, isTrue);
      expect(hasShureMic, isTrue);

      for (final item in target.items) {
        expect(item.affiliateLink, isNotNull);
        expect(item.affiliateLink!, contains('tag=dooms-21'));
      }
    });

    test('Scenario B: FIRE Engine computes early retirement roadmap with SEBI & Decentro assets', () {
      const fireGoal = 'I want to retire fast with a deterministic FIRE roadmap';
      final FinancialTarget fireTarget = aiService.architectFinancialTargetSync(
        userPrompt: fireGoal,
        userId: 'test_fire_operator',
        targetIndex: 2,
      );

      expect(fireTarget.targetType, equals(FinancialTargetType.futureWealth));
      expect(fireTarget.title, contains('FIRE'));
      expect(fireTarget.items.length, greaterThanOrEqualTo(3));

      final hasIndexFund = fireTarget.items.any((i) => i.itemName.contains('Index') || i.category == 'liquid_mutual_fund');
      final hasDebtFund = fireTarget.items.any((i) => i.itemName.contains('Debt') || i.itemName.contains('Liquid'));
      final hasSmartFd = fireTarget.items.any((i) => i.category == 'smart_fd' || i.itemName.contains('Fixed Deposit'));

      expect(hasIndexFund, isTrue);
      expect(hasDebtFund, isTrue);
      expect(hasSmartFd, isTrue);
    });

    test('Memory Preservation: Persists and hydrates multi-turn chat messages across sessions', () async {
      const sessionId = 'session_persisted_fire_test';
      const userId = 'persisted_user_99';

      // Save initial turn to Supabase cache
      await supabaseService.saveLaunchpadChatMessage(
        sessionId: sessionId,
        userId: userId,
        messageId: 'msg_01',
        text: 'I want to retire early and build my freedom cushion.',
        isUser: true,
      );

      await supabaseService.saveLaunchpadChatMessage(
        sessionId: sessionId,
        userId: userId,
        messageId: 'msg_02',
        text: 'Evaluating deterministic FIRE parameters. What is your current monthly savings target?',
        isUser: false,
      );

      // Hydrate via new LaunchpadChatSession
      final session = aiService.createLaunchpadChatSession(
        userId: userId,
        targetIndex: 1,
        supabaseService: supabaseService,
        sessionId: sessionId,
      );

      await session.hydrateSessionHistory();

      expect(session.isHydrated, isTrue);
      expect(session.messages.length, equals(2));
      expect(session.messages[0].isUser, isTrue);
      expect(session.messages[0].text, contains('retire early'));
      expect(session.messages[1].isUser, isFalse);
    });

    test('Chat Session rejects non-financial conversation with exact clown behavior JSON', () async {
      final session = aiService.createLaunchpadChatSession(
        userId: 'test_user_strict',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      final LaunchpadChatMessage response = await session.sendMessage('write me a poem about the weather');
      expect(response.isError, isTrue);
      expect(response.text, contains('unauthorized domain string'));
      expect(response.text, contains('clown behavior'));
    });

    test('Custom Search: Interrogates on Turn 1 and synthesizes Gym BOM on Turn 2', () async {
      final session = aiService.createLaunchpadChatSession(
        userId: 'test_gym_entrepreneur',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      // Turn 1: New custom search not in presets
      final turn1Response = await session.sendMessage('I want to start a fitness gym in Pune');
      expect(turn1Response.isError, isFalse);
      expect(turn1Response.isLocked, isFalse);
      expect(turn1Response.text, contains('FITNESS GYM IN PUNE'));
      expect(turn1Response.text, contains('Facility Scale'));

      // Turn 2: User confirms and locks
      final turn2Response = await session.sendMessage('Commercial gym with 150 members, lock BOM now');
      expect(turn2Response.isLocked, isTrue);
      expect(turn2Response.finalizedTarget, isNotNull);
      expect(turn2Response.finalizedTarget!.items.any((i) => i.itemName.contains('Cable') || i.itemName.contains('Power Rack')), isTrue);
      expect(turn2Response.finalizedTarget!.items.any((i) => i.itemName.contains('Olympic') || i.itemName.contains('Bumper')), isTrue);
    });

    test('Custom Search: Synthesizes Cloud Kitchen and EV Fleet domains accurately', () {
      final kitchenTarget = aiService.architectFinancialTargetSync(
        userPrompt: 'I want to open a cloud kitchen and bakery',
        userId: 'chef_user',
      );
      expect(kitchenTarget.items.any((i) => i.itemName.contains('Oven') || i.itemName.contains('Baking')), isTrue);
      expect(kitchenTarget.items.any((i) => i.itemName.contains('Chiller') || i.itemName.contains('Mixer')), isTrue);

      final evTarget = aiService.architectFinancialTargetSync(
        userPrompt: 'I want to launch an EV delivery fleet',
        userId: 'fleet_user',
      );
      expect(evTarget.items.any((i) => i.itemName.contains('Electric') || i.itemName.contains('EV')), isTrue);
      expect(evTarget.items.any((i) => i.itemName.contains('Charging') || i.itemName.contains('Battery')), isTrue);
    });

    test('Real-Time Non-Blocking Token Streaming API emits tokens progressively', () async {
      final session = aiService.createLaunchpadChatSession(
        userId: 'streaming_user_42',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      final List<String> receivedChunks = [];
      final stream = session.sendMessageStream(
        'I want to launch a 3D printing farm',
        onChunk: (chunk) => receivedChunks.add(chunk),
      );

      final collected = await stream.toList();
      expect(collected.isNotEmpty, isTrue);
      expect(receivedChunks.isNotEmpty, isTrue);
      expect(session.messages.length, equals(2));
      expect(session.messages.first.text, equals('I want to launch a 3D printing farm'));
      expect(session.messages.last.isUser, isFalse);
    });
  });
}
