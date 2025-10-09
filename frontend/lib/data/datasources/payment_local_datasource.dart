import 'dart:async';
import '../../domain/entities/payment_entity.dart';

abstract class PaymentLocalDataSource {
  Future<void> savePayment(PaymentEntity payment);
  Future<PaymentEntity?> getPayment(String paymentId);
  Future<List<PaymentEntity>> getAllPayments();
  Future<void> deletePayment(String paymentId);
  Future<void> clearAllPayments();
}

class PaymentLocalDataSourceImpl implements PaymentLocalDataSource {
  final Map<String, PaymentEntity> _payments = {};
  final StreamController<PaymentEntity> _paymentStreamController =
      StreamController<PaymentEntity>.broadcast();

  @override
  Future<void> savePayment(PaymentEntity payment) async {
    _payments[payment.id] = payment;
    _paymentStreamController.add(payment);
  }

  @override
  Future<PaymentEntity?> getPayment(String paymentId) async {
    return _payments[paymentId];
  }

  @override
  Future<List<PaymentEntity>> getAllPayments() async {
    return _payments.values.toList();
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    _payments.remove(paymentId);
  }

  @override
  Future<void> clearAllPayments() async {
    _payments.clear();
  }

  Stream<PaymentEntity> get paymentStream => _paymentStreamController.stream;

  void dispose() {
    _paymentStreamController.close();
  }
}
