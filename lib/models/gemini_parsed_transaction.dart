/// Structured JSON Model Returned by Google Gemini 1.5 Flash Engine
class GeminiParsedTransaction {
  final double amount;
  final bool isInflow;
  final bool wasDoomSpendIntercepted;
  final String category; // 'food'|'travel'|'rent'|'utilities'|'entertainment'|'quick_commerce'|'side_gig'|'clothing'
  final String label;

  const GeminiParsedTransaction({
    required this.amount,
    required this.isInflow,
    required this.wasDoomSpendIntercepted,
    required this.category,
    required this.label,
  });

  factory GeminiParsedTransaction.fromJson(Map<String, dynamic> json) {
    // Normalization & category fallbacks
    final rawCategory = (json['category'] as String? ?? 'food').toLowerCase().trim();
    const validCategories = [
      'food',
      'travel',
      'rent',
      'utilities',
      'clothing',
      'quick_commerce',
      'side_gig',
      'entertainment'
    ];
    final sanitizedCategory = validCategories.contains(rawCategory) ? rawCategory : 'food';

    return GeminiParsedTransaction(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      isInflow: json['is_inflow'] as bool? ?? false,
      wasDoomSpendIntercepted: json['was_doom_spend_intercepted'] as bool? ?? false,
      category: sanitizedCategory,
      label: json['label'] as String? ?? 'Unnamed Transaction',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'is_inflow': isInflow,
      'was_doom_spend_intercepted': wasDoomSpendIntercepted,
      'category': category,
      'label': label,
    };
  }
}
