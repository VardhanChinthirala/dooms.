import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/core/constants/app_constants.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';

// Allow real live HTTP traffic during E2E live test runs
class _LiveHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context);
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _LiveHttpOverrides();
  });

  test(
    'Live App E2E Test: Food Delivery Savings Strategy via 3-Tier CHIEF AI Chain',
    () async {
      if (AppConstants.geminiApiKey.isEmpty) {
        print('Skipping live Gemini E2E test: GEMINI_API_KEY is not configured.');
        return;
      }
      print('======================================================================');
      print('=== INITIALIZING LIVE APP CHIEF CHAT SERVICE (3-Tier Chain) ===');
      print('======================================================================');

      final geminiService = GeminiAiService(apiKey: AppConstants.geminiApiKey);
      final supabaseService = SupabaseService();

      final session = geminiService.createLaunchpadChatSession(
        userId: 'live_test_user_777',
        targetIndex: 1,
        supabaseService: supabaseService,
      );

      const testQuery = 'I earn 50000 and spend 8000 on food delivery. How can I save more money?';
      print('User Query: "$testQuery"');
      print('Dispatching to 3-tier chain (gemini-3.7-flash -> gemini-3.6-flash -> gemini-3.5-flash)...');

      final response = await session.sendMessage(testQuery);

      print('\n======================================================================');
      print('=== LITERAL CHIEF RESPONSE RECEIVED FROM LIVE GEMINI API ===');
      print('======================================================================');
      print('Message ID: ${response.id}');
      print('Is User: ${response.isUser}');
      print('Is Error: ${response.isError}');
      print('Is Roadmap Locked: ${response.isLocked}');
      print('Has Fallback Warning Banner: ${response.text.contains('⚠️')}');
      print('\nLITERAL GENERATED TEXT:\n');
      print(response.text);
      print('======================================================================');

      expect(response.text.isNotEmpty, isTrue);
      expect(response.text.contains('⚠️'), isFalse, reason: 'Live call must succeed without fallback banner');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
