import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dooms_app/core/theme/app_theme.dart';
import 'package:dooms_app/main.dart';
import 'package:dooms_app/screens/auth/widgets/email_auth_bottom_sheet.dart';
import 'package:dooms_app/screens/auth/auth_portal_screen.dart';
import 'package:dooms_app/screens/main_viewport_scaffold.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

/// Mock SupabaseService with controlled synchronous and asynchronous auth responses
class MockControllableSupabaseService extends SupabaseService {
  Completer<AuthResponse>? _completer;
  bool shouldThrowImmediately = false;
  Object? failureError;

  void prepareDelayed() {
    _completer = Completer<AuthResponse>();
  }

  void completeSuccess(String email, String? fullName) {
    if (_completer != null && !_completer!.isCompleted) {
      final user = User(
        id: 'usr_mock_12345',
        appMetadata: {},
        userMetadata: {'full_name': fullName ?? email.split('@').first},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
        email: email,
      );
      _completer!.complete(
        AuthResponse(
          session: Session(accessToken: 'mock_token', tokenType: 'bearer', user: user),
          user: user,
        ),
      );
    }
  }

  void completeFailure(Object error) {
    if (_completer != null && !_completer!.isCompleted) {
      _completer!.completeError(error);
    }
  }

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    if (shouldThrowImmediately) {
      throw failureError ?? const SocketException('NETWORK OVERHEAD TIMEOUT. DISPATCH RETRY SEQUENCE.');
    }
    if (_completer != null) {
      return _completer!.future;
    }
    // Default: instant simulated success
    final user = User(
      id: 'usr_mock_12345',
      appMetadata: {},
      userMetadata: {'full_name': fullName ?? email.split('@').first},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: email,
    );
    return AuthResponse(
      session: Session(accessToken: 'mock_token', tokenType: 'bearer', user: user),
      user: user,
    );
  }
}

void main() {
  group('Optimistic UI Auth State Machine & Zero-Latency Routing Tests', () {
    test('submitRegistrationForm instantly mutates AppAuthStatus to authenticated in <16ms without await blocker', () async {
      final mockSupabase = MockControllableSupabaseService();
      mockSupabase.prepareDelayed();

      final state = DoomsAppState(
        supabaseService: mockSupabase,
        geminiAiService: GeminiAiService(),
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      expect(state.authStatus, AppAuthStatus.unauthenticated);

      final stopwatch = Stopwatch()..start();

      state.submitRegistrationForm(
        email: 'operator@dooms.app',
        password: 'passkeySecure123',
        fullName: 'Aarav Operator',
        monthlyIncome: 80000.0,
        monthlySavingsTarget: 25000.0,
      );

      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, lessThan(16));
      expect(state.authStatus, AppAuthStatus.authenticated);
      expect(state.isAuthenticated, isTrue);
      expect(state.cachedRegistrationEmail, 'operator@dooms.app');
      expect(state.cachedRegistrationName, 'Aarav Operator');
      expect(state.profile.fullName, 'Aarav Operator');
      expect(state.profile.monthlyIncome, 80000.0);
      expect(state.profile.monthlySavingsTarget, 25000.0);
      expect(state.profile.survivalBurnRate, 55000.0);
      expect(state.authErrorMessage, isNull);

      mockSupabase.completeSuccess('operator@dooms.app', 'Aarav Operator');
      await Future.delayed(const Duration(milliseconds: 20));
    });

    test('Background signup success resolves gracefully and updates user cache', () async {
      final mockSupabase = MockControllableSupabaseService();
      mockSupabase.prepareDelayed();

      final state = DoomsAppState(
        supabaseService: mockSupabase,
        geminiAiService: GeminiAiService(),
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      state.submitRegistrationForm(
        email: 'sovereign@dooms.app',
        password: 'passkeySecure123',
        fullName: 'Sovereign Builder',
        monthlyIncome: 90000.0,
        monthlySavingsTarget: 30000.0,
      );

      expect(state.authStatus, AppAuthStatus.authenticated);

      mockSupabase.completeSuccess('sovereign@dooms.app', 'Sovereign Builder');
      await Future.delayed(const Duration(milliseconds: 20));

      expect(state.profile.fullName, 'Sovereign Builder');
      expect(state.authErrorMessage, isNull);
    });

    testWidgets('EmailAuthBottomSheet validates mandatory income and terms checkbox', (tester) async {
      bool onSignUpCalled = false;
      double capturedIncome = 0;
      double capturedSavings = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: EmailAuthBottomSheet(
                onSignIn: (_, __) async {},
                onSignUp: (email, password, name, income, cushion) async {
                  onSignUpCalled = true;
                  capturedIncome = income;
                  capturedSavings = cushion;
                },
              ),
            ),
          ),
        ),
      );

      // Switch to Register tab
      await tester.tap(find.text('REGISTER'));
      await tester.pumpAndSettle();

      // Verify income inputs are present
      expect(find.text('MONTHLY INGESTION VALUE (SALARY/INCOME)'), findsOneWidget);
      expect(find.text('TARGET MONTHLY CUSHION (HOW MUCH TO SAVE)'), findsOneWidget);

      // Enter credentials
      await tester.enterText(find.widgetWithText(TextField, 'USER@DOOMS.APP'), 'cfo@dooms.app');
      await tester.enterText(find.widgetWithText(TextField, '••••••••••••'), 'password123');

      // Attempt submit without checking terms
      final submitButton = find.text('INITIALIZE VAULT ACCOUNT →');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Must show error for terms agreement
      expect(find.text('YOU MUST AGREE TO THE DOOMS. TERMS OF OPERATIONS & DATA PRIVACY PROTOCOLS.'), findsOneWidget);
      expect(onSignUpCalled, isFalse);

      // Check terms box
      final termsText = find.text('i agree to the dooms. terms of operations & data privacy protocols.');
      await tester.ensureVisible(termsText);
      await tester.tap(termsText);
      await tester.pumpAndSettle();

      // Tap submit
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(onSignUpCalled, isTrue);
      expect(capturedIncome, 50000.0);
      expect(capturedSavings, 15000.0);
    });

    testWidgets('DoomsAppRouter seamlessly transitions from AuthPortalScreen to MainViewportScaffold on submit', (tester) async {
      final mockSupabase = MockControllableSupabaseService();
      final state = DoomsAppState(
        supabaseService: mockSupabase,
        geminiAiService: GeminiAiService(),
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DoomsAppState>.value(value: state),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const DoomsAppRouter(),
          ),
        ),
      );

      // Initially on AuthPortalScreen
      expect(find.byType(AuthPortalScreen), findsOneWidget);
      expect(find.byType(MainViewportScaffold), findsNothing);

      // Trigger optimistic registration mutation
      state.submitRegistrationForm(
        email: 'glider@dooms.app',
        password: 'passkeySecure123',
        fullName: 'Glider Pilot',
        monthlyIncome: 70000.0,
        monthlySavingsTarget: 20000.0,
      );

      // Re-pump widget tree
      await tester.pumpAndSettle();

      // Router has immediately glided forward to MainViewportScaffold
      expect(find.byType(AuthPortalScreen), findsNothing);
      expect(find.byType(MainViewportScaffold), findsOneWidget);
    });
  });
}
