/// Gemini AI Weekly Expense Roast Model
class ExpenseRoast {
  final String id;
  final String title;
  final String roastPunchline;
  final String burnCategory;
  final double totalDoomSpent;
  final double totalIntercepted;
  final String suggestedPivot;
  final double spendingAuraHealthScore; // 0.0 to 1.0
  final DateTime createdAt;

  const ExpenseRoast({
    required this.id,
    required this.title,
    required this.roastPunchline,
    required this.burnCategory,
    required this.totalDoomSpent,
    required this.totalIntercepted,
    required this.suggestedPivot,
    required this.spendingAuraHealthScore,
    required this.createdAt,
  });

  factory ExpenseRoast.fromJson(Map<String, dynamic> json) {
    return ExpenseRoast(
      id: json['id'] as String? ?? 'roast_${DateTime.now().millisecondsSinceEpoch}',
      title: json['title'] as String? ?? 'Weekly Financial Reality Check',
      roastPunchline: json['roast_punchline'] as String? ??
          'You tapped Blinkit at 2 AM for chips like you were fighting for survival.',
      burnCategory: json['burn_category'] as String? ?? 'quick_commerce',
      totalDoomSpent: (json['total_doom_spent'] as num?)?.toDouble() ?? 0.0,
      totalIntercepted: (json['total_intercepted'] as num?)?.toDouble() ?? 0.0,
      suggestedPivot: json['suggested_pivot'] as String? ??
          'Move ₹1,500 into your Side-Hustle Launchpad before your next midnight craving.',
      spendingAuraHealthScore: (json['spending_aura_health_score'] as num?)?.toDouble() ?? 0.72,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'roast_punchline': roastPunchline,
      'burn_category': burnCategory,
      'total_doom_spent': totalDoomSpent,
      'total_intercepted': totalIntercepted,
      'suggested_pivot': suggestedPivot,
      'spending_aura_health_score': spendingAuraHealthScore,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
