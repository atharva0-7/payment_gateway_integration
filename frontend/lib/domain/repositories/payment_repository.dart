import '../../data/models/payment_entity.dart';
import '../../data/models/order_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';

abstract class PaymentRepository {
  Future<OrderEntity> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  });

  Future<PaymentEntity> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  });

  Future<PaymentEntity> capturePayment({
    required String paymentId,
    required int amount,
  });

  Future<PaymentEntity> getPaymentStatus(String paymentId);

  Stream<PaymentEntity> watchPaymentStatus(String paymentId);

  Future<bool> verifyWebhookSignature({
    required String payload,
    required String signature,
  });
}

abstract class PaymentConfigRepository {
  Future<Map<String, String>> getRazorpayCredentials();
  Future<bool> isMockModeEnabled();
  Future<String> getBaseUrl();
}
