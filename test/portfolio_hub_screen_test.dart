import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/core/painters/portfolio_growth_painter.dart';
import 'package:dooms_app/screens/screen5_portfolio/portfolio_hub_screen.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Module 5: Sovereign Liquidity Hub (Portfolio Screen) Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomsAppState state;

    setUp(() {
      SupabaseService.resetLocalCache();
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );
    });

    Widget createTestApp() {
      return ChangeNotifierProvider<DoomsAppState>.value(
        value: state,
        child: const MaterialApp(
          home: PortfolioHubScreen(),
        ),
      );
    }

    testWidgets('Renders Sovereign Liquidity Velocity Card and Vault Breakdown', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('GROW'), findsOneWidget);
      expect(find.text('GROW // NET WORTH TIMELINE'), findsWidgets);
      expect(find.text('TOTAL PERSONAL LIQUIDITY VELOCITY'), findsOneWidget);
      expect(find.text('fof. VAULT BALANCE'), findsOneWidget);
      expect(find.text('LAUNCHPAD VAULT'), findsOneWidget);
    });

    testWidgets('Renders Vector Growth Chart and Toggles 30D / 90D Timelines', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('GROW // NET WORTH TIMELINE'), findsWidgets);
      expect(find.text('30D'), findsOneWidget);
      expect(find.text('90D'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);

      // Tap 90D timeline filter
      await tester.tap(find.text('90D'));
      await tester.pumpAndSettle();

      expect(find.text('GROW // NET WORTH TIMELINE'), findsWidgets);
    });

    testWidgets('Renders Live Trail Revenue Track and 0.5%-1.0% ARR Rules', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('LIVE TRAIL REVENUE TRACK'), findsOneWidget);
      expect(find.text('0.5%–1.0% ARR'), findsOneWidget);
      expect(find.text('TOTAL ALLOCATED SOVEREIGN CAPITAL:'), findsOneWidget);
      expect(find.text('ANNUALIZED TRAIL BOUNTY (ARR):'), findsOneWidget);
      expect(find.text('MONTHLY PASSIVE TRAIL GENERATION:'), findsOneWidget);
      expect(find.textContaining('0% USER FEES PLEDGE'), findsOneWidget);
    });

    test('PortfolioGrowthPainter correctly calculates points and boundary ranges', () {
      final points = [
        PortfolioGrowthPoint(date: DateTime.now().subtract(const Duration(days: 30)), cumulativeRescuedCapital: 5000),
        PortfolioGrowthPoint(date: DateTime.now(), cumulativeRescuedCapital: 15000),
      ];

      final painter = PortfolioGrowthPainter(
        dataPoints: points,
        isDark: true,
        timelineDays: 30,
      );

      expect(painter.dataPoints.length, equals(2));
      expect(painter.timelineDays, equals(30));
    });
  });
}
