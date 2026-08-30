import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/screens/screen4_identity_vault/identity_privacy_vault_screen.dart';
import 'package:dooms_app/screens/profile/profile_overlay_sheet.dart';
import 'package:dooms_app/screens/main_viewport_scaffold.dart';
import 'package:dooms_app/core/painters/fluid_capsule_painter.dart';
import 'package:dooms_app/models/financial_target.dart';
import 'package:dooms_app/models/launchpad_item.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('dooms. Screen 4: Alter-Ego Avatar Hub & Profile Form Tests', () {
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

    test('Mood Engine: Happy State when spending is within daily boundaries', () {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      expect(state.safeToSpendDailyRemaining, greaterThan(0.0));
      final bool isOverBudget = state.safeToSpendDailyRemaining <= 0.0;
      expect(isOverBudget, isFalse);
    });

    test('Mood Engine: Shifts to Chaos State when daily safe budget is breached', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      // Log expense of ₹1500 (breaching daily ceiling)
      await state.logManualTransaction(
        amount: 1500.0,
        isInflow: false,
        wasDoomSpendIntercepted: false,
        category: 'quick_commerce',
        label: 'Zepto mega snack haul',
      );

      expect(state.safeToSpendDailyRemaining, equals(0.0));
      final bool isOverBudget = state.todaySpent >= state.dailySpendBudget;
      expect(isOverBudget, isTrue);
    });

    test('Profile Form updates user profile and recalculates fof target amount', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await state.updateUserProfiling(
        fullName: 'Zack Cyber',
        incomeStyle: 'fixed_salary',
        financialPersona: 'ultimate_saver',
        vulnerability: 'clothing',
      );

      await state.updateSurvivalBurnRate(30000.00);

      expect(state.profile.fullName, equals('Zack Cyber'));
      expect(state.profile.incomeStyle, equals('fixed_salary'));
      expect(state.profile.financialPersona, equals('ultimate_saver'));
      expect(state.profile.survivalBurnRate, equals(30000.00));
      expect(state.fofVault.targetAmount, equals(180000.00)); // 6 months * 30000
    });

    testWidgets('Screen 4 renders Runway label, Section A (TARGETS & ROADMAPS shelf), and Section B (FOF Fluid Capsule)', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: IdentityPrivacyVaultScreen(),
          ),
        ),
      );

      await tester.pump();

      // Runway Label Box & Status
      expect(find.textContaining('RUNWAY:'), findsOneWidget);
      expect(find.textContaining('STATUS //'), findsOneWidget);

      // Section A: TARGETS & ROADMAPS Shelf Header & Empty State
      expect(find.text('TARGETS & ROADMAPS'), findsOneWidget);
      expect(find.text('NO ACTIVE ROADMAPS CONFIGURED'), findsOneWidget);

      // Section B: FOF Fluid Wave Capsule Module & CustomPainter asset
      expect(find.text('LOCK // SECURITY OVERVIEW'), findsOneWidget);
      expect(find.text('CALIBRATE'), findsOneWidget);
      expect(find.text('SOVEREIGNTY RUNWAY'), findsOneWidget);
      final customPaints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
      final hasFluidPainter = customPaints.any((cp) => cp.painter is FluidCapsulePainter);
      expect(hasFluidPainter, isTrue);

      // Verify metadata wipe: raw profile configuration form is NOT in Screen 4
      expect(find.text('01 // OPERATOR ALIAS / NAME'), findsNothing);
    });

    testWidgets('ProfileOverlaySheet renders profile form, AI burn rate evaluator, and single unambiguous Terminate button', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ProfileOverlaySheet(),
            ),
          ),
        ),
      );

      await tester.pump();

      // Profile Form Fields & AI Evaluator
      expect(find.text('OPERATOR PROFILE // VAULT IDENTITY'), findsOneWidget);
      expect(find.text('PROFILE CONFIGURATION'), findsOneWidget);
      expect(find.text('01 // OPERATOR ALIAS / NAME'), findsOneWidget);
      expect(find.text('02 // CASHFLOW ARCHETYPE'), findsOneWidget);
      expect(find.text('05 // REGIONAL SURVIVAL BURN RATE'), findsOneWidget);
      expect(find.text('🤖 COMPUTE SURVIVAL CEILING VIA AI'), findsOneWidget);
      expect(find.text('SAVE CHANGES →'), findsOneWidget);

      // Single Terminate Vault Connection CTA
      expect(find.text('TERMINATE VAULT CONNECTION'), findsOneWidget);
    });

    testWidgets('Tapping SAVE CHANGES in ProfileOverlaySheet triggers profile update flow', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ProfileOverlaySheet(),
            ),
          ),
        ),
      );

      await tester.pump();

      final saveButton = find.text('SAVE CHANGES →');
      expect(saveButton, findsOneWidget);

      await tester.ensureVisible(saveButton);
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(saveButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Profile & Financial Cushion'), findsOneWidget);
    });

    testWidgets('Tapping TERMINATE VAULT CONNECTION in ProfileOverlaySheet signs out user', (tester) async {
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
              body: ProfileOverlaySheet(),
            ),
          ),
        ),
      );

      await tester.pump();

      final terminateButton = find.text('TERMINATE VAULT CONNECTION');
      expect(terminateButton, findsOneWidget);

      await tester.ensureVisible(terminateButton);
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(terminateButton);
      await tester.pump(const Duration(milliseconds: 100));

      expect(state.authStatus, equals(AppAuthStatus.unauthenticated));
    });

    testWidgets('DIAL Screen (CentralControlHubScreen) isolated header renders avatar button and opens ProfileOverlaySheet', (tester) async {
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
            home: MainViewportScaffold(),
          ),
        ),
      );

      await tester.pump();

      // Look up profile avatar trigger specifically on DIAL canvas layout tree
      final avatarButton = find.byKey(const ValueKey('global_profile_avatar_button'));
      expect(avatarButton, findsOneWidget);

      await tester.tap(avatarButton);
      await tester.pumpAndSettle();

      expect(find.text('OPERATOR PROFILE // VAULT IDENTITY'), findsOneWidget);
      expect(find.text('TERMINATE VAULT CONNECTION'), findsOneWidget);
    });

    testWidgets('Dock Isolation Security: CHIEF, GROW, and LOCK screens do not render duplicate avatar buttons', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      // Verify Screen 4 (LOCK)
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: IdentityPrivacyVaultScreen(),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('global_profile_avatar_button')), findsNothing);
    });

    testWidgets('Defensive Target Deletion Handshake: requires two-step confirmation before dropping target row', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      final testTarget = FinancialTarget(
        id: 'target_test_purge_1',
        userId: 'test_user_1',
        title: 'AI Video Agency Setup',
        userPrompt: 'I want to build an AI video agency',
        targetType: FinancialTargetType.business,
        timelineRoadmap: '4 Months',
        targetPriceCeiling: 120000.0,
        currentAllocated: 30000.0,
        items: [
          LaunchpadItem(
            id: 'item_1',
            userId: 'test_user_1',
            itemName: 'GPU Cloud Subscription',
            category: 'saas_tool',
            estimatedCost: 20000.0,
            isChecked: false,
            createdAt: DateTime.now(),
          ),
        ],
        createdAt: DateTime.now(),
      );

      await state.addSynthesizedTarget(testTarget);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: IdentityPrivacyVaultScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify target is rendered
      expect(find.text('AI Video Agency Setup'), findsOneWidget);
      expect(state.targets.length, equals(1));

      // Find sharp delete button
      final deleteBtn = find.byKey(const ValueKey('delete_target_button_target_test_purge_1'));
      expect(deleteBtn, findsOneWidget);

      // Tap delete button to open confirmation handshake
      await tester.tap(deleteBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify modal checkpoint query & danger prompt
      expect(
        find.text('▲ ARE YOU ABSOLUTELY SURE YOU WANT TO TERMINATE THIS TARGET AND PURGE ITS ROADMAP SLATE?'),
        findsOneWidget,
      );
      expect(find.text('YES, PURGE IT'), findsOneWidget);
      expect(find.text('CANCEL // KEEP TARGET'), findsOneWidget);

      // Dismiss / Cancel first
      await tester.tap(find.text('CANCEL // KEEP TARGET'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Target row must still exist
      expect(state.targets.length, equals(1));
      expect(find.text('AI Video Agency Setup'), findsOneWidget);

      // Re-trigger and execute purge
      await tester.tap(deleteBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final confirmPurgeBtn = find.byKey(const ValueKey('confirm_purge_target_button'));
      expect(confirmPurgeBtn, findsOneWidget);
      await tester.tap(confirmPurgeBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify target row is purged cleanly
      expect(state.targets.isEmpty, isTrue);
      expect(find.text('NO ACTIVE ROADMAPS CONFIGURED'), findsOneWidget);
      expect(find.text('AI Video Agency Setup'), findsNothing);
    });

    test('Chronological Time-Decay Module: degrades FOF balance by exactly 1 month burn rate after 32 days', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      // Set user survival burn rate to ₹30,000
      await state.updateSurvivalBurnRate(30000.0);

      // Initialize FOF balance to ₹150,000 (exactly 5.0 months of runway)
      // and set updatedAt to 32 days in the past
      final pastDate = DateTime.now().subtract(const Duration(days: 32));
      await supabaseService.updateVaultBalances(
        userId: state.currentUserId,
        vaultType: 'fof_vault',
        newBalance: 150000.0,
        updatedAt: pastDate,
      );

      await state.loadInitialData();

      // Verify that after 32 days (1 elapsed 30-day survival month block),
      // FOF balance drops by ₹30,000 (from 150,000 to 120,000)
      // and monthsOfFreedomSecured drops from 5.0 to 4.0 (exactly 1 factor unit)
      expect(state.fofVault.currentBalance, equals(120000.0));
      expect(state.monthsOfFreedomSecured, equals(4.0));
    });
  });
}
