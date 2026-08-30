import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/services/notification_listener_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/models/financial_target.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Indian UPI Notification Ingestion & AI CFO Matrix Tests', () {
    late NotificationListenerService listenerService;
    late GeminiAiService geminiService;
    late SupabaseService supabaseService;
    late DoomAlertService doomAlertService;

    setUp(() {
      SupabaseService.resetLocalCache();
      listenerService = NotificationListenerService();
      geminiService = GeminiAiService(apiKey: 'dummy_key');
      supabaseService = SupabaseService();
      doomAlertService = DoomAlertService();
    });

    test('UPI regex matches Indian payment gateway push notifications and colloquial formats', () {
      const gpayText = 'Paid ₹450 to Chai Point on GPay via UPI Ref 4123910';
      const paytmText = 'Sent Rs 1200 to Starbucks on Paytm UPI';
      const phonepeText = 'Debited INR 350.50 from A/C XX4921 via PhonePe';
      const bhimText = 'Transfer Rs. 890 to Zepto Grocery via BHIM UPI';
      const yonoText = 'Paid ₹1500 on Yono to Amazon';
      const amazonPayText = 'Sent Rs 499 on AmazonPay for groceries';
      const colloquialText = 'Sent 140 rupees on Paytm to my friend';
      const nonTxText = 'Your OTP for Swiggy login is 948123';

      expect(listenerService.isTransactionalNotification(gpayText), isTrue);
      expect(listenerService.isTransactionalNotification(paytmText), isTrue);
      expect(listenerService.isTransactionalNotification(phonepeText), isTrue);
      expect(listenerService.isTransactionalNotification(bhimText), isTrue);
      expect(listenerService.isTransactionalNotification(yonoText), isTrue);
      expect(listenerService.isTransactionalNotification(amazonPayText), isTrue);
      expect(listenerService.isTransactionalNotification(colloquialText), isTrue);
      expect(listenerService.isTransactionalNotification(nonTxText), isFalse);
    });

    test('extractTransactionDetails parses exact amount, gateway handle, and JSON map', () {
      const gpayText = 'Paid ₹450 to Chai Point on GPay via UPI';
      final details = listenerService.extractTransactionDetails(gpayText);

      expect(details, isNotNull);
      expect(details!.amount, equals(450.0));
      expect(details.handle.toLowerCase(), contains('gpay'));
      expect(details.isDebit, isTrue);

      const paytmText = 'Sent Rs 2499 to Zara on Paytm';
      final paytmDetails = listenerService.extractTransactionDetails(paytmText);
      expect(paytmDetails, isNotNull);
      expect(paytmDetails!.amount, equals(2499.0));
      expect(paytmDetails.handle.toLowerCase(), contains('paytm'));

      const colloquialText = 'Sent 140 rupees on Paytm to my friend';
      final colloquialDetails = listenerService.extractTransactionDetails(colloquialText);
      expect(colloquialDetails, isNotNull);
      expect(colloquialDetails!.amount, equals(140.0));
      expect(colloquialDetails.handle.toLowerCase(), contains('paytm'));

      final jsonMap = colloquialDetails.toJsonMap();
      expect(jsonMap['amount'], equals(140.0));
      expect(jsonMap['handle'], equals('Paytm'));
      expect(jsonMap['is_debit'], isTrue);
      expect(jsonMap.containsKey('timestamp'), isTrue);
    });

    test('processNotificationEvent ingests transaction into ledger and dispatches real-time broadcast', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiService,
        doomAlertService: doomAlertService,
        notificationListenerService: listenerService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      const smsText = 'Paid ₹650 on Swiggy via PhonePe UPI';
      final loggedTx = await listenerService.processNotificationEvent(
        rawNotificationText: smsText,
        geminiAiService: geminiService,
        supabaseService: supabaseService,
        doomAlertService: doomAlertService,
        userId: state.currentUserId,
      );

      expect(loggedTx, isNotNull);
      expect(loggedTx!.amount, equals(650.0));
    });

    test('DoomsAppState ingestUpiNotification processes Indian UPI transactions, shrinks dial arc, and triggers push roast', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiService,
        doomAlertService: doomAlertService,
        notificationListenerService: listenerService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await state.updateDailySpendingEnvelope(1000.0);
      expect(state.safeToSpendDailyRemaining, equals(1000.0));
      expect(state.todaySpent, equals(0.0));

      // 1. Ingest Event A: "Sent 140 rupees on Paytm to my friend"
      final tx1 = await state.ingestUpiNotification('Sent 140 rupees on Paytm to my friend');
      expect(tx1, isNotNull);
      expect(tx1!.amount, equals(140.0));
      expect(state.todaySpent, equals(140.0));
      expect(state.safeToSpendDailyRemaining, equals(860.0)); // 1000 - 140 = 860

      // 2. Ingest Event B: "Paid ₹650 on Swiggy via PhonePe UPI"
      final tx2 = await state.ingestUpiNotification('Paid ₹650 on Swiggy via PhonePe UPI');
      expect(tx2, isNotNull);
      expect(tx2!.amount, equals(650.0));
      expect(state.todaySpent, equals(790.0)); // 140 + 650 = 790
      expect(state.safeToSpendDailyRemaining, equals(210.0)); // 1000 - 790 = 210

      // Verify lockscreen roast alert was populated
      expect(state.latestDoomRoastAlert, isNotNull);
      expect(state.latestDoomRoastAlert!.isNotEmpty, isTrue);
    });

    test('Multi-Target AI Architect generates Target 1 (Business BOM) with tag=dooms-21', () async {
      final target = await geminiService.architectFinancialTarget(
        userPrompt: 'I want to start a cafe.',
        userId: 'usr_cfo_001',
        targetIndex: 1,
      );

      expect(target.targetType, equals(FinancialTargetType.business));
      expect(target.items.isNotEmpty, isTrue);
      expect(target.targetPriceCeiling, greaterThan(0));
      expect(target.timelineRoadmap.isNotEmpty, isTrue);

      // Verify tag=dooms-21 B2B affiliate parameter
      for (final item in target.items) {
        if (item.affiliateLink != null && item.affiliateLink!.isNotEmpty) {
          expect(item.affiliateLink!.contains('tag=dooms-21') || item.affiliateLink!.contains('utm_source=dooms_app'), isTrue);
        }
      }
    });

    test('Multi-Target AI Architect generates Target 2 (Future Wealth) with trail commissions', () async {
      final target = await geminiService.architectFinancialTarget(
        userPrompt: 'I want to save money for the future.',
        userId: 'usr_cfo_001',
        targetIndex: 2,
      );

      expect(target.targetType, equals(FinancialTargetType.futureWealth));
      expect(target.items.isNotEmpty, isTrue);
      expect(target.targetPriceCeiling, greaterThan(0));
      expect(target.timelineRoadmap.isNotEmpty, isTrue);
    });

    test('Interactive AI Survival Burn Rate Evaluator computes optimal living baseline', () async {
      final calculatedBurn = await geminiService.computeSurvivalBurnRate(
        monthlyIncome: 75000.0,
        monthlySavingsTarget: 25000.0,
        transactions: [],
        incomeStyle: 'fixed_salary',
      );

      expect(calculatedBurn, equals(50000.0)); // 75000 - 25000 = 50000
    });

    test('Intercepting doom spend routes to specified vault (FOF vs Launchpad)', () async {
      SupabaseService.resetLocalCache();
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await state.loadInitialData();

      final initialFof = state.fofVault.currentBalance;
      final initialLaunchpad = state.launchpadVault.currentBalance;

      // Lock to FOF
      await state.interceptDoomSpend(
        amount: 1500.0,
        category: 'clothing',
        targetVaultType: 'fof_vault',
      );
      expect(state.fofVault.currentBalance, equals(initialFof + 1500.0));

      // Lock to Launchpad
      await state.interceptDoomSpend(
        amount: 2000.0,
        category: 'quick_commerce',
        targetVaultType: 'side_hustle_launchpad',
      );
      expect(state.launchpadVault.currentBalance, equals(initialLaunchpad + 2000.0));
    });
  });
}
