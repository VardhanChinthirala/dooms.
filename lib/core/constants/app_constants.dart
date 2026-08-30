/// dooms. Core App Constants & Configuration
class AppConstants {
  // Supabase Configuration Keys (Fallback / Environment default)
  static const String defaultSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String defaultSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String supabaseUrl = defaultSupabaseUrl;
  static const String supabaseAnonKey = defaultSupabaseAnonKey;

  // Gemini API Configuration Key (Fallback / Environment default)
  static const String defaultGeminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String geminiApiKey = defaultGeminiApiKey;

  // Behavioral Engine Defaults
  static const double defaultSurvivalBurnRate = 15000.00; // INR / month
  static const double minimumSurvivalBurnRate = 5000.00;
  static const double maximumSurvivalBurnRate = 150000.00;

  // Milestone Defaults
  static const double defaultFreedomMonthsTarget = 6.0;
  static const double defaultLaunchpadTarget = 120000.00; // INR

  // B2B Monetization Parameters
  static const double b2bLiquidReserveTrailRateMin = 0.005; // 0.5% p.a.
  static const double b2bLiquidReserveTrailRateMax = 0.010; // 1.0% p.a.
  static const double b2bDefaultAffiliateRate = 0.05; // 5.0%

  // Transaction Categories (Restricted Enums for Gemini AI JSON Parser)
  static const List<String> validCategories = [
    'food',
    'travel',
    'rent',
    'clothing',
    'quick_commerce',
    'side_gig',
    'entertainment',
  ];

  // Income Archetypes
  static const Map<String, String> incomeArchetypes = {
    'fixed_salary': 'Fixed Monthly Salary (Corporate/Tech)',
    'freelance_gig': 'Freelance / Creator Gig Economy',
    'pocket_money': 'Allowance / Student Pocket Capital',
  };

  // Doom-Spending Vulnerabilities
  static const Map<String, String> vulnerabilities = {
    'quick_commerce': 'Quick-Commerce Cravings (Zepto / Blinkit / Instamart)',
    'fashion_drops': 'Midnight Drops & Hype Apparel (SNKRS / Zara / Uniqlo)',
    'dining_delivery': 'Dopamine Delivery Apps (Swiggy / Zomato / Starbucks)',
  };

  // Financial Alter-Ego Personas
  static const Map<String, String> alterEgos = {
    'hypebeast_spender': 'Hypebeast Spender (Impulsive aesthetic thrill seeker)',
    'ultimate_saver': 'Ultimate Saver (Frugal hermit hoarding liquidity)',
    'chaos_king': 'Chaos King (Unpredictable high-variance capital deployer)',
  };
}
