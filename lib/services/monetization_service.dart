import '../models/launchpad_item.dart';
import '../models/native_ad_campaign.dart';
import '../models/sovereignty_vault.dart';

/// Production-Ready 3-Tier Multi-Stream Monetization Engine
/// 
/// 💰 Tier 1: Contextual Startup Affiliate Pipeline (3.5%–10.0% inbound corporate bounties & tag=dooms-21)
/// 📈 Tier 2: Passive Asset Trail Allocation (0.75%–1.0% p.a. SEBI Liquid MF & Decentro Smart FD split)
/// 🖼️ Tier 3: Self-Aware Brutalist Native Ad Feed (100% first-party direct CPC & Impression revenue)
class MonetizationService {
  // Tier 2 Partner Routing Identifier Constants
  static const String smartFdPartnerId = 'smart_fd_partner_0.75';
  static const String mutualFundPartnerId = 'mutual_fund_partner_1.0';

  // ---------------------------------------------------------------------------
  // TIER 1: CONTEXTUAL STARTUP & WEALTH AFFILIATE PIPELINE
  // ---------------------------------------------------------------------------

  /// Injects automated B2B partner deep-links and bounty rates into generated BOM items
  static LaunchpadItem injectAffiliateParameters(LaunchpadItem rawItem, String userId) {
    final platform = (rawItem.recommendedPlatform ?? '').toLowerCase().trim();
    final itemName = rawItem.itemName.toLowerCase().trim();
    final category = rawItem.category.toLowerCase().trim();
    String baseLink;
    double bountyRate;
    String cleanPlatform;

    if (platform.contains('mutual fund') || category == 'liquid_mutual_fund') {
      cleanPlatform = 'SEBI Liquid Mutual Fund';
      baseLink = 'https://partner.dooms.app/liquid-mf?tag=dooms-21';
      bountyRate = 1.00; // 1.00% annual distribution trail commission
    } else if (platform.contains('smart fd') || category == 'smart_fd') {
      cleanPlatform = 'Decentro Smart FD';
      baseLink = 'https://partner.dooms.app/smart-fd?tag=dooms-21';
      bountyRate = 0.75; // 0.75% annual fixed deposit trail commission
    } else if (platform.contains('gold') || category == 'gold_reserve') {
      cleanPlatform = 'Sovereign Gold Reserve';
      baseLink = 'https://partner.dooms.app/gold-reserve?tag=dooms-21';
      bountyRate = 0.50; // 0.50% gold asset distribution bounty
    } else if (platform.contains('framer') || itemName.contains('framer')) {
      cleanPlatform = 'Framer';
      baseLink = 'https://framer.com/?via=dooms';
      bountyRate = 10.00; // 10.0% recurring no-code web bounty
    } else if (platform.contains('adobe') || itemName.contains('adobe')) {
      cleanPlatform = 'Adobe India';
      baseLink = 'https://www.adobe.com/in/creativecloud.html?ref=dooms_adobe';
      bountyRate = 8.50; // 8.5% recurring SaaS creative suite bounty
    } else if (platform.contains('hostinger') || itemName.contains('hostinger')) {
      cleanPlatform = 'Hostinger';
      baseLink = 'https://www.hostinger.in/?ref=dooms_hostinger';
      bountyRate = 10.00; // 10.0% hosting & cloud infrastructure bounty
    } else if (platform.contains('claude') || platform.contains('anthropic') || itemName.contains('claude')) {
      cleanPlatform = 'Claude AI';
      baseLink = 'https://anthropic.com/claude?ref=dooms_pro';
      bountyRate = 10.00; // 10.0% AI pro tier subscription bounty
    } else if (platform.contains('aws') || platform.contains('cloud') || itemName.contains('aws')) {
      cleanPlatform = 'AWS Cloud';
      baseLink = 'https://aws.amazon.com/?ref=dooms_aws';
      bountyRate = 7.50; // 7.5% cloud compute & GPU reserve bounty
    } else if (platform.contains('keychron') || itemName.contains('keychron')) {
      cleanPlatform = 'Keychron India';
      baseLink = 'https://keychron.in/?ref=dooms_keychron';
      bountyRate = 5.00; // 5.0% mechanical hardware bounty
    } else {
      cleanPlatform = 'Amazon India';
      baseLink = 'https://www.amazon.in/s?k=${Uri.encodeComponent(rawItem.itemName)}&tag=dooms-21';
      bountyRate = 4.50; // 4.5% consumer electronics & hardware bounty
    }

    final trackedUrl = generateAffiliateUrl(baseLink, userId);

    return rawItem.copyWith(
      affiliateLink: trackedUrl,
      bountyPayoutRate: bountyRate,
      recommendedPlatform: cleanPlatform,
    );
  }

