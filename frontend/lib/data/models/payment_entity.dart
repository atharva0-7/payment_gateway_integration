class PaymentEntity {
  final String id;
  final String orderId;
  final int amount;
  final String currency;
  final String status;
  final String method;
  final DateTime createdAt;
  final DateTime? capturedAt;
  final String? failedReason;
  final Map<String, dynamic>? metadata;

  const PaymentEntity({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.method,
    required this.createdAt,
    this.capturedAt,
    this.failedReason,
    this.metadata,
  });

  PaymentEntity copyWith({
    String? id,
    String? orderId,
    int? amount,
    String? currency,
    String? status,
    String? method,
    DateTime? createdAt,
    DateTime? capturedAt,
    String? failedReason,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentEntity(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      method: method ?? this.method,
      createdAt: createdAt ?? this.createdAt,
      capturedAt: capturedAt ?? this.capturedAt,
      failedReason: failedReason ?? this.failedReason,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
