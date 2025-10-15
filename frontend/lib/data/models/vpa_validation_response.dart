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
      payerName:
          json['payer_name'] ?? json['customer_name'], // Support both formats
      message: json['message'],
      errorCode: json['error_code'],
      gateway: json['gateway'],
    );
  }
}
