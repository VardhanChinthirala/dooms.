import 'launchpad_item.dart';

/// Type category of the synthesized financial target
enum FinancialTargetType {
  business,      // Target 1 (Business/Startup Venture with B2B BOM and affiliate bounties)
  futureWealth,  // Target 2 (Future Wealth / Personal AI CFO with SEBI Liquid MFs, Smart FDs & trail commissions)
}

/// Domain Model for Concurrent Dynamic Financial Targets in Launchpad
class FinancialTarget {
  final String id;
  final String userId;
  final String title;
  final String userPrompt;
  final FinancialTargetType targetType;
  final String timelineRoadmap;
  final double targetPriceCeiling;
  final double currentAllocated;
  final List<LaunchpadItem> items;
  final DateTime createdAt;

  const FinancialTarget({
    required this.id,
    required this.userId,
    required this.title,
    required this.userPrompt,
    required this.targetType,
    required this.timelineRoadmap,
    required this.targetPriceCeiling,
    this.currentAllocated = 0.0,
    required this.items,
    required this.createdAt,
  });

  /// Computes the total calculated cost from the list of items
  double get totalCalculatedCost {
    return items.fold(0.0, (sum, item) => sum + item.estimatedCost);
  }

  /// Computes the completed/purchased cost from checked items
  double get completedCost {
    return items
        .where((item) => item.isChecked)
        .fold(0.0, (sum, item) => sum + item.estimatedCost);
  }

  /// Target progress percentage clamped between 0.0 and 1.0
  double get progress {
    final ceiling = targetPriceCeiling > 0 ? targetPriceCeiling : totalCalculatedCost;
    if (ceiling <= 0) return 0.0;
    return (currentAllocated / ceiling).clamp(0.0, 1.0);
  }

  /// Checks if the target is completely funded
  bool get isFullyFunded => progress >= 1.0;

  factory FinancialTarget.fromMap(Map<String, dynamic> json) => FinancialTarget.fromJson(json);
  Map<String, dynamic> toMap() => toJson();

  factory FinancialTarget.fromJson(Map<String, dynamic> json) {
    return FinancialTarget(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? 'default_user',
      title: json['title'] as String? ?? 'FINANCIAL TARGET',
      userPrompt: json['user_prompt'] as String? ?? '',
      targetType: json['target_type'] == 'future_wealth'
          ? FinancialTargetType.futureWealth
          : FinancialTargetType.business,
      timelineRoadmap: json['timeline_roadmap'] as String? ?? '3-6 Months Milestones',
      targetPriceCeiling: (json['target_price_ceiling'] as num?)?.toDouble() ?? 0.0,
      currentAllocated: (json['current_allocated'] as num?)?.toDouble() ?? 0.0,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => LaunchpadItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'user_prompt': userPrompt,
      'target_type': targetType == FinancialTargetType.futureWealth ? 'future_wealth' : 'business',
      'timeline_roadmap': timelineRoadmap,
      'target_price_ceiling': targetPriceCeiling,
      'current_allocated': currentAllocated,
      'items': items.map((i) => i.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  FinancialTarget copyWith({
    String? title,
    String? userPrompt,
    FinancialTargetType? targetType,
    String? timelineRoadmap,
    double? targetPriceCeiling,
    double? currentAllocated,
    List<LaunchpadItem>? items,
  }) {
    return FinancialTarget(
      id: id,
      userId: userId,
      title: title ?? this.title,
      userPrompt: userPrompt ?? this.userPrompt,
      targetType: targetType ?? this.targetType,
      timelineRoadmap: timelineRoadmap ?? this.timelineRoadmap,
      targetPriceCeiling: targetPriceCeiling ?? this.targetPriceCeiling,
      currentAllocated: currentAllocated ?? this.currentAllocated,
      items: items ?? this.items,
      createdAt: createdAt,
    );
  }
}
