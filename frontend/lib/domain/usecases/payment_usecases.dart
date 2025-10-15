import '../../data/models/payment_entity.dart';
import '../../data/models/order_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../repositories/payment_repository.dart';

class CreateOrderUseCase {
  final PaymentRepository _repository;

  CreateOrderUseCase(this._repository);

  Future<OrderEntity> call({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    return await _repository.createOrder(
      amount: amount,
      currency: currency,
      receipt: receipt,
      notes: notes,
    );
  }
}

class CreatePaymentUseCase {
  final PaymentRepository _repository;

  CreatePaymentUseCase(this._repository);

  Future<PaymentEntity> call({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) async {
    return await _repository.createPayment(
      orderId: orderId,
      amount: amount,
      currency: currency,
      paymentMethod: paymentMethod,
      customer: customer,
    );
  }
}

class CapturePaymentUseCase {
  final PaymentRepository _repository;

  CapturePaymentUseCase(this._repository);

  Future<PaymentEntity> call({
    required String paymentId,
    required int amount,
  }) async {
    return await _repository.capturePayment(
      paymentId: paymentId,
      amount: amount,
    );
  }
}

class GetPaymentStatusUseCase {
  final PaymentRepository _repository;

  GetPaymentStatusUseCase(this._repository);

  Future<PaymentEntity> call(String paymentId) async {
    return await _repository.getPaymentStatus(paymentId);
  }
}

class WatchPaymentStatusUseCase {
  final PaymentRepository _repository;

  WatchPaymentStatusUseCase(this._repository);

  Stream<PaymentEntity> call(String paymentId) {
    return _repository.watchPaymentStatus(paymentId);
  }
}

class VerifyWebhookUseCase {
  final PaymentRepository _repository;

  VerifyWebhookUseCase(this._repository);

  Future<bool> call({
    required String payload,
    required String signature,
  }) async {
    return await _repository.verifyWebhookSignature(
      payload: payload,
      signature: signature,
    );
  }
}
