class PaymentResult {
  final bool success;
  final String paymentId;
  final String orderId;
  final String signature;
  final String message;

  PaymentResult({
    required this.success,
    required this.paymentId,
    required this.orderId,
    required this.signature,
    required this.message,
  });
}