  /// Batch processes a complete generated Bill of Materials (BOM) checklist through the affiliate monetization filter
  static List<LaunchpadItem> processGeneratedBOM(List<LaunchpadItem> items, String userId) {
    return items.map((item) => injectAffiliateParameters(item, userId)).toList();
  }

  /// Calculates potential affiliate bounty pipeline from user's checklist gear targets
  static Map<String, dynamic> computeChecklistAffiliatePipeline(List<LaunchpadItem> items) {
    double totalGearTargetCost = 0.0;
    double potentialAffiliateBounties = 0.0;
    int itemsWithAffiliateLinks = 0;

    for (final item in items) {
      totalGearTargetCost += item.estimatedCost;
      if (item.affiliateLink != null && item.affiliateLink!.isNotEmpty) {
        itemsWithAffiliateLinks++;
        potentialAffiliateBounties += item.estimatedAffiliateBounty;
      }
    }

    return {
      'totalGearTargetCost': totalGearTargetCost,
      'potentialAffiliateBounties': potentialAffiliateBounties,
      'itemsWithAffiliateLinks': itemsWithAffiliateLinks,
    };
  }

  /// Generates parameterized partner tracking link with user tracking token
  static String generateAffiliateUrl(String rawUrl, String userId) {
    if (rawUrl.isEmpty) return rawUrl;
    final separator = rawUrl.contains('?') ? '&' : '?';
    return '$rawUrl${separator}utm_source=dooms_app&utm_medium=b2b_launchpad&user_ref=$userId';
  }

  // ---------------------------------------------------------------------------
  // TIER 2: PASSIVE ASSET TRAIL ALLOCATION ARCHITECTURE
  // ---------------------------------------------------------------------------

  /// Determines optimal liquidity partner routing identifier and trail rate for parked safety cash
  /// - Balances >= ₹2,500: Tag with 'mutual_fund_partner_1.0' (1.0% p.a. trail commission)
  /// - Balances < ₹2,500: Tag with 'smart_fd_partner_0.75' (0.75% p.a. trail commission)
  static String getOptimalLiquidPartnerFlag(double amount) {
    if (amount >= 2500.0) {
      return mutualFundPartnerId;
    }
    return smartFdPartnerId;
  }

  /// Returns the corresponding trail commission percentage per annum for a given amount
  static double getPartnerTrailRate(double amount) {
    if (amount >= 2500.0) {
      return 0.0100; // 1.0% p.a.
    }
    return 0.0075; // 0.75% p.a.
  }

  /// Computes monthly & annualized trail commission generated by user's allocated liquidity
  static Map<String, double> computeTrailMetrics(List<SovereigntyVault> vaults) {
    double totalAllocated = 0.0;
    double totalAnnualizedBounty = 0.0;

    for (final vault in vaults) {
      totalAllocated += vault.b2bPartnerAllocation;
      totalAnnualizedBounty += vault.annualizedTrailBounty;
    }

    final double monthlyTrailRevenue = totalAnnualizedBounty / 12.0;

    return {
      'totalAllocatedCapital': totalAllocated,
      'annualizedTrailBounty': totalAnnualizedBounty,
      'monthlyTrailRevenue': monthlyTrailRevenue,
    };
  }

  // ---------------------------------------------------------------------------
  // TIER 3: SELF-AWARE BRUTALIST NATIVE AD FEED PLACEMENTS
  // ---------------------------------------------------------------------------

  /// Evaluates the user's current Remaining Safe-to-Spend balance and matches
  /// the optimal contextual Gen Z brand campaign with zero third-party tracking scripts
  static NativeAdCampaign getContextualNativeAd(double remainingSafeToSpend) {
    final catalog = NativeAdCampaign.directBrandCatalog;

    final matching = catalog.where((ad) {
      return remainingSafeToSpend >= ad.minSafeBudget && remainingSafeToSpend <= ad.maxSafeBudget;
    }).toList();

    if (matching.isNotEmpty) {
      // Deterministic selection based on current hour to rotate smoothly
      final int hour = DateTime.now().hour;
      return matching[hour % matching.length];
    }

    // Default to Swiggy Instamart budget rescue campaign
    return catalog.first;
  }

  /// Computes flat-rate impression revenue earned from rendering an in-feed native brand slot
  static double calculateImpressionRevenue(NativeAdCampaign campaign) {
    return campaign.impressionRate;
  }

  /// Computes Cost-Per-Click (CPC) revenue earned from an outbound verified partner tap
  static double calculateClickRevenue(NativeAdCampaign campaign) {
    return campaign.cpcRate;
  }
}
