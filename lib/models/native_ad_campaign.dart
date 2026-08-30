/// First-Party Self-Aware Brutalist Native Ad Campaign Model
/// ZERO external ad networks, zero cookies, 100% first-party direct brand partnerships
class NativeAdCampaign {
  final String id;
  final String brandName;
  final String categoryBadge; // e.g. 'QUICK-COMMERCE', 'TECH / HARDWARE', 'SAAS INFRA', 'BEVERAGE'
  final String headline;
  final String bodyCopy;
  final String? promoCode;
  final String ctaLabel;
  final String partnerUrl;
  final double minSafeBudget;
  final double maxSafeBudget;
  final double cpcRate; // e.g. ₹12.50 per verified outbound click
  final double impressionRate; // e.g. ₹2.00 per rendered impression

  const NativeAdCampaign({
    required this.id,
    required this.brandName,
    required this.categoryBadge,
    required this.headline,
    required this.bodyCopy,
    this.promoCode,
    required this.ctaLabel,
    required this.partnerUrl,
    required this.minSafeBudget,
    required this.maxSafeBudget,
    this.cpcRate = 12.50,
    this.impressionRate = 2.00,
  });

  /// Factory catalog of self-aware Gen Z native brand campaigns mapped to daily budget realities
  static List<NativeAdCampaign> get directBrandCatalog => [
        // 1. Negative / Critical Zone (<= ₹0 or <= ₹250)
        const NativeAdCampaign(
          id: 'swiggy_instamart_budget_saver',
          brandName: 'Swiggy Instamart',
          categoryBadge: 'SURVIVAL GROCERY',
          headline: 'SAFE DIAL IN THE RED? DON\'T ORDER TRASH.',
          bodyCopy:
              'You\'re running low on today\'s runway. Skip the ₹500 junk order and get a high-protein clean grocery pack delivered in 10 mins.',
          promoCode: 'DOOMSSAVE',
          ctaLabel: 'CLAIM ₹120 OFF ON INSTAMART →',
          partnerUrl: 'https://swiggy.com/instamart?utm_source=dooms_app&utm_campaign=safe_dial_rescue&code=DOOMSSAVE',
          minSafeBudget: -999999.0,
          maxSafeBudget: 250.0,
          cpcRate: 14.00,
          impressionRate: 2.50,
        ),
        const NativeAdCampaign(
          id: 'zepto_clean_eats',
          brandName: 'Zepto',
          categoryBadge: '10-MIN MEAL PREP',
          headline: 'BUDGET CRITICAL // COOK TONIGHT',
          bodyCopy:
              'Your daily spend ceiling is breached. Order fresh oats, eggs, and hydration essentials instead of takeout. Code DOOMS for ₹100 flat off.',
          promoCode: 'DOOMS',
          ctaLabel: 'OPEN ZEPTO RESCUE CART →',
          partnerUrl: 'https://zeptonow.com/?utm_source=dooms_app&promo=DOOMS',
          minSafeBudget: -999999.0,
          maxSafeBudget: 350.0,
          cpcRate: 12.50,
          impressionRate: 2.00,
        ),

        // 2. Moderate Runway Zone (₹250 to ₹650)
        const NativeAdCampaign(
          id: 'blue_tokai_artisan_brew',
          brandName: 'Blue Tokai Coffee',
          categoryBadge: 'DAILY FUEL',
          headline: 'DITCH THE ₹400 CAFE CUPS.',
          bodyCopy:
              'Brew specialty pour-overs at home for ₹35/cup and extend your Fund of Freedom runway by 2.4 months. Use code DOOMS for 15% off.',
          promoCode: 'DOOMS',
          ctaLabel: 'GRAB ARTISAN ROAST PACK →',
          partnerUrl: 'https://bluetokaicoffee.com/?utm_source=dooms_app&utm_medium=native_feed&discount=DOOMS',
          minSafeBudget: 250.0,
          maxSafeBudget: 650.0,
          cpcRate: 15.00,
          impressionRate: 2.20,
        ),
        const NativeAdCampaign(
          id: 'framer_creator_studio',
          brandName: 'Framer',
          categoryBadge: 'NO-CODE WEB',
          headline: 'SHIP YOUR SIDE-HUSTLE PORTFOLIO.',
          bodyCopy:
              'Design and publish lightning-fast interactive landing pages at 120fps with zero code. Get 3 months free on the DOOMS Creator annual pass.',
          promoCode: 'DOOMSCREATOR',
          ctaLabel: 'LAUNCH ON FRAMER →',
          partnerUrl: 'https://framer.com/?via=dooms',
          minSafeBudget: 300.0,
          maxSafeBudget: 650.0,
          cpcRate: 25.00,
          impressionRate: 3.50,
        ),

        // 3. Healthy Cashflow Zone (> ₹650)
        const NativeAdCampaign(
          id: 'nothing_tech_audio',
          brandName: 'Nothing Tech',
          categoryBadge: 'HARDWARE UPGRADE',
          headline: 'RUNWAY LOOKING HEALTHY // UPGRADE YOUR AUDIO',
          bodyCopy:
              'Daily dial is in the green. Level up your focus sessions with Nothing Ear (a) featuring 45dB Smart ANC and Hi-Res Audio on Amazon.',
          promoCode: 'NOTHINGDOOMS',
          ctaLabel: 'GET ON AMAZON INDIA →',
          partnerUrl: 'https://www.amazon.in/s?k=Nothing+Ear+a&tag=dooms-21',
          minSafeBudget: 650.0,
          maxSafeBudget: 999999.0,
          cpcRate: 18.00,
          impressionRate: 2.80,
        ),
        const NativeAdCampaign(
          id: 'claude_pro_annual',
          brandName: 'Claude AI',
          categoryBadge: 'AI INFRASTRUCTURE',
          headline: 'MULTIPLY YOUR FREELANCE OUTPUT 5X.',
          bodyCopy:
              'Upgrade to Claude 3.5 Sonnet Pro for deep coding, automated copywriting, and rapid micro-SaaS prototyping.',
          promoCode: 'DOOMSPRO',
          ctaLabel: 'CLAIM CLAUDE PRO ACCESS →',
          partnerUrl: 'https://anthropic.com/claude?ref=dooms_pro',
          minSafeBudget: 500.0,
          maxSafeBudget: 999999.0,
          cpcRate: 30.00,
          impressionRate: 4.00,
        ),
      ];
}
