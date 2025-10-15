import 'package:flutter/foundation.dart';
import '../../data/models/payment_entity.dart';
import '../../data/models/order_entity.dart';
import '../../data/models/payment_method_entity.dart';
import '../../data/models/customer_entity.dart';
import '../../domain/usecases/payment_usecases.dart';

class PaymentProvider extends ChangeNotifier {
  final CreateOrderUseCase _createOrderUseCase;
  final CreatePaymentUseCase _createPaymentUseCase;
  final CapturePaymentUseCase _capturePaymentUseCase;
  final GetPaymentStatusUseCase _getPaymentStatusUseCase;
  final WatchPaymentStatusUseCase _watchPaymentStatusUseCase;

  PaymentProvider({
    required CreateOrderUseCase createOrderUseCase,
    required CreatePaymentUseCase createPaymentUseCase,
    required CapturePaymentUseCase capturePaymentUseCase,
    required GetPaymentStatusUseCase getPaymentStatusUseCase,
    required WatchPaymentStatusUseCase watchPaymentStatusUseCase,
  }) : _createOrderUseCase = createOrderUseCase,
       _createPaymentUseCase = createPaymentUseCase,
       _capturePaymentUseCase = capturePaymentUseCase,
       _getPaymentStatusUseCase = getPaymentStatusUseCase,
       _watchPaymentStatusUseCase = watchPaymentStatusUseCase;

  // State
  bool _isLoading = false;
  String? _error;
  OrderEntity? _currentOrder;
  PaymentEntity? _currentPayment;
  String _statusMessage = 'Ready to process payment';

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  OrderEntity? get currentOrder => _currentOrder;
  PaymentEntity? get currentPayment => _currentPayment;
  String get statusMessage => _statusMessage;

  // Actions
  Future<void> createOrder({
    required int amount,
    required String currency,
    required String receipt,
    Map<String, dynamic>? notes,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentOrder = await _createOrderUseCase.call(
        amount: amount,
        currency: currency,
        receipt: receipt,
        notes: notes,
      );
      _statusMessage = 'Order created successfully';
      notifyListeners();
    } catch (e) {
      _setError('Failed to create order: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createPayment({
    required String orderId,
    required int amount,
    required String currency,
    required PaymentMethodEntity paymentMethod,
    CustomerEntity? customer,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentPayment = await _createPaymentUseCase.call(
        orderId: orderId,
        amount: amount,
        currency: currency,
        paymentMethod: paymentMethod,
        customer: customer,
      );
      _statusMessage = 'Payment created successfully';
      notifyListeners();
    } catch (e) {
      _setError('Failed to create payment: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> capturePayment({
    required String paymentId,
    required int amount,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentPayment = await _capturePaymentUseCase.call(
        paymentId: paymentId,
        amount: amount,
      );
      _statusMessage = 'Payment captured successfully';
      notifyListeners();
    } catch (e) {
      _setError('Failed to capture payment: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getPaymentStatus(String paymentId) async {
    _setLoading(true);
    _clearError();

    try {
      _currentPayment = await _getPaymentStatusUseCase.call(paymentId);
      _statusMessage = 'Payment status: ${_currentPayment!.status}';
      notifyListeners();
    } catch (e) {
      _setError('Failed to get payment status: $e');
    } finally {
      _setLoading(false);
    }
  }

  Stream<PaymentEntity> watchPaymentStatus(String paymentId) {
    return _watchPaymentStatusUseCase.call(paymentId);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    _statusMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearState() {
    _isLoading = false;
    _error = null;
    _currentOrder = null;
    _currentPayment = null;
    _statusMessage = 'Ready to process payment';
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
