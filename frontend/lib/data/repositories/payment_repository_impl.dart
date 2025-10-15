import 'dart:async';
import '../models/payment_entity.dart';
import '../models/order_entity.dart';
import '../models/payment_method_entity.dart';
import '../models/customer_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_datasource_v2.dart';
import '../datasources/payment_local_datasource.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource _remoteDataSource;
  final PaymentLocalDataSource _localDataSource;

  PaymentRepositoryImpl({
    required PaymentRemoteDataSource remoteDataSource,
    required PaymentLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  @override
  Future<OrderEntity> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    try {
      return await _remoteDataSource.createOrder(
        amount: amount,
        currency: currency,
        receipt: receipt,
        notes: notes,
      );
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  @override
  Future<PaymentEntity> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) async {
    try {
      final payment = await _remoteDataSource.createPayment(
        orderId: orderId,
        amount: amount,
        currency: currency,
        paymentMethod: paymentMethod,
        customer: customer,
      );

      // Save to local storage
      await _localDataSource.savePayment(payment);

      return payment;
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  @override
  Future<PaymentEntity> capturePayment({
    required String paymentId,
    required int amount,
  }) async {
    try {
      final payment = await _remoteDataSource.capturePayment(
        paymentId: paymentId,
        amount: amount,
      );

      // Update local storage
      await _localDataSource.savePayment(payment);

      return payment;
    } catch (e) {
      throw Exception('Failed to capture payment: $e');
    }
  }

  @override
  Future<PaymentEntity> getPaymentStatus(String paymentId) async {
    try {
      // First try to get from local storage
      final localPayment = await _localDataSource.getPayment(paymentId);
      if (localPayment != null) {
        return localPayment;
      }

      // If not found locally, fetch from remote
      final payment = await _remoteDataSource.getPaymentStatus(paymentId);

      // Save to local storage
      await _localDataSource.savePayment(payment);

      return payment;
    } catch (e) {
      throw Exception('Failed to get payment status: $e');
    }
  }

  @override
  Stream<PaymentEntity> watchPaymentStatus(String paymentId) async* {
    // Poll payment status every 5 seconds
    while (true) {
      try {
        final payment = await getPaymentStatus(paymentId);
        yield payment;

        // Stop polling if payment is in final state
        if (payment.status == 'captured' ||
            payment.status == 'failed' ||
            payment.status == 'cancelled') {
          break;
        }

        // Poll every 5 seconds
        await Future.delayed(const Duration(seconds: 5));
      } catch (e) {
        yield PaymentEntity(
          id: paymentId,
          orderId: '',
          amount: 0,
          currency: 'INR',
          status: 'error',
          method: '',
          createdAt: DateTime.now(),
          failedReason: 'Error polling payment status: $e',
        );
        break;
      }
    }
  }

  @override
  Future<bool> verifyWebhookSignature({
    required String payload,
    required String signature,
  }) async {
    try {
      return await _remoteDataSource.verifyWebhookSignature(
        payload: payload,
        signature: signature,
      );
    } catch (e) {
      return false;
    }
  }
}
