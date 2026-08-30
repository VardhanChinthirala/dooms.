import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/models/financial_target.dart';

void main() {
  group('dooms. Personal AI CFO & Stateful Launchpad Multi-Turn Engine Tests', () {
    late GeminiAiService geminiService;
    late SupabaseService supabaseService;

    setUp(() {
      SupabaseService.resetLocalCache();
      geminiService = GeminiAiService(apiKey: 'dummy_key');
      supabaseService = SupabaseService();
    });

    test('LaunchpadChatSession enforces Anti-Stale Cache Guard on unauthenticated network call or out-of-bounds models', () async {
      final session = geminiService.createLaunchpadChatSession(
        userId: 'test_cfo_user',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      // Sending business goal activates autonomous AI CFO conversational interrogation on Turn 1
      final response = await session.sendMessage('I want to start a construction company');
      expect(response.isUser, isFalse);
      expect(response.isError, isFalse);
      expect(response.isLocked, isFalse);
      expect(response.finalizedTarget, isNull);
      expect(response.text, contains('CONSTRUCTION COMPANY'));
      expect(response.text, contains('Operational Scale'));

      // Verify message history stored in Supabase / Local session
      expect(session.messages.length, equals(2));
      expect(session.messages[0].isUser, isTrue);
      expect(session.messages[0].text, equals('I want to start a construction company'));
      expect(session.messages[1].isUser, isFalse);
      expect(session.messages[1].isError, isFalse);
    });

    test('LaunchpadChatSession propagates out-of-domain error JSON on non-financial conversational filler', () async {
      final session = geminiService.createLaunchpadChatSession(
        userId: 'test_cfo_user',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      final errorResponse = await session.sendMessage('Tell me a recipe for chocolate cake and how the weather is');
      expect(errorResponse.isUser, isFalse);
      expect(errorResponse.isError, isTrue);
      expect(errorResponse.text.contains('unauthorized domain string'), isTrue);
      expect(errorResponse.text.contains('track your burn'), isTrue);
      expect(errorResponse.text.contains('absolute clown behavior'), isTrue);
    });

    test('LaunchpadChatSession context memory preservation hydrates rows from Supabase', () async {
      const customSessionId = 'persisted_cfo_session_777';

      // Instance 1 writes to DB
      final session1 = geminiService.createLaunchpadChatSession(
        userId: 'test_cfo_user',
        targetIndex: 1,
        supabaseService: supabaseService,
        sessionId: customSessionId,
      );

      await session1.sendMessage('I want to open an artisanal cafe');
      expect(session1.messages.length, equals(2));

      // Instance 2 reconnects to same sessionId and hydrates
      final session2 = geminiService.createLaunchpadChatSession(
        userId: 'test_cfo_user',
        targetIndex: 1,
        supabaseService: supabaseService,
        sessionId: customSessionId,
      );

      await session2.hydrateSessionHistory();
      expect(session2.messages.length, equals(2));
      expect(session2.messages.first.text, equals('I want to open an artisanal cafe'));
      expect(session2.messages.last.isUser, isFalse);
    });

    test('GeminiAiService architectFinancialTarget synthesizes structured FinancialTarget models', () async {
      final target = await geminiService.architectFinancialTarget(
        userPrompt: 'I want to launch an AI SaaS tool',
        userId: 'test_user_ai',
        targetIndex: 1,
      );

      expect(target.targetType, equals(FinancialTargetType.business));
      expect(target.items.length, greaterThanOrEqualTo(2));
      expect(target.targetPriceCeiling, greaterThan(0));
      expect(target.timelineRoadmap.isNotEmpty, isTrue);
    });

    test('GeminiAiService computeSurvivalBurnRate computes realistic living overhead baseline', () async {
      final burnRate = await geminiService.computeSurvivalBurnRate(
        monthlyIncome: 80000.0,
        monthlySavingsTarget: 30000.0,
        transactions: [],
        incomeStyle: 'fixed_salary',
      );

      expect(burnRate, equals(50000.0)); // 80000 - 30000 = 50000
    });
  });
}
