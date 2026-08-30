import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'services/supabase_service.dart';
import 'services/gemini_ai_service.dart';
import 'state/dooms_app_state.dart';
import 'screens/splash/dooms_marquee_splash.dart';
import 'screens/auth/auth_portal_screen.dart';
import 'screens/main_viewport_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set initial immersive dark system UI overlay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF111111),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Supabase BaaS (with safe fallback)
  await SupabaseService.initialize();

  // Instantiate Core Services
  final supabaseService = SupabaseService();
  final geminiAiService = GeminiAiService(apiKey: AppConstants.geminiApiKey);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DoomsAppState>(
          create: (_) => DoomsAppState(
            supabaseService: supabaseService,
            geminiAiService: geminiAiService,
            initialAuthStatus: AppAuthStatus.splash,
          ),
        ),
      ],
      child: const DoomsApp(),
    ),
  );
}

/// "dooms." Application Root with Reactive Glassy Brutalist Theme & Router Engine
class DoomsApp extends StatelessWidget {
  const DoomsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();

    return MaterialApp(
      title: 'dooms.',
      debugShowCheckedModeBanner: false,
      themeMode: state.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const DoomsAppRouter(),
    );
  }
}

/// Primary Application Routing Engine:
/// 1. Phase 1: Marquee Splash Animation View (DoomsMarqueeSplash)
/// 2. Phase 2: Frosted Glass Brutalist Authentication Portal (AuthPortalScreen)
/// 3. Unconfigured: Master Viewport Control Hub presenting DailyEnvelopeCalibrationCard
/// 4. Authenticated: Master Viewport Control Hub (MainViewportScaffold)
class DoomsAppRouter extends StatelessWidget {
  const DoomsAppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoomsAppState>();

    switch (state.authStatus) {
      case AppAuthStatus.splash:
        return DoomsMarqueeSplash(
          onSplashComplete: () => state.completeSplash(),
        );
      case AppAuthStatus.unauthenticated:
        return const AuthPortalScreen();
      case AppAuthStatus.unconfigured:
      case AppAuthStatus.needsProfiling:
      case AppAuthStatus.authenticated:
        return const MainViewportScaffold();
    }
  }
}
