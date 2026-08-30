import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/models/sovereignty_vault.dart';
import 'package:dooms_app/models/launchpad_item.dart';
import 'package:dooms_app/services/monetization_service.dart';

void main() {
  group('dooms. Behavioral Finance Freedom & Trail Calculations', () {
    test('Calculates accurate Months of Freedom Runway', () {
      final vault = SovereigntyVault(
        id: 'fof_test',
        userId: 'user_1',
        vaultType: 'fof_vault',
        currentBalance: 51000.00,
        targetAmount: 90000.00,
        b2bPartnerAllocation: 30000.00,
        partnerTrailRate: 0.0075,
        updatedAt: DateTime.now(),
      );

      const double monthlyBurnRate = 15000.00;
      final double monthsSecured = vault.calculateMonthsOfFreedom(monthlyBurnRate);

      // 51,000 / 15,000 = 3.4 Months
      expect(monthsSecured, closeTo(3.4, 0.001));
    });

    test('Computes B2B Partner Liquidity Trail Commission (0.75% trail)', () {
      final vault = SovereigntyVault(
        id: 'fof_test',
        userId: 'user_1',
        vaultType: 'fof_vault',
        currentBalance: 100000.00,
        targetAmount: 100000.00,
        b2bPartnerAllocation: 80000.00,
        partnerTrailRate: 0.0075, // 0.75%
        updatedAt: DateTime.now(),
      );

      // Annualized bounty: 80,000 * 0.0075 = 600.00 INR
      expect(vault.annualizedTrailBounty, equals(600.00));

      final metrics = MonetizationService.computeTrailMetrics([vault]);
      expect(metrics['totalAllocatedCapital'], equals(80000.00));
      expect(metrics['annualizedTrailBounty'], equals(600.00));
      expect(metrics['monthlyTrailRevenue'], equals(50.00));
    });

    test('Computes Launchpad Affiliate Bounty Pipeline', () {
      final items = [
        LaunchpadItem(
          id: 'item_1',
          userId: 'user_1',
          itemName: 'MacBook Air M3',
          category: 'hardware',
          estimatedCost: 100000.00,
          affiliateLink: 'https://amzn.to/dooms-macbook-m3',
          bountyPayoutRate: 5.0, // 5%
          createdAt: DateTime.now(),
        ),
        LaunchpadItem(
          id: 'item_2',
          userId: 'user_1',
          itemName: 'Claude Pro Tier',
          category: 'saas',
          estimatedCost: 20000.00,
          affiliateLink: 'https://anthropic.com/claude',
          bountyPayoutRate: 10.0, // 10%
          createdAt: DateTime.now(),
        ),
      ];

      final pipeline = MonetizationService.computeChecklistAffiliatePipeline(items);

      // Item 1 bounty: 5,000; Item 2 bounty: 2,000 => Total: 7,000 INR
      expect(pipeline['totalGearTargetCost'], equals(120000.00));
      expect(pipeline['potentialAffiliateBounties'], equals(7000.00));
      expect(pipeline['itemsWithAffiliateLinks'], equals(2));
    });
  });
}
