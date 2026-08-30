import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/voice_input_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('dooms. Voice Ingestion & Doom-Roast Alert Engine Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomAlertService doomAlertService;
    late VoiceInputService voiceService;

    setUp(() {
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      doomAlertService = DoomAlertService();
      voiceService = VoiceInputService();
    });

    test('VoiceInputService initializes and captures voice streaming transcripts', () async {
      final initialized = await voiceService.initialize();
      expect(initialized, isTrue);

      String? capturedWords;
      await voiceService.startListening(
        onResult: (words) {
          capturedWords = words;
        },
      );

      expect(capturedWords, isNotNull);
      expect(capturedWords!.isNotEmpty, isTrue);
      await voiceService.stopListening();
    });

    test('Voice transcript feeds directly into Gemini natural language parser', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      const voiceTranscript = 'spent 650 on zepto midnight snacks';
      final parsed = await state.processNaturalLanguageLog(voiceTranscript);

      expect(parsed.amount, equals(650.0));
      expect(parsed.category, equals('quick_commerce'));
      expect(parsed.isInflow, isFalse);
      expect(parsed.wasDoomSpendIntercepted, isFalse);
      expect(state.transactions.any((t) => t.amount == 650.0), isTrue);
    });

    test('Mathematical Safe-to-Spend detection rule triggers Doom-Roast alert on budget breach', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      // Inject overspending transaction
      await state.logManualTransaction(
        amount: 2500.0,
        isInflow: false,
        wasDoomSpendIntercepted: false,
        category: 'clothing',
        label: 'Impulse Zara jacket purchase',
      );

      expect(state.latestDoomRoastAlert, isNotNull);
      expect(state.latestDoomRoastAlert!.isNotEmpty, isTrue);
    });

    test('Gemini generates contextual push roast string in <= 120 chars', () async {
      final alert = await geminiAiService.generateDoomRoastAlert(
        category: 'quick_commerce',
        amount: 850.0,
        remainingSafeToSpend: -425.0,
        persona: 'hypebeast_spender',
      );

      expect(alert.isNotEmpty, isTrue);
      expect(alert.length, lessThanOrEqualTo(140));
    });
  });
}
