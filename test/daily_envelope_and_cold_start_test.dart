import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/models/financial_target.dart';
import 'package:dooms_app/models/launchpad_item.dart';
import 'package:dooms_app/models/user_profile.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/screens/main_viewport_scaffold.dart';
import 'package:dooms_app/screens/screen2_control_hub/central_control_hub_screen.dart';
import 'package:dooms_app/screens/screen2_control_hub/widgets/daily_envelope_calibration_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('dooms. Daily Spending Envelope & Cold-Start Ledger Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomAlertService doomAlertService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      SupabaseService.resetLocalCache();
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      doomAlertService = DoomAlertService();
    });

    tearDown(() {
      SupabaseService.resetLocalCache();
    });

    test('DoomsAppState prioritizes custom dailySpendingEnvelope in dailySpendBudget', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      expect(state.dailySpendBudget, greaterThan(0.0));

      // Lock custom daily envelope of ₹1,200/day
      await state.updateDailySpendingEnvelope(1200.0);

      expect(state.profile.dailySpendingEnvelope, equals(1200.0));
      expect(state.dailySpendBudget, equals(1200.0));
      expect(state.safeToSpendDailyRemaining, equals(1200.0));
    });

    testWidgets('CentralControlHubScreen renders brutalist empty-state view box on cold start', (tester) async {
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
            home: CentralControlHubScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(
        find.text(
          '▲ LEDGER ENGINE IS ACTIVE // ZERO TRANSACTION METRICS RECORDED. LOG A VALUE VIA THE INTELLIGENCE TRACK OR PRESS THE INTERCEPT TARGET BUTTON.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('CentralControlHubScreen shows DailyEnvelopeCalibrationCard when unconfigured', (tester) async {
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
            home: CentralControlHubScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(DailyEnvelopeCalibrationCard), findsOneWidget);
      expect(find.text('SET YOUR DAILY SPENDING ENVELOPE'), findsOneWidget);
      expect(find.text('LOCK MY DAILY ENVELOPE'), findsOneWidget);
    });

    testWidgets('DailyEnvelopeCalibrationCard updates slider value and locks envelope on press', (tester) async {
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
              body: DailyEnvelopeCalibrationCard(),
            ),
          ),
        ),
      );

      await tester.pump();

      // Quick tap ₹2,000 preset
      final preset2k = find.text('₹2000');
      expect(preset2k, findsOneWidget);
      await tester.tap(preset2k);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('₹2,000 / DAY'), findsOneWidget);

      // Tap LOCK MY DAILY ENVELOPE
      final lockButton = find.text('LOCK MY DAILY ENVELOPE');
      expect(lockButton, findsOneWidget);
      await tester.tap(lockButton);
      await tester.pump(const Duration(milliseconds: 100)); // forward
      await tester.pump(const Duration(milliseconds: 100)); // reverse
      await tester.pump(const Duration(milliseconds: 200)); // async save
      await tester.pump(const Duration(milliseconds: 100)); // state update

      expect(state.profile.dailySpendingEnvelope, equals(2000.0));
      expect(state.dailySpendBudget, equals(2000.0));
      expect(state.isEnvelopeConfigured, isTrue);
      expect(state.is_envelope_configured, isTrue);
    });

    testWidgets('CentralControlHubScreen completely detaches DailyEnvelopeCalibrationCard when isEnvelopeConfigured is true', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      // Lock envelope
      await state.updateDailySpendingEnvelope(1500.0);
      expect(state.isEnvelopeConfigured, isTrue);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: CentralControlHubScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // DailyEnvelopeCalibrationCard is completely dropped/detached from rendering loop
      expect(find.byType(DailyEnvelopeCalibrationCard), findsNothing);
      expect(find.text('SET YOUR DAILY SPENDING ENVELOPE'), findsNothing);

      // Strictly displays the 60-Segment Glassmorphic Safe-to-Spend Matrix Gauge
      expect(find.text('DIAL // OVERVIEW'), findsOneWidget);
      expect(find.text('SAFE REMAINING TODAY'), findsOneWidget);
      expect(find.text('CAP: ₹1,500'), findsOneWidget);
    });

    test('Test 1: Intercepting doom spend commits double-entry transaction to Supabase and locks daily dial against app reloads', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await state.updateDailySpendingEnvelope(2000.0);
      final initialRemaining = state.safeToSpendDailyRemaining;
      final initialFof = state.fofVault.currentBalance;
      expect(initialRemaining, equals(2000.0));

      // Intercept a ₹500 impulsive spend to FOF
      await state.interceptDoomSpend(
        amount: 500.0,
        category: 'quick_commerce',
        label: 'Zepto Midnight Snacks',
        targetVaultType: 'fof_vault',
      );

      // Verify transaction is recorded in Supabase ledger
      final remoteTxs = await supabaseService.fetchLedgerTransactions(state.currentUserId);
      expect(remoteTxs.isNotEmpty, isTrue);
      final interceptTx = remoteTxs.firstWhere((t) => t.wasDoomSpendIntercepted);
      expect(interceptTx.amount, equals(500.0));
      expect(interceptTx.gatewayHandle, equals('DOOM_INTERCEPT'));
      expect(interceptTx.isInflow, isFalse);
      expect(interceptTx.wasDoomSpendIntercepted, isTrue);

      // Verify target vault balance updated
      expect(state.fofVault.currentBalance, equals(initialFof + 500.0));
      expect(state.totalInterceptedCapital, greaterThanOrEqualTo(500.0));

      // Simulate App Reload / Refresh
      final reloadedState = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );
      await reloadedState.loadInitialData();

      // Verify dial geometry and envelope are locked permanently
      expect(reloadedState.profile.dailySpendingEnvelope, equals(2000.0));
      expect(reloadedState.isEnvelopeConfigured, isTrue);
      expect(reloadedState.fofVault.currentBalance, equals(initialFof + 500.0));
      expect(reloadedState.totalInterceptedCapital, greaterThanOrEqualTo(500.0));
    });

    testWidgets('Test 2: Full cold-start launch sequence hydrates active targets, FOF capsule heights, and GROW timelines without blank screen fallbacks', (tester) async {
      const uid = 'user_cold_start_test';
      final profile = UserProfile(
        id: uid,
        fullName: 'Vikram Mehta',
        incomeStyle: 'salaried',
        financialPersona: 'hypebeast_spender',
        doomSpendVulnerability: 'quick_commerce',
        monthlyIncome: 80000.0,
        monthlySavingsTarget: 25000.0,
        survivalBurnRate: 40000.0,
        dailySpendingEnvelope: 2500.0,
        isEnvelopeConfigured: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await supabaseService.updateUserProfile(profile);

      await supabaseService.updateVaultBalances(
        userId: uid,
        vaultType: 'fof_vault',
        newBalance: 120000.0,
      );

      final target = FinancialTarget(
        id: 'target_1',
        userId: uid,
        title: 'SPECIALTY COFFEE ROASTERY',
        userPrompt: 'Specialty coffee roastery in Bandra',
        targetType: FinancialTargetType.business,
        timelineRoadmap: '3-Month Launch',
        targetPriceCeiling: 350000.0,
        currentAllocated: 50000.0,
        items: [
          LaunchpadItem(
            id: 'item_1',
            userId: uid,
            itemName: 'Commercial Espresso Machine',
            estimatedCost: 250000.0,
            isChecked: false,
            createdAt: DateTime.now(),
          ),
        ],
        createdAt: DateTime.now(),
      );
      await supabaseService.upsertFinancialTarget(target);

      // Ingest intercepted transaction for GROW timeline
      await supabaseService.insertLedgerTransaction(
        userId: uid,
        amount: 2500.0,
        gatewayHandle: 'DOOM_INTERCEPT',
        isInflow: false,
        wasDoomSpendIntercepted: true,
        category: 'clothing',
        label: 'Sneaker drop intercepted',
      );

      // Perform cold-start boot
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );
      await state.loadInitialData();

      // Validate in-memory state hydration before first frame
      expect(state.activeTargets.isNotEmpty, isTrue);
      expect(state.activeTargets.first.title, equals('SPECIALTY COFFEE ROASTERY'));
      expect(state.fofVaultBalance, equals(120000.0));
      expect(state.monthsOfFreedomSecured, greaterThanOrEqualTo(3.0));
      expect(state.totalInterceptedCapital, greaterThanOrEqualTo(2500.0));

      // Build viewport layout tabs
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: MainViewportScaffold(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Verify Main Viewport header and elements render without blank screen
      expect(find.text('dooms.'), findsOneWidget);
      expect(find.text('hi, VIKRAM MEHTA.'), findsOneWidget);
      expect(find.text('SAFE REMAINING TODAY'), findsOneWidget);
    });
  });
}
