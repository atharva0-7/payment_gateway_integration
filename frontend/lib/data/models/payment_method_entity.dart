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
