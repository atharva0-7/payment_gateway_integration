import 'package:flutter/foundation.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../core/payment_gateway/payment_gateway_manager.dart'
    as gateway_manager;
import '../../domain/entities/payment_entity.dart';

/// Payment Gateway Provider for managing multiple payment gateways
class PaymentGatewayProvider extends ChangeNotifier {
  final gateway_manager.PaymentGatewayManager _gatewayManager;

  // State
  List<PaymentGatewayConfig> _availableGateways = [];
  bool _isLoading = false;
  String? _error;
  PaymentGatewayType? _selectedGateway;
  PaymentEntity? _currentPayment;
  bool _isProcessingPayment = false;

  PaymentGatewayProvider(this._gatewayManager);

  // Getters
  List<PaymentGatewayConfig> get availableGateways => _availableGateways;
  bool get isLoading => _isLoading;
  String? get error => _error;
  PaymentGatewayType? get selectedGateway => _selectedGateway;
  PaymentEntity? get currentPayment => _currentPayment;
  bool get isProcessingPayment => _isProcessingPayment;

  /// Initialize all payment gateways
  Future<void> initializeGateways() async {
    _setLoading(true);
    _clearError();

    try {
      await _gatewayManager.initializeAll();
      final gateways = _gatewayManager.getAllGateways();

      _availableGateways = gateways.map((gateway) => gateway.config).toList();
      notifyListeners();
    } catch (e) {
      _setError('Failed to initialize payment gateways: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Select a payment gateway
  void selectGateway(PaymentGatewayType gatewayType) {
    _selectedGateway = gatewayType;
    notifyListeners();
  }

  /// Get gateway by type
  PaymentGatewayInterface? getGateway(PaymentGatewayType type) {
    try {
      return _gatewayManager.getGateway(type);
    } catch (e) {
      _setError('Gateway not available: $e');
      return null;
    }
  }

  /// Create payment order
  Future<PaymentResponse?> createOrder({
    required int amount,
    required String currency,
    required String description,
    Map<String, dynamic>? metadata,
  }) async {
    if (_selectedGateway == null) {
      _setError('No payment gateway selected');
      return null;
    }

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return null;

    _setLoading(true);
    _clearError();

    try {
      final response = await gateway.createOrder(
        amount: amount,
        currency: currency,
        description: description,
        metadata: metadata,
      );

      if (response.success) {
        return response;
      } else {
        _setError(response.message ?? 'Failed to create order');
        return null;
      }
    } catch (e) {
      _setError('Error creating order: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Process payment
  Future<PaymentResponse?> processPayment({
    required String orderId,
    required int amount,
    required String currency,
    required String description,
    required PaymentMethodType method,
    Map<String, dynamic>? customer,
    String? upiId,
    String? bankCode,
  }) async {
    if (_selectedGateway == null) {
      _setError('No payment gateway selected');
      return null;
    }

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return null;

    _setProcessingPayment(true);
    _clearError();

    try {
      final paymentRequest = PaymentRequest(
        orderId: orderId,
        amount: amount,
        currency: currency,
        description: description,
        method: method,
        customer: customer,
        upiId: upiId,
        bankCode: bankCode,
      );

      final response = await gateway.processPayment(paymentRequest);

      if (response.success) {
        // Create payment entity for state management
        _currentPayment = PaymentEntity(
          id: response.paymentId ?? '',
          orderId: response.orderId ?? '',
          amount: amount,
          currency: currency,
          status: response.status.name,
          method: method.name,
          createdAt: DateTime.now(),
          capturedAt:
              response.status == PaymentStatus.captured ? DateTime.now() : null,
          metadata: {
            'message': response.message ?? 'Payment successful',
            'gateway': _selectedGateway!.name,
          },
        );
        notifyListeners();
        return response;
      } else {
        _setError(response.message ?? 'Payment failed');
        return null;
      }
    } catch (e) {
      _setError('Error processing payment: $e');
      return null;
    } finally {
      _setProcessingPayment(false);
    }
  }

  /// Create UPI collect request
  Future<UpiCollectResponse?> createUpiCollectRequest({
    required String upiId,
    required int amount,
    required String currency,
    required String description,
    String? merchantId,
    String? merchantName,
    Map<String, dynamic>? metadata,
  }) async {
    if (_selectedGateway == null) {
      _setError('No payment gateway selected');
      return null;
    }

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return null;

    _setLoading(true);
    _clearError();

    try {
      final request = UpiCollectRequest(
        upiId: upiId,
        amount: amount,
        currency: currency,
        description: description,
        merchantId: merchantId,
        merchantName: merchantName,
        metadata: metadata,
      );

      // UPI Collect is handled by UpiCollectService, not through gateway interface
      throw UnsupportedError(
        'UPI Collect should be handled through UpiCollectService',
      );
    } catch (e) {
      _setError('Error creating UPI collect request: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Verify UPI ID
  Future<bool> verifyUpiId(String upiId) async {
    if (_selectedGateway == null) return false;

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return false;

    try {
      return await gateway.verifyUpiId(upiId);
    } catch (e) {
      _setError('Error verifying UPI ID: $e');
      return false;
    }
  }

  /// Get payment status
  Future<PaymentResponse?> getPaymentStatus(String paymentId) async {
    if (_selectedGateway == null) {
      _setError('No payment gateway selected');
      return null;
    }

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return null;

    _setLoading(true);
    _clearError();

    try {
      final response = await gateway.getPaymentStatus(paymentId);
      return response;
    } catch (e) {
      _setError('Error getting payment status: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Handle payment callback
  Future<PaymentResponse?> handleCallback(
    Map<String, dynamic> callbackData,
  ) async {
    if (_selectedGateway == null) {
      _setError('No payment gateway selected');
      return null;
    }

    final gateway = getGateway(_selectedGateway!);
    if (gateway == null) return null;

    try {
      final response = await gateway.handleCallback(callbackData);

      if (response.success) {
        // Update current payment
        _currentPayment = PaymentEntity(
          id: response.paymentId ?? '',
          orderId: response.orderId ?? '',
          amount: _currentPayment?.amount ?? 0,
          currency: _currentPayment?.currency ?? 'INR',
          status: response.status.name,
          method: _currentPayment?.method ?? 'upi',
          createdAt: _currentPayment?.createdAt ?? DateTime.now(),
          capturedAt:
              response.status == PaymentStatus.captured ? DateTime.now() : null,
          metadata: {
            'message': response.message ?? 'Payment successful',
            'gateway': _selectedGateway!.name,
          },
        );
        notifyListeners();
      }

      return response;
    } catch (e) {
      _setError('Error handling callback: $e');
      return null;
    }
  }

  /// Clear current payment
  void clearCurrentPayment() {
    _currentPayment = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _clearError();
  }

  /// Reset state
  void reset() {
    _availableGateways.clear();
    _isLoading = false;
    _error = null;
    _selectedGateway = null;
    _currentPayment = null;
    _isProcessingPayment = false;
    notifyListeners();
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setProcessingPayment(bool processing) {
    _isProcessingPayment = processing;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}
