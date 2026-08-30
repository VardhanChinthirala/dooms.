import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/ledger_transaction.dart';
import 'gemini_ai_service.dart';
import 'supabase_service.dart';
import 'doom_alert_service.dart';
import 'monetization_service.dart';

/// Parsed Notification Payload DTO
class ParsedNotificationPayload {
  final double amount;
  final String handle;
  final String rawText;
  final bool isDebit;
  final DateTime timestamp;

  const ParsedNotificationPayload({
    required this.amount,
    required this.handle,
    required this.rawText,
    this.isDebit = true,
    required this.timestamp,
  });

  /// Constructs a structured JSON map from the intercepted notification
  Map<String, dynamic> toJsonMap() {
    return {
      'amount': amount,
      'handle': handle,
      'raw_text': rawText,
      'is_debit': isDebit,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() => toJsonMap();
}

/// Production Background UPI & Payment Notification Ingestion Service
/// Intercepts Indian payment gateway notifications (Paytm, GPay, PhonePe, BHIM, Cred, Yono, AmazonPay, Mobikwik)
/// and triggers immediate zero-latency natural language processing, database logging,
/// and behavioral doom-roast alert notifications.
class NotificationListenerService {
  static final NotificationListenerService _instance = NotificationListenerService._internal();
  factory NotificationListenerService() => _instance;
  NotificationListenerService._internal();

  /// Regex pattern 1 (Prefix amounts with verbs): Matches "Paid ₹650", "Sent Rs. 1,200", "Debited by INR 1,250.00", "Transfer ₹350"
  static final RegExp amountRegex = RegExp(
    r'(?:Sent|Paid|Debited|Transfer|Transferred|Spent|Charged|Received|Credited)\s*(?:by|with|for)?\s*(?:Rs\.?|INR|₹)?\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  /// Regex pattern 2 (Direct currency symbol/code before number): Matches "₹890 spent", "INR 450 debited", "Rs 350 on Swiggy"
  static final RegExp directCurrencyAmountRegex = RegExp(
    r'(?:Rs\.?|INR|₹)\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  /// Regex pattern 3 (Suffix currency & colloquial terms): Matches "140 rupees", "350 rs", "450 inr", "500 bucks"
  static final RegExp colloquialAmountRegex = RegExp(
    r'([\d,]+(?:\.\d{1,2})?)\s*(?:rupees|rs\.?|inr|₹|bucks)',
    caseSensitive: false,
  );

  /// Regex pattern Handle: Matches payment gateways, apps, and popular Indian merchant ecosystems
  static final RegExp handleRegex = RegExp(
    r'(PhonePe|GPay|G-Pay|Google\s*Pay|Paytm|BHIM|Cred|Yono|Amazon\s*Pay|AmazonPay|Mobikwik|WhatsApp\s*Pay|Tata\s*Neu|Freecharge|Jupiter|Swiggy|Zomato|Blinkit|Zepto|Instamart|Uber|Ola)',
    caseSensitive: false,
  );

  final StreamController<LedgerTransaction> _transactionStreamController =
      StreamController<LedgerTransaction>.broadcast();

  Stream<LedgerTransaction> get onTransactionIngested =>
      _transactionStreamController.stream;

  bool _isListening = false;
  bool get isListening => _isListening;

  /// Starts listening to device notification streams
  void startListening() {
    _isListening = true;
    debugPrint('🚨 [NOTIFICATION INGESTION ENGINE] Active and scanning Indian UPI matrix.');
  }

  /// Stops notification listener
  void stopListening() {
    _isListening = false;
  }

  /// Scans whether a notification string matches the transactional matrix
  bool isTransactionalNotification(String text) {
    if (text.isEmpty) return false;
    final clean = text.trim();
    final hasAmount = amountRegex.hasMatch(clean) ||
        directCurrencyAmountRegex.hasMatch(clean) ||
        colloquialAmountRegex.hasMatch(clean);
    final hasHandle = handleRegex.hasMatch(clean);
    final lower = clean.toLowerCase();
    final hasPaymentKeywords = lower.contains('upi') ||
        lower.contains('debited') ||
        lower.contains('paid') ||
        lower.contains('sent') ||
        lower.contains('transfer') ||
        lower.contains('spent') ||
        lower.contains('charged') ||
        lower.contains('credited') ||
        lower.contains('received') ||
        lower.contains('vpa') ||
        lower.contains('order');

    return (hasAmount && hasHandle) || (hasAmount && hasPaymentKeywords);
  }

  /// Extracts structured details from matching notification
  ParsedNotificationPayload? extractTransactionDetails(String text) {
    if (!isTransactionalNotification(text)) return null;

    double? extractedAmount;
    final cleanText = text.trim();

    // 1. Try Prefix Amount Pattern
    final match = amountRegex.firstMatch(cleanText);
    if (match != null && match.group(1) != null) {
      final rawNum = match.group(1)!.replaceAll(',', '');
      extractedAmount = double.tryParse(rawNum);
    }

    // 2. Try Direct Currency Symbol Pattern
    if (extractedAmount == null || extractedAmount <= 0) {
      final directMatch = directCurrencyAmountRegex.firstMatch(cleanText);
      if (directMatch != null && directMatch.group(1) != null) {
        final rawNum = directMatch.group(1)!.replaceAll(',', '');
        extractedAmount = double.tryParse(rawNum);
      }
    }

    // 3. Try Colloquial Suffix Pattern
    if (extractedAmount == null || extractedAmount <= 0) {
      final colloquialMatch = colloquialAmountRegex.firstMatch(cleanText);
      if (colloquialMatch != null && colloquialMatch.group(1) != null) {
        final rawNum = colloquialMatch.group(1)!.replaceAll(',', '');
        extractedAmount = double.tryParse(rawNum);
      }
    }

    if (extractedAmount == null || extractedAmount <= 0) return null;

    String handle = 'UPI Gateway';
    final handleMatch = handleRegex.firstMatch(cleanText);
    if (handleMatch != null && handleMatch.group(1) != null) {
      handle = handleMatch.group(1)!;
    }

    final lower = cleanText.toLowerCase();
    final isCredit = lower.contains('credited') || lower.contains('received') || lower.contains('salary');

    return ParsedNotificationPayload(
      amount: extractedAmount,
      handle: handle,
      rawText: cleanText,
      isDebit: !isCredit,
      timestamp: DateTime.now(),
    );
  }

  /// The Ingestion Loop: The moment a notification flashes inside system shade,
  /// capture text, parse asynchronously via Gemini, log to DB via Supabase, and throw roast alert.
  Future<LedgerTransaction?> processNotificationEvent({
    required String rawNotificationText,
    required GeminiAiService geminiAiService,
    required SupabaseService supabaseService,
    required DoomAlertService doomAlertService,
    required String userId,
    double remainingSafeToSpend = 1000.0,
  }) async {
    final cleanText = rawNotificationText.trim();
    if (cleanText.isEmpty) return null;

    debugPrint('🔔 [NOTIFICATION INTERCEPTED]: "$cleanText"');

    final details = extractTransactionDetails(cleanText);
    if (details == null) {
      debugPrint('ℹ️ Notification dismissed: non-transactional payload.');
      return null;
    }

    try {
      // 1. Asynchronously parse via Gemini AI Model (or high-accuracy fallback)
      final parsed = await geminiAiService.parseNaturalLanguageLog(cleanText);
      final double finalAmount = parsed.amount > 0 ? parsed.amount : details.amount;
      final String finalCategory = parsed.category;
      final String finalLabel = parsed.label.isNotEmpty
          ? parsed.label
          : '${details.handle}: ${cleanText.length > 30 ? "${cleanText.substring(0, 27)}..." : cleanText}';

      // 2. Asynchronously write mutation to public.ledger_transactions via Supabase
      final loggedTx = await supabaseService.logNewTransaction(
        userId: userId,
        amount: finalAmount,
        isInflow: parsed.isInflow,
        wasDoomSpendIntercepted: parsed.wasDoomSpendIntercepted,
        category: finalCategory,
        label: finalLabel,
        monetizationSource: MonetizationService.getOptimalLiquidPartnerFlag(finalAmount),
      );

      // 3. Broadcast to reactive stream for instant Safe-to-Spend Dial update
      _transactionStreamController.add(loggedTx);

      // 4. Generate & dispatch lockscreen push roast alert in milliseconds
      final double updatedSafeRemaining = remainingSafeToSpend - (parsed.isInflow ? 0 : finalAmount);
      final roastAlert = await geminiAiService.generateDoomRoastAlert(
        category: finalCategory,
        amount: finalAmount,
        remainingSafeToSpend: updatedSafeRemaining,
        label: finalLabel,
      );

      await doomAlertService.dispatchDoomRoastNotification(
        title: updatedSafeRemaining <= 0 ? '🚨 SAFE CEILING BREACHED' : '⚡ ${details.handle.toUpperCase()} INTERCEPT',
        body: roastAlert,
        category: finalCategory,
      );

      return loggedTx;
    } catch (e) {
      debugPrint('Error processing background notification: $e');

      // Resilient fallback direct asynchronous ingestion
      final fallbackTx = await supabaseService.logNewTransaction(
        userId: userId,
        amount: details.amount,
        isInflow: !details.isDebit,
        wasDoomSpendIntercepted: false,
        category: 'quick_commerce',
        label: '${details.handle} UPI Transaction',
      );

      _transactionStreamController.add(fallbackTx);
      return fallbackTx;
    }
  }

  void dispose() {
    _transactionStreamController.close();
  }
}
