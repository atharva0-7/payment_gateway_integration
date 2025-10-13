/// UPI Collect payment models - Generic for all payment gateways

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

/// VPA validation request
class VpaValidationRequest {
  final String vpa;

  const VpaValidationRequest({required this.vpa});

  Map<String, dynamic> toJson() => {'vpa': vpa};
}

/// VPA validation response
class VpaValidationResponse {
  final bool success;
  final String vpa;
  final String? customerName;
  final String? message;
  final String? errorCode;

  const VpaValidationResponse({
    required this.success,
    required this.vpa,
    this.customerName,
    this.message,
    this.errorCode,
  });

  factory VpaValidationResponse.fromJson(Map<String, dynamic> json) {
    return VpaValidationResponse(
      success: json['success'] ?? false,
      vpa: json['vpa'] ?? '',
      customerName: json['customer_name'],
      message: json['message'],
      errorCode: json['error_code'],
    );
  }
}

/// UPI Collect response
class UpiCollectResponse {
  final bool success;
  final String? transactionId;
  final String? referenceId;
  final String? customerReference;
  final String? upiTransactionId;
  final int amount;
  final String currency;
  final String description;
  final String status;
  final String? payerVpa;
  final String? payerName;
  final String? payeeVpa;
  final String? payeeName;
  final DateTime? createdAt;
  final DateTime? expireAt;
  final String? message;
  final String? errorCode;
  final Map<String, dynamic>? rawResponse;

  const UpiCollectResponse({
    required this.success,
    this.transactionId,
    this.referenceId,
    this.customerReference,
    this.upiTransactionId,
    required this.amount,
    required this.currency,
    required this.description,
    required this.status,
    this.payerVpa,
    this.payerName,
    this.payeeVpa,
    this.payeeName,
    this.createdAt,
    this.expireAt,
    this.message,
    this.errorCode,
    this.rawResponse,
  });

  factory UpiCollectResponse.fromJson(Map<String, dynamic> json) {
    // Determine success based on presence of required fields
    final hasUpiTransactionId = json['upi_transaction_id'] != null;
    final status = json['status'] ?? 'unknown';
    final isSuccess = hasUpiTransactionId && status != 'failed';

    return UpiCollectResponse(
      success: json['success'] ?? isSuccess,
      transactionId: json['transaction_id'],
      referenceId: json['reference_id'],
      customerReference: json['customer_reference'],
      upiTransactionId: json['upi_transaction_id'],
      amount:
          (json['amount'] is int)
              ? json['amount']
              : (json['amount'] is String)
              ? int.tryParse(json['amount']) ?? 0
              : 0,
      currency: json['currency'] ?? 'INR',
      description: json['description'] ?? '',
      status: status,
      payerVpa: json['payer']?['vpa'],
      payerName: json['payer']?['name'],
      payeeVpa:
          json['payees']?.isNotEmpty == true ? json['payees'][0]['vpa'] : null,
      payeeName:
          json['payees']?.isNotEmpty == true ? json['payees'][0]['name'] : null,
      createdAt:
          json['created_at'] != null
              ? DateTime.fromMillisecondsSinceEpoch(
                (json['created_at'] is String
                        ? int.tryParse(json['created_at']) ?? 0
                        : json['created_at'] ?? 0) *
                    1000,
              )
              : null,
      expireAt:
          json['expire_at'] != null
              ? DateTime.fromMillisecondsSinceEpoch(
                (json['expire_at'] is String
                        ? int.tryParse(json['expire_at']) ?? 0
                        : json['expire_at'] ?? 0) *
                    1000,
              )
              : null,
      message: json['message'],
      errorCode: json['error_code'],
      rawResponse: json,
    );
  }
}

/// UPI Collect status
enum UpiCollectStatus { initiated, success, failed, expired, cancelled }

extension UpiCollectStatusExtension on UpiCollectStatus {
  String get value {
    switch (this) {
      case UpiCollectStatus.initiated:
        return 'initiated';
      case UpiCollectStatus.success:
        return 'success';
      case UpiCollectStatus.failed:
        return 'failed';
      case UpiCollectStatus.expired:
        return 'expired';
      case UpiCollectStatus.cancelled:
        return 'cancelled';
    }
  }

  static UpiCollectStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'initiated':
        return UpiCollectStatus.initiated;
      case 'success':
        return UpiCollectStatus.success;
      case 'failed':
        return UpiCollectStatus.failed;
      case 'expired':
        return UpiCollectStatus.expired;
      case 'cancelled':
        return UpiCollectStatus.cancelled;
      default:
        return UpiCollectStatus.failed;
    }
  }
}
