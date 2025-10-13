import 'package:flutter/foundation.dart';
import '../../core/payment_gateway/payment_gateway_interface.dart';
import '../../domain/entities/payment_entity.dart';

/// Payment Flow Provider for managing payment flow state
class PaymentFlowProvider extends ChangeNotifier {
  // Payment flow state
  int _amount = 10000; // Default ₹100.00 in paise
  String _currency = 'INR';
  String _description = 'Payment';
  PaymentMethodType _selectedMethod = PaymentMethodType.upi;
  String? _upiId;
  String? _bankCode;
  Map<String, dynamic>? _customer;
  Map<String, dynamic>? _metadata;

  // Payment status
  PaymentEntity? _currentPayment;
  bool _isProcessing = false;
  String? _error;
  String? _successMessage;

  // Getters
  int get amount => _amount;
  String get currency => _currency;
  String get description => _description;
  PaymentMethodType get selectedMethod => _selectedMethod;
  String? get upiId => _upiId;
  String? get bankCode => _bankCode;
  Map<String, dynamic>? get customer => _customer;
  Map<String, dynamic>? get metadata => _metadata;
  PaymentEntity? get currentPayment => _currentPayment;
  bool get isProcessing => _isProcessing;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // Amount in rupees for display
  double get amountInRupees => _amount / 100;
  String get formattedAmount => '₹${amountInRupees.toStringAsFixed(2)}';

  /// Set payment amount
  void setAmount(int amount) {
    _amount = amount;
    notifyListeners();
  }

  /// Set payment amount from rupees
  void setAmountFromRupees(double rupees) {
    _amount = (rupees * 100).round();
    notifyListeners();
  }

  /// Set currency
  void setCurrency(String currency) {
    _currency = currency;
    notifyListeners();
  }

  /// Set description
  void setDescription(String description) {
    _description = description;
    notifyListeners();
  }

  /// Set payment method
  void setPaymentMethod(PaymentMethodType method) {
    _selectedMethod = method;
    notifyListeners();
  }

  /// Set UPI ID
  void setUpiId(String? upiId) {
    _upiId = upiId;
    notifyListeners();
  }

  /// Set bank code
  void setBankCode(String? bankCode) {
    _bankCode = bankCode;
    notifyListeners();
  }

  /// Set customer details
  void setCustomer(Map<String, dynamic>? customer) {
    _customer = customer;
    notifyListeners();
  }

  /// Set metadata
  void setMetadata(Map<String, dynamic>? metadata) {
    _metadata = metadata;
    notifyListeners();
  }

  /// Set processing state
  void setProcessing(bool processing) {
    _isProcessing = processing;
    notifyListeners();
  }

  /// Set current payment
  void setCurrentPayment(PaymentEntity? payment) {
    _currentPayment = payment;
    notifyListeners();
  }

  /// Set error
  void setError(String? error) {
    _error = error;
    _successMessage = null;
    notifyListeners();
  }

  /// Set success message
  void setSuccessMessage(String? message) {
    _successMessage = message;
    _error = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear success message
  void clearSuccessMessage() {
    _successMessage = null;
    notifyListeners();
  }

  /// Clear all messages
  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Reset payment flow
  void reset() {
    _amount = 10000;
    _currency = 'INR';
    _description = 'Payment';
    _selectedMethod = PaymentMethodType.upi;
    _upiId = null;
    _bankCode = null;
    _customer = null;
    _metadata = null;
    _currentPayment = null;
    _isProcessing = false;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Reset to default values but keep current payment
  void resetToDefaults() {
    _amount = 10000;
    _currency = 'INR';
    _description = 'Payment';
    _selectedMethod = PaymentMethodType.upi;
    _upiId = null;
    _bankCode = null;
    _customer = null;
    _metadata = null;
    _isProcessing = false;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Get customer details with defaults
  Map<String, dynamic> getCustomerWithDefaults() {
    return {
      'name': _customer?['name'] ?? 'Demo User',
      'email': _customer?['email'] ?? 'demo@example.com',
      'phone': _customer?['phone'] ?? '+919876543210',
      ...(_customer ?? {}),
    };
  }

  /// Get metadata with defaults
  Map<String, dynamic> getMetadataWithDefaults() {
    return {
      'source': 'flutter_app',
      'timestamp': DateTime.now().toIso8601String(),
      ...(_metadata ?? {}),
    };
  }

  /// Validate payment data
  bool validatePaymentData() {
    clearMessages();

    if (_amount <= 0) {
      setError('Amount must be greater than 0');
      return false;
    }

    if (_description.isEmpty) {
      setError('Description is required');
      return false;
    }

    if (_selectedMethod == PaymentMethodType.upi && (_upiId?.isEmpty ?? true)) {
      setError('UPI ID is required for UPI payments');
      return false;
    }

    if (_selectedMethod == PaymentMethodType.netbanking &&
        (_bankCode?.isEmpty ?? true)) {
      setError('Bank code is required for NetBanking payments');
      return false;
    }

    return true;
  }

  /// Get payment summary
  Map<String, dynamic> getPaymentSummary() {
    return {
      'amount': _amount,
      'currency': _currency,
      'description': _description,
      'method': _selectedMethod.name,
      'upiId': _upiId,
      'bankCode': _bankCode,
      'customer': getCustomerWithDefaults(),
      'metadata': getMetadataWithDefaults(),
    };
  }
}
