/// UPI Collect request data
class UpiCollectRequest {
  final String vpa; // Virtual Payment Address
  final int amount;
  final String currency;
  final String description;
  final String? referenceId;
  final String? customerReference;
  final Map<String, dynamic>? metadata;
  final DateTime? expireAt;

  const UpiCollectRequest({
    required this.vpa,
    required this.amount,
    required this.currency,
    required this.description,
    this.referenceId,
    this.customerReference,
    this.metadata,
    this.expireAt,
  });

  Map<String, dynamic> toJson() => {
    'vpa': vpa,
    'amount': amount,
    'currency': currency,
    'description': description,
    if (referenceId != null) 'reference_id': referenceId,
    if (customerReference != null) 'customer_reference': customerReference,
    if (metadata != null) 'metadata': metadata,
    if (expireAt != null) 'expire_at': expireAt!.millisecondsSinceEpoch ~/ 1000,
  };
}
