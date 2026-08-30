/// Supabase Ledger Transactions Table Domain Model
class LedgerTransaction {
  final String id;
  final String userId;
  final double amount;
  final String gatewayHandle; // e.g. 'DOOM_INTERCEPT', 'UPI_AUTO_SYNC', 'MANUAL'
  final bool isInflow; // true = income/deposit, false = expense
  final bool wasDoomSpendIntercepted; // true = user intercepted impulsive spend
  final String category; // 'food', 'travel', 'rent', 'clothing', 'quick_commerce', 'side_gig', 'entertainment'
  final String? label;
  final String? monetizationSource; // e.g. 'smart_fd_partner_0.75%'
  final DateTime createdAt;

  const LedgerTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    this.gatewayHandle = 'MANUAL',
    this.isInflow = false,
    this.wasDoomSpendIntercepted = false,
    required this.category,
    this.label,
    this.monetizationSource,
    required this.createdAt,
  });

  factory LedgerTransaction.fromMap(Map<String, dynamic> map) => LedgerTransaction.fromJson(map);

  factory LedgerTransaction.fromJson(Map<String, dynamic> json) {
    return LedgerTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      gatewayHandle: json['gateway_handle'] as String? ??
          (json['was_doom_spend_intercepted'] == true ? 'DOOM_INTERCEPT' : 'MANUAL'),
      isInflow: json['is_inflow'] as bool? ?? false,
      wasDoomSpendIntercepted: json['was_doom_spend_intercepted'] as bool? ?? false,
      category: json['category'] as String? ?? 'food',
      label: json['label'] as String?,
      monetizationSource: json['monetization_source'] as String?,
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
      'amount': amount,
      'gateway_handle': gatewayHandle,
      'is_inflow': isInflow,
      'was_doom_spend_intercepted': wasDoomSpendIntercepted,
      'category': category,
      'label': label,
      'monetization_source': monetizationSource,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
