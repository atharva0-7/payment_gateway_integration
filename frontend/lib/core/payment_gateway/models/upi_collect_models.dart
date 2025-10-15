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

/// VPA validation response - Generic format for all payment gateways
class VpaValidationResponse {
  final bool success;
  final String vpa;
  final bool isValid;
  final String? payerName;
  final String? message;
  final String? errorCode;
  final String? gateway;

  const VpaValidationResponse({
    required this.success,
    required this.vpa,
    required this.isValid,
    this.payerName,
    this.message,
    this.errorCode,
    this.gateway,
  });

  factory VpaValidationResponse.fromJson(Map<String, dynamic> json) {
    return VpaValidationResponse(
      success: json['success'] ?? false,
      vpa: json['vpa'] ?? '',
      isValid: json['is_valid'] ?? false,
      payerName: json['payer_name'] ?? json['customer_name'], // Support both formats
      message: json['message'],
      errorCode: json['error_code'],
      gateway: json['gateway'],
    );
  }
}

/// UPI Collect response - Generic format for all payment gateways
class UpiCollectResponse {
  final bool success;
  final String? paymentId;
  final String? orderId;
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
  final String? gateway;
  final String? collectUrl;
  final Map<String, dynamic>? paymentData;
  final Map<String, dynamic>? rawResponse;

  const UpiCollectResponse({
    required this.success,
    this.paymentId,
    this.orderId,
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
    this.gateway,
    this.collectUrl,
    this.paymentData,
    this.rawResponse,
  });

  factory UpiCollectResponse.fromJson(Map<String, dynamic> json) {
    // Handle both generic format and legacy Razorpay format
    final data = json['data'] ?? json;
    final status = json['status'] ?? data['status'] ?? 'unknown';
    final isSuccess = json['success'] ?? false;

    return UpiCollectResponse(
      success: isSuccess,
      paymentId: json['payment_id'] ?? data['transaction_id'],
      orderId: json['order_id'] ?? data['order_id'],
      transactionId: json['transaction_id'] ?? data['transaction_id'],
      referenceId: json['reference_id'] ?? data['reference_id'],
      customerReference: json['customer_reference'] ?? data['customer_reference'],
      upiTransactionId: json['upi_transaction_id'] ?? data['upi_transaction_id'],
      amount: _parseAmount(json['amount'] ?? data['amount']),
      currency: json['currency'] ?? data['currency'] ?? 'INR',
      description: json['description'] ?? data['description'] ?? '',
      status: status,
      payerVpa: json['payer']?['vpa'] ?? data['vpa'] ?? data['payer_vpa'],
      payerName: json['payer']?['name'] ?? data['payer_name'],
      payeeVpa: json['payees']?.isNotEmpty == true 
          ? json['payees'][0]['vpa'] 
          : data['payee_vpa'],
      payeeName: json['payees']?.isNotEmpty == true 
          ? json['payees'][0]['name'] 
          : data['payee_name'],
      createdAt: _parseDateTime(json['created_at'] ?? data['created_at']),
      expireAt: _parseDateTime(json['expire_at'] ?? data['expire_at']),
      message: json['message'] ?? data['message'],
      errorCode: json['error_code'] ?? data['error_code'],
      gateway: json['gateway'] ?? data['gateway'],
      collectUrl: data['collect_url'],
      paymentData: data['payment_data'] ?? data['payu_form_data'],
      rawResponse: json,
    );
  }

  static int _parseAmount(dynamic amount) {
    if (amount is int) return amount;
    if (amount is String) return int.tryParse(amount) ?? 0;
    return 0;
  }

  static DateTime? _parseDateTime(dynamic timestamp) {
    if (timestamp == null) return null;
    
    if (timestamp is String) {
      // Try parsing ISO string first
      try {
        return DateTime.parse(timestamp);
      } catch (e) {
        // Fallback to timestamp parsing
        final ts = int.tryParse(timestamp);
        if (ts != null) {
          return DateTime.fromMillisecondsSinceEpoch(ts * 1000);
        }
      }
    } else if (timestamp is int) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    }
    
    return null;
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
