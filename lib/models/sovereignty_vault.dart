/// Supabase Sovereignty Vaults Table Domain Model
class SovereigntyVault {
  final String id;
  final String userId;
  final String vaultType; // 'fof_vault' (Fund of Freedom), 'side_hustle_launchpad'
  final double currentBalance;
  final double targetAmount;
  final double b2bPartnerAllocation;
  final double partnerTrailRate; // e.g. 0.0075 for 0.75%
  final DateTime updatedAt;

  const SovereigntyVault({
    required this.id,
    required this.userId,
    required this.vaultType,
    required this.currentBalance,
    required this.targetAmount,
    this.b2bPartnerAllocation = 0.0,
    this.partnerTrailRate = 0.0075,
    required this.updatedAt,
  });

  /// Calculates months of survival runway secured based on user's monthly burn rate
  double calculateMonthsOfFreedom(double monthlyBurnRate) {
    if (monthlyBurnRate <= 0) return 0.0;
    return (currentBalance / monthlyBurnRate);
  }

  /// Calculates percentage to milestone target (0.0 to 1.0+)
  double get progressPercentage {
    if (targetAmount <= 0) return 0.0;
    return (currentBalance / targetAmount).clamp(0.0, 1.5);
  }

  /// Calculates annualized B2B trail commission captured from partner liquidity engines
  double get annualizedTrailBounty {
    return b2bPartnerAllocation * partnerTrailRate;
  }

  factory SovereigntyVault.fromMap(Map<String, dynamic> map) => SovereigntyVault.fromJson(map);

  factory SovereigntyVault.fromJson(Map<String, dynamic> json) {
    return SovereigntyVault(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vaultType: json['vault_type'] as String,
      currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
      targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0.0,
      b2bPartnerAllocation: (json['b2b_partner_allocation'] as num?)?.toDouble() ?? 0.0,
      partnerTrailRate: (json['partner_trail_rate'] as num?)?.toDouble() ?? 0.0075,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => toJson();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'vault_type': vaultType,
      'current_balance': currentBalance,
      'target_amount': targetAmount,
      'b2b_partner_allocation': b2bPartnerAllocation,
      'partner_trail_rate': partnerTrailRate,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  SovereigntyVault copyWith({
    double? currentBalance,
    double? targetAmount,
    double? b2bPartnerAllocation,
    double? partnerTrailRate,
    DateTime? updatedAt,
  }) {
    return SovereigntyVault(
      id: id,
      userId: userId,
      vaultType: vaultType,
      currentBalance: currentBalance ?? this.currentBalance,
      targetAmount: targetAmount ?? this.targetAmount,
      b2bPartnerAllocation: b2bPartnerAllocation ?? this.b2bPartnerAllocation,
      partnerTrailRate: partnerTrailRate ?? this.partnerTrailRate,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
