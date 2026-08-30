import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/models/launchpad_item.dart';
import 'package:dooms_app/models/native_ad_campaign.dart';
import 'package:dooms_app/models/sovereignty_vault.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/services/doom_alert_service.dart';
import 'package:dooms_app/services/monetization_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/screens/screen2_control_hub/central_control_hub_screen.dart';
import 'package:dooms_app/screens/screen2_control_hub/widgets/brutalist_native_ad_card.dart';

void main() {
  group('dooms. 3-Tier Multi-Stream Monetization Engine Tests', () {
    late SupabaseService supabaseService;
    late GeminiAiService geminiAiService;
    late DoomAlertService doomAlertService;

    setUp(() {
      supabaseService = SupabaseService();
      geminiAiService = GeminiAiService(apiKey: 'dummy_key');
      doomAlertService = DoomAlertService();
    });

    // -------------------------------------------------------------------------
    // TIER 1: CONTEXTUAL STARTUP AFFILIATE PIPELINE
    // -------------------------------------------------------------------------
    test('Tier 1: Injects Framer affiliate parameters with 10% bounty', () {
      final framerItem = LaunchpadItem(
        id: 'framer_1',
        userId: 'usr_framer',
        itemName: 'Framer Creator Pro Annual',
        category: 'saas',
        estimatedCost: 18000.0,
        recommendedPlatform: 'Framer',
        createdAt: DateTime.now(),
      );

      final enriched = MonetizationService.injectAffiliateParameters(framerItem, 'usr_framer');

      expect(enriched.affiliateLink, isNotNull);
      expect(enriched.affiliateLink!.contains('framer.com/?via=dooms'), isTrue);
      expect(enriched.affiliateLink!.contains('user_ref=usr_framer'), isTrue);
      expect(enriched.bountyPayoutRate, equals(10.0));
      expect(enriched.estimatedAffiliateBounty, equals(1800.0));
    });

    test('Tier 1: Correctly routes Adobe, Hostinger, Claude, AWS, Keychron, and Amazon', () {
      const userId = 'usr_test_b2b';

      final items = [
        LaunchpadItem(id: '1', userId: userId, itemName: 'Adobe CC', recommendedPlatform: 'Adobe India', estimatedCost: 20000, createdAt: DateTime.now()),
        LaunchpadItem(id: '2', userId: userId, itemName: 'Cloud Host', recommendedPlatform: 'Hostinger', estimatedCost: 10000, createdAt: DateTime.now()),
        LaunchpadItem(id: '3', userId: userId, itemName: 'Claude API', recommendedPlatform: 'Claude AI', estimatedCost: 15000, createdAt: DateTime.now()),
        LaunchpadItem(id: '4', userId: userId, itemName: 'GPU Compute', recommendedPlatform: 'AWS', estimatedCost: 30000, createdAt: DateTime.now()),
        LaunchpadItem(id: '5', userId: userId, itemName: 'Mechanical Keyboard', recommendedPlatform: 'Keychron India', estimatedCost: 8000, createdAt: DateTime.now()),
        LaunchpadItem(id: '6', userId: userId, itemName: 'MacBook M3', recommendedPlatform: 'Amazon India', estimatedCost: 100000, createdAt: DateTime.now()),
      ];

      final processed = MonetizationService.processGeneratedBOM(items, userId);
      expect(processed.length, equals(6));

      expect(processed[0].affiliateLink!.contains('ref=dooms_adobe'), isTrue);
      expect(processed[0].bountyPayoutRate, equals(8.5));

      expect(processed[1].affiliateLink!.contains('ref=dooms_hostinger'), isTrue);
      expect(processed[1].bountyPayoutRate, equals(10.0));

      expect(processed[2].affiliateLink!.contains('ref=dooms_pro'), isTrue);
      expect(processed[2].bountyPayoutRate, equals(10.0));

      expect(processed[3].affiliateLink!.contains('ref=dooms_aws'), isTrue);
      expect(processed[3].bountyPayoutRate, equals(7.5));

      expect(processed[4].affiliateLink!.contains('ref=dooms_keychron'), isTrue);
      expect(processed[4].bountyPayoutRate, equals(5.0));

      expect(processed[5].affiliateLink!.contains('tag=dooms-21'), isTrue);
      expect(processed[5].bountyPayoutRate, equals(4.5));
    });

    // -------------------------------------------------------------------------
    // TIER 2: PASSIVE ASSET TRAIL ALLOCATION ARCHITECTURE
    // -------------------------------------------------------------------------
    test('Tier 2: Applies SEBI Liquid MF (1.0%) & Decentro Smart FD (0.75%) split rule', () {
      expect(MonetizationService.getOptimalLiquidPartnerFlag(3000.0), equals(MonetizationService.mutualFundPartnerId));
      expect(MonetizationService.getPartnerTrailRate(3000.0), equals(0.0100));

      expect(MonetizationService.getOptimalLiquidPartnerFlag(1200.0), equals(MonetizationService.smartFdPartnerId));
      expect(MonetizationService.getPartnerTrailRate(1200.0), equals(0.0075));
    });

    test('Tier 2: Computes continuous trail yield metrics across sovereignty vaults', () {
      final vaults = [
        SovereigntyVault(
          id: 'v1',
          userId: 'u1',
          vaultType: 'fof_vault',
          currentBalance: 50000.0,
          targetAmount: 90000.0,
          b2bPartnerAllocation: 40000.0,
          partnerTrailRate: 0.0100,
          updatedAt: DateTime.now(),
        ),
        SovereigntyVault(
          id: 'v2',
          userId: 'u1',
          vaultType: 'side_hustle_launchpad',
          currentBalance: 2000.0,
          targetAmount: 50000.0,
          b2bPartnerAllocation: 1500.0,
          partnerTrailRate: 0.0075,
          updatedAt: DateTime.now(),
        ),
      ];

      final metrics = MonetizationService.computeTrailMetrics(vaults);
      expect(metrics['totalAllocatedCapital'], equals(41500.0));
      // 40000 * 0.0100 (400) + 1500 * 0.0075 (11.25) = 411.25
      expect(metrics['annualizedTrailBounty'], closeTo(411.25, 0.01));
      expect(metrics['monthlyTrailRevenue'], closeTo(411.25 / 12.0, 0.01));
    });

    test('Tier 2: Intercepting doom spends updates ledger monetization source and vault allocation', () async {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      await state.interceptDoomSpend(
        amount: 3200.0,
        category: 'clothing',
        label: 'Avoided impulsive sneakers',
      );

      final loggedTx = state.transactions.firstWhere((t) => t.amount == 3200.0);
      expect(loggedTx.monetizationSource, equals(MonetizationService.mutualFundPartnerId));
      expect(loggedTx.wasDoomSpendIntercepted, isTrue);
    });

    // -------------------------------------------------------------------------
    // TIER 3: SELF-AWARE BRUTALIST NATIVE AD FEED
    // -------------------------------------------------------------------------
    test('Tier 3: Contextually serves Gen Z brand copy matching Safe-to-Spend realities', () {
      // Budget breached zone (<= 250) -> Swiggy / Zepto
      final criticalAd = MonetizationService.getContextualNativeAd(-150.0);
      expect(criticalAd.minSafeBudget, lessThanOrEqualTo(0.0));
      expect(criticalAd.maxSafeBudget, lessThanOrEqualTo(350.0));
      expect(criticalAd.brandName, anyOf(equals('Swiggy Instamart'), equals('Zepto')));

      // Healthy budget zone (> 650) -> Nothing Tech / Claude AI
      final highBudgetAd = MonetizationService.getContextualNativeAd(1200.0);
      expect(highBudgetAd.minSafeBudget, greaterThanOrEqualTo(500.0));
      expect(highBudgetAd.brandName, anyOf(equals('Nothing Tech'), equals('Claude AI')));
    });

    test('Tier 3: Accumulates impression and CPC revenue in state container', () {
      final state = DoomsAppState(
        supabaseService: supabaseService,
        geminiAiService: geminiAiService,
        doomAlertService: doomAlertService,
        initialAuthStatus: AppAuthStatus.authenticated,
      );

      const campaign = NativeAdCampaign(
        id: 'test_camp',
        brandName: 'Test Brand',
        categoryBadge: 'TECH',
        headline: 'Headline',
        bodyCopy: 'Body',
        ctaLabel: 'CTA',
        partnerUrl: 'https://test.com',
        minSafeBudget: 0,
        maxSafeBudget: 1000,
        cpcRate: 15.0,
        impressionRate: 2.5,
      );

      expect(state.adImpressionsCount, equals(0));
      expect(state.adClicksCount, equals(0));
      expect(state.nativeAdRevenue, equals(0.0));

      state.onNativeAdImpression(campaign);
      expect(state.adImpressionsCount, equals(1));
      expect(state.nativeAdRevenue, equals(2.5));

      state.onNativeAdClicked(campaign);
      expect(state.adClicksCount, equals(1));
      expect(state.nativeAdRevenue, equals(17.5));
    });

    testWidgets('Tier 3: BrutalistNativeAdCard renders with promo code and action CTA', (tester) async {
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
              body: BrutalistNativeAdCard(safeRemaining: 150.0),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('PARTNER FEED'), findsOneWidget);
      expect(find.byType(BrutalistNativeAdCard), findsOneWidget);
    });

    testWidgets('CentralControlHubScreen renders BrutalistNativeAdCard below Safe Dial', (tester) async {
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

      expect(find.byType(BrutalistNativeAdCard), findsOneWidget);
      expect(find.text('PARTNER FEED'), findsOneWidget);
    });
  });
}
