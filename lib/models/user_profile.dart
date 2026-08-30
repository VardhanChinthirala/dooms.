/// Supabase Profiles Table Domain Model
class UserProfile {
  final String id;
  final String fullName;
  final String incomeStyle; // 'fixed_salary', 'freelance_gig', 'pocket_money'
  final String financialPersona; // 'hypebeast_spender', 'ultimate_saver', 'chaos_king'
  final String doomSpendVulnerability; // 'quick_commerce', 'fashion_drops', 'dining_delivery'
  final double monthlyIncome; // Monthly INR Ingestion Value (Salary/Income)
  final double monthlySavingsTarget; // Target Monthly Cushion (How much to save)
  final double survivalBurnRate; // Monthly INR survival cost
  final double? dailySpendingEnvelope; // Optional custom daily envelope in INR
  final bool isEnvelopeConfigured;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.incomeStyle,
    required this.financialPersona,
    required this.doomSpendVulnerability,
    this.monthlyIncome = 50000.0,
    this.monthlySavingsTarget = 15000.0,
    required this.survivalBurnRate,
    this.dailySpendingEnvelope,
    this.isEnvelopeConfigured = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile.fromJson(map);

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final double? dailyEnv = (json['daily_spending_envelope'] as num?)?.toDouble() ??
        (json['dailySpendingEnvelope'] as num?)?.toDouble();
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ??
          json['fullName'] as String? ??
          'Sovereign Operator',
      incomeStyle: json['income_style'] as String? ??
          json['incomeStyle'] as String? ??
          'fixed_salary',
      financialPersona: json['financial_persona'] as String? ??
          json['financialPersona'] as String? ??
          'hypebeast_spender',
      doomSpendVulnerability: json['doom_spend_vulnerability'] as String? ??
          json['doomSpendVulnerability'] as String? ??
          'quick_commerce',
      monthlyIncome: (json['monthly_income'] as num?)?.toDouble() ??
          (json['monthlyIncome'] as num?)?.toDouble() ??
          50000.0,
      monthlySavingsTarget: (json['monthly_savings_target'] as num?)?.toDouble() ??
          (json['monthlySavingsTarget'] as num?)?.toDouble() ??
          15000.0,
      survivalBurnRate: (json['survival_burn_rate'] as num?)?.toDouble() ??
          (json['survivalBurnRate'] as num?)?.toDouble() ??
          15000.0,
      dailySpendingEnvelope: dailyEnv,
      isEnvelopeConfigured: json['is_envelope_configured'] as bool? ??
          json['isEnvelopeConfigured'] as bool? ??
          (dailyEnv != null && dailyEnv > 0),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : (json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now()),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : (json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'] as String)
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() => toJson();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'income_style': incomeStyle,
      'financial_persona': financialPersona,
      'doom_spend_vulnerability': doomSpendVulnerability,
      'monthly_income': monthlyIncome,
      'monthly_savings_target': monthlySavingsTarget,
      'survival_burn_rate': survivalBurnRate,
      'daily_spending_envelope': dailySpendingEnvelope,
      'is_envelope_configured': isEnvelopeConfigured,
      'created_at': createdAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? incomeStyle,
    String? financialPersona,
    String? doomSpendVulnerability,
    double? monthlyIncome,
    double? monthlySavingsTarget,
    double? survivalBurnRate,
    double? dailySpendingEnvelope,
    bool? isEnvelopeConfigured,
    bool clearDailyEnvelope = false,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      incomeStyle: incomeStyle ?? this.incomeStyle,
      financialPersona: financialPersona ?? this.financialPersona,
      doomSpendVulnerability: doomSpendVulnerability ?? this.doomSpendVulnerability,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlySavingsTarget: monthlySavingsTarget ?? this.monthlySavingsTarget,
      survivalBurnRate: survivalBurnRate ?? this.survivalBurnRate,
      dailySpendingEnvelope: clearDailyEnvelope ? null : (dailySpendingEnvelope ?? this.dailySpendingEnvelope),
      isEnvelopeConfigured: isEnvelopeConfigured ?? this.isEnvelopeConfigured,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
