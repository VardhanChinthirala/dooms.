/// Supabase Launchpad Checklist Table Domain Model
/// Tracks hardware & SaaS tooling targets with native affiliate monetization attribution
class LaunchpadItem {
  final String id;
  final String userId;
  final String itemName;
  final String category; // 'hardware', 'saas', 'cloud', 'audio_gear'
  final double estimatedCost;
  final bool isChecked;
  final String? affiliateLink;
  final double bountyPayoutRate; // e.g. 5.0 for 5% affiliate bounty
  final String? recommendedPlatform; // 'Amazon India', 'Adobe India', 'Hostinger', 'Claude AI', 'AWS', etc.
  final DateTime createdAt;

  const LaunchpadItem({
    required this.id,
    required this.userId,
    required this.itemName,
    this.category = 'hardware',
    required this.estimatedCost,
    this.isChecked = false,
    this.affiliateLink,
    this.bountyPayoutRate = 5.0,
    this.recommendedPlatform,
    required this.createdAt,
  });

  /// Computes estimated inbound monetization bounty if user purchases through affiliate link
  double get estimatedAffiliateBounty {
    return (estimatedCost * (bountyPayoutRate / 100.0));
  }

  factory LaunchpadItem.fromMap(Map<String, dynamic> map) => LaunchpadItem.fromJson(map);

  factory LaunchpadItem.fromJson(Map<String, dynamic> json) {
    return LaunchpadItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemName: json['item_name'] as String,
      category: json['category'] as String? ?? 'hardware',
      estimatedCost: (json['estimated_cost'] as num?)?.toDouble() ?? 0.0,
      isChecked: json['is_checked'] as bool? ?? false,
      affiliateLink: json['affiliate_link'] as String?,
      bountyPayoutRate: (json['bounty_payout_rate'] as num?)?.toDouble() ?? 5.0,
      recommendedPlatform: json['recommended_platform'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => toJson();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_name': itemName,
      'category': category,
      'estimated_cost': estimatedCost,
      'is_checked': isChecked,
      'affiliate_link': affiliateLink,
      'bounty_payout_rate': bountyPayoutRate,
      'recommended_platform': recommendedPlatform,
    };
  }

  LaunchpadItem copyWith({
    String? itemName,
    String? category,
    double? estimatedCost,
    bool? isChecked,
    String? affiliateLink,
    double? bountyPayoutRate,
    String? recommendedPlatform,
  }) {
    return LaunchpadItem(
      id: id,
      userId: userId,
      itemName: itemName ?? this.itemName,
      category: category ?? this.category,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      isChecked: isChecked ?? this.isChecked,
      affiliateLink: affiliateLink ?? this.affiliateLink,
      bountyPayoutRate: bountyPayoutRate ?? this.bountyPayoutRate,
      recommendedPlatform: recommendedPlatform ?? this.recommendedPlatform,
      createdAt: createdAt,
    );
  }
}
