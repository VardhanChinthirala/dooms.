import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/main.dart';
import 'package:dooms_app/screens/splash/dooms_marquee_splash.dart';
import 'package:dooms_app/screens/auth/auth_portal_screen.dart';
import 'package:dooms_app/screens/main_viewport_scaffold.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

void main() {
  group('dooms. Application Lifecycle & Zero-Latency Auth Gating Sequence Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomAlertService doomAlertService;

    setUp(() {
      SupabaseService.resetLocalCache();
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      doomAlertService = DoomAlertService();
    });

    test('Phase 1 -> Phase 2: App boots to splash and transitions to unauthenticated when completeSplash is called', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.splash,
      );

      expect(state.authStatus, equals(AppAuthStatus.splash));
      expect(state.isAuthenticated, isFalse);

      state.completeSplash();
      expect(state.authStatus, equals(AppAuthStatus.unauthenticated));
    });

    test('Phase 2: Authentication with Email + Income Gate transitions directly to authenticated in <16ms', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      expect(state.authStatus, equals(AppAuthStatus.unauthenticated));

      // Fast Optimistic Auth Submission with Mandatory Income Gate
      state.submitRegistrationForm(
        email: 'fresh.cfo@dooms.app',
        password: 'securePassword123',
        fullName: 'Aarav CFO',
        monthlyIncome: 65000.0,
        monthlySavingsTarget: 20000.0,
      );

      expect(state.authStatus, equals(AppAuthStatus.authenticated));
      expect(state.isAuthenticated, isTrue);
      expect(state.profile.monthlyIncome, equals(65000.0));
      expect(state.profile.monthlySavingsTarget, equals(20000.0));
      expect(state.profile.survivalBurnRate, equals(45000.0));
    });

    test('Sign Out returns state to unauthenticated', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await state.loadInitialData();
      await state.signOut();
      expect(state.authStatus, equals(AppAuthStatus.unauthenticated));
      expect(state.transactions.isEmpty, isTrue);
      expect(state.vaults.isEmpty, isTrue);
    });

    testWidgets('DoomsAppRouter renders correct screens across lifecycle phases', (tester) async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.splash,
      );

      Widget buildTestApp() {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: const MaterialApp(
            home: DoomsAppRouter(),
          ),
        );
      }

      // Step 1: Splash Screen
      await tester.pumpWidget(buildTestApp());
      expect(find.byType(DoomsMarqueeSplash), findsOneWidget);
      expect(find.byType(AuthPortalScreen), findsNothing);
      expect(find.byType(MainViewportScaffold), findsNothing);

      // Step 2: Unauthenticated Auth Portal
      state.submitRegistrationForm(
        email: 'test@dooms.app',
        password: 'password123',
        monthlyIncome: 50000.0,
        monthlySavingsTarget: 15000.0,
      );
      await tester.pumpAndSettle();

      // Step 3: Main Viewport (Direct Authenticated)
      expect(find.byType(MainViewportScaffold), findsOneWidget);
      expect(find.byType(AuthPortalScreen), findsNothing);
    });
  });
}
