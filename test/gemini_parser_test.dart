import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/models/gemini_parsed_transaction.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';

void main() {
  group('dooms. Behavioral Finance Engine & Transaction Parser Tests', () {
    final aiService = GeminiAiService();

    test('Parses raw expense logs into strict schema', () async {
      const String log = 'spent 340 bucks at starbucks via gpay';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(340.0));
      expect(result.isInflow, isFalse);
      expect(result.wasDoomSpendIntercepted, isFalse);
      expect(result.category, equals('food'));
    });

    test('Parses intercepted impulse doom-spends correctly', () async {
      const String log = 'almost bought 2999 zara jacket but saved it';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(2999.0));
      expect(result.isInflow, isFalse);
      expect(result.wasDoomSpendIntercepted, isTrue);
      expect(result.category, equals('clothing'));
    });

    test('Parses income / freelance gig inflows correctly', () async {
      const String log = 'got 45000 freelance design gig payout';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(45000.0));
      expect(result.isInflow, isTrue);
      expect(result.wasDoomSpendIntercepted, isFalse);
      expect(result.category, equals('side_gig'));
    });

    test('Parses quick-commerce late night snacks correctly', () async {
      const String log = 'zepto midnight chips 450';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(450.0));
      expect(result.category, equals('quick_commerce'));
    });

    test('Parses utilities payments correctly', () async {
      const String log = 'paid 1800 wifi broadband bill via paytm';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(1800.0));
      expect(result.isInflow, isFalse);
      expect(result.wasDoomSpendIntercepted, isFalse);
      expect(result.category, equals('utilities'));
    });

    test('Parses local Indian street food / tapri chai expense correctly', () async {
      const String log = 'tapri chai 40 rs via gpay';
      final GeminiParsedTransaction result = await aiService.parseNaturalLanguageLog(log);

      expect(result.amount, equals(40.0));
      expect(result.isInflow, isFalse);
      expect(result.wasDoomSpendIntercepted, isFalse);
      expect(result.category, equals('food'));
    });

    test('Rejects non-financial general conversation with sarcastic Gen Z refusal', () async {
      const String unrelatedQuery = 'what is the capital of France?';
      
      expect(
        () => aiService.parseNaturalLanguageLog(unrelatedQuery),
        throwsA(
          predicate((e) =>
              e.toString().contains('unauthorized domain string') &&
              e.toString().contains('clown behavior')),
        ),
      );
    });

    test('Rejects coding and casual greetings with domain refusal', () async {
      const String greeting = 'hello who are you write python code';
      
      expect(
        () => aiService.parseNaturalLanguageLog(greeting),
        throwsA(
          predicate((e) =>
              e.toString().contains('unauthorized domain string') &&
              e.toString().contains('clown behavior')),
        ),
      );
    });
  });
}
