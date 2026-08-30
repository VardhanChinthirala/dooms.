import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/core/theme/app_theme.dart';
import 'package:dooms_app/screens/auth/auth_portal_screen.dart';
import 'package:dooms_app/screens/auth/widgets/email_auth_bottom_sheet.dart';
import 'package:dooms_app/screens/screen2_control_hub/central_control_hub_screen.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

void main() {
  group('EmailAuthBottomSheet Latency, Forgot Password & Terms Agreement Tests', () {
    testWidgets('AuthPortalScreen renders pure linear email authentication flow without Google sign-in options', (tester) async {
      final supabaseService = SupabaseService();
      final geminiAiService = GeminiAiService();
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<DoomsAppState>.value(
          value: state,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const AuthPortalScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert Google Sign-In options are completely purged
      expect(find.text('CONTINUE WITH GOOGLE'), findsNothing);
      expect(find.byIcon(Icons.g_mobiledata), findsNothing);

      // Assert pure linear focus on CONTINUE WITH EMAIL →
      expect(find.text('CONTINUE WITH EMAIL →'), findsOneWidget);

      // Tap CONTINUE WITH EMAIL → to open bottom sheet
      await tester.tap(find.text('CONTINUE WITH EMAIL →'));
      await tester.pumpAndSettle();

      expect(find.byType(EmailAuthBottomSheet), findsOneWidget);
      expect(find.text('AUTHENTICATE SESSION'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'USER@DOOMS.APP'), findsOneWidget);
    });
    testWidgets('Renders Forgot Credentials action and Terms Agreement checkbox', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: EmailAuthBottomSheet(
              onSignIn: (email, pass) async {},
              onSignUp: (email, pass, name, income, cushion) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check Forgot Credentials pressable text is present
      expect(find.text('FORGOT CREDENTIALS? →'), findsOneWidget);

      // Switch to REGISTER tab
      await tester.tap(find.text('REGISTER'));
      await tester.pumpAndSettle();

      // Check Terms checkbox label is present
      expect(
        find.text('i agree to the dooms. terms of operations & data privacy protocols.'),
        findsOneWidget,
      );
    });

    testWidgets('Gated Constraint: Blocks INITIALIZE VAULT ACCOUNT if terms checkbox is unselected', (tester) async {
      bool signUpCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: EmailAuthBottomSheet(
                onSignIn: (email, pass) async {},
                onSignUp: (email, pass, name, income, cushion) async {
                  signUpCalled = true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to REGISTER tab
      await tester.tap(find.text('REGISTER'));
      await tester.pumpAndSettle();

      // Fill in valid credentials
      await tester.enterText(find.widgetWithText(TextField, 'USER@DOOMS.APP'), 'rebel@dooms.app');
      await tester.enterText(find.widgetWithText(TextField, '••••••••••••'), 'password123');
      await tester.pumpAndSettle();

      // Tap submit WITHOUT checking terms
      final submitButton = find.text('INITIALIZE VAULT ACCOUNT →');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Must NOT call signUp
      expect(signUpCalled, isFalse);

      // Must display validation error
      expect(
        find.text('YOU MUST AGREE TO THE DOOMS. TERMS OF OPERATIONS & DATA PRIVACY PROTOCOLS.'),
        findsOneWidget,
      );

      // Now check the terms checkbox
      final termsText = find.text('i agree to the dooms. terms of operations & data privacy protocols.');
      await tester.ensureVisible(termsText);
      await tester.tap(termsText);
      await tester.pumpAndSettle();

      // Tap submit again
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Must call signUp
      expect(signUpCalled, isTrue);
    });

    testWidgets('Forgot Credentials dispatches reset link with valid email', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: EmailAuthBottomSheet(
              onSignIn: (email, pass) async {},
              onSignUp: (email, pass, name, income, cushion) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Forgot Credentials with empty email
      await tester.tap(find.text('FORGOT CREDENTIALS? →'));
      await tester.pumpAndSettle();

      expect(find.text('PLEASE ENTER A VALID EMAIL TO RESET PASSWORD'), findsOneWidget);

      // Enter valid email
      await tester.enterText(find.byType(TextField).at(0), 'operator@dooms.app');
      await tester.pumpAndSettle();

      await tester.tap(find.text('FORGOT CREDENTIALS? →'));
      await tester.pumpAndSettle();

      expect(find.text('PASSWORD RESET LINK DISPATCHED TO operator@dooms.app'), findsOneWidget);
    });
  });

  group('CentralControlHubScreen Dynamic Personalized Greeting Header Tests', () {
    testWidgets('Renders personalized hi, <FULL_NAME>. greeting header', (tester) async {
      final supabaseService = SupabaseService();
      final geminiAiService = GeminiAiService();
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await state.updateUserProfiling(
        fullName: 'Devansh Roy',
        incomeStyle: 'freelance_gig',
        financialPersona: 'hypebeast_spender',
        vulnerability: 'quick_commerce',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<DoomsAppState>.value(
          value: state,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CentralControlHubScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('hi, DEVANSH ROY.'), findsOneWidget);
    });

    testWidgets('Renders hi, OPERATOR. fallback greeting when loading or name empty', (tester) async {
      final supabaseService = SupabaseService();
      final geminiAiService = GeminiAiService();
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.unauthenticated,
      );

      await state.updateUserProfiling(
        fullName: '',
        incomeStyle: 'freelance_gig',
        financialPersona: 'hypebeast_spender',
        vulnerability: 'quick_commerce',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<DoomsAppState>.value(
          value: state,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CentralControlHubScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('hi, OPERATOR.'), findsOneWidget);
    });
  });
}
