class OrderEntity {
  final String id;
  final int amount;
  final String currency;
  final String receipt;
  final String status;
  final DateTime createdAt;
  final Map<String, dynamic>? notes;

  const OrderEntity({
    required this.id,
    required this.amount,
    required this.currency,
    required this.receipt,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  OrderEntity copyWith({
    String? id,
    int? amount,
    String? currency,
    String? receipt,
    String? status,
    DateTime? createdAt,
    Map<String, dynamic>? notes,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      receipt: receipt ?? this.receipt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
