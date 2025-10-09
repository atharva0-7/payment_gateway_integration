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

class CustomerEntity {
  final String name;
  final String email;
  final String phone;

  const CustomerEntity({
    required this.name,
    required this.email,
    required this.phone,
  });

  CustomerEntity copyWith({String? name, String? email, String? phone}) {
    return CustomerEntity(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerEntity &&
        other.name == name &&
        other.email == email &&
        other.phone == phone;
  }

  @override
  int get hashCode => Object.hash(name, email, phone);
}

class PaymentMethodEntity {
  final String type;
  final String? cardNumber;
  final String? cardHolderName;
  final String? expiryMonth;
  final String? expiryYear;
  final String? cvv;
  final String? upiId;
  final String? bankCode;
  final String? wallet;

  const PaymentMethodEntity({
    required this.type,
    this.cardNumber,
    this.cardHolderName,
    this.expiryMonth,
    this.expiryYear,
    this.cvv,
    this.upiId,
    this.bankCode,
    this.wallet,
  });

  PaymentMethodEntity copyWith({
    String? type,
    String? cardNumber,
    String? cardHolderName,
    String? expiryMonth,
    String? expiryYear,
    String? cvv,
    String? upiId,
    String? bankCode,
    String? wallet,
  }) {
    return PaymentMethodEntity(
      type: type ?? this.type,
      cardNumber: cardNumber ?? this.cardNumber,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      expiryYear: expiryYear ?? this.expiryYear,
      cvv: cvv ?? this.cvv,
      upiId: upiId ?? this.upiId,
      bankCode: bankCode ?? this.bankCode,
      wallet: wallet ?? this.wallet,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethodEntity && other.type == type;
  }

  @override
  int get hashCode => type.hashCode;
}
