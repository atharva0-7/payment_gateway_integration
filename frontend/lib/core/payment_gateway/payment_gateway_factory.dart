import 'payment_gateway_interface.dart';
import 'implementations/razorpay_gateway.dart';
import 'implementations/phonepe_gateway.dart';
import 'implementations/payu_gateway.dart';
import 'implementations/paytm_gateway.dart';
import '../../core/network/api_client.dart';
import '../../di/injection_container.dart' as di;

/// Payment gateway factory for creating gateway instances
class PaymentGatewayFactory {
  static final Map<PaymentGatewayType, PaymentGatewayInterface Function()>
  _gateways = {
    PaymentGatewayType.razorpay:
        () => RazorpayGateway(apiClient: di.sl<ApiClient>()),
    PaymentGatewayType.phonepe:
        () => PhonepeGateway(apiClient: di.sl<ApiClient>()),
    PaymentGatewayType.payu: () => PayuGateway(apiClient: di.sl<ApiClient>()),
    PaymentGatewayType.paytm: () => PaytmGateway(apiClient: di.sl<ApiClient>()),
  };

  /// Create a payment gateway instance
  static PaymentGatewayInterface createGateway(PaymentGatewayType type) {
    final gatewayFactory = _gateways[type];
    if (gatewayFactory == null) {
      throw Exception('Payment gateway not supported: $type');
    }
    return gatewayFactory();
  }

  /// Get all available gateways
  static List<PaymentGatewayType> getAvailableGateways() {
    return _gateways.keys.toList();
  }

  /// Get enabled gateways
  static List<PaymentGatewayType> getEnabledGateways() {
    return _gateways.keys.where((type) {
      try {
        final gateway = createGateway(type);
        return gateway.config.isEnabled;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  /// Check if gateway is available
  static bool isGatewayAvailable(PaymentGatewayType type) {
    return _gateways.containsKey(type);
  }

  /// Register a custom gateway
  static void registerGateway(
    PaymentGatewayType type,
    PaymentGatewayInterface Function() factory,
  ) {
    _gateways[type] = factory;
  }

  /// Unregister a gateway
  static void unregisterGateway(PaymentGatewayType type) {
    _gateways.remove(type);
  }
}

/// Payment gateway manager for handling multiple gateways
class PaymentGatewayManager {
  final Map<PaymentGatewayType, PaymentGatewayInterface> _gateways = {};
  PaymentGatewayType? _defaultGateway;

  /// Initialize all available gateways
  Future<void> initializeAll() async {
    for (final type in PaymentGatewayFactory.getAvailableGateways()) {
      try {
        final gateway = PaymentGatewayFactory.createGateway(type);
        await gateway.initialize();
        _gateways[type] = gateway;
      } catch (e) {
        print('Failed to initialize ${type.name}: $e');
      }
    }
  }

  /// Initialize specific gateway
  Future<void> initializeGateway(PaymentGatewayType type) async {
    if (_gateways.containsKey(type)) return;

    final gateway = PaymentGatewayFactory.createGateway(type);
    await gateway.initialize();
    _gateways[type] = gateway;
  }

  /// Get gateway instance
  PaymentGatewayInterface getGateway(PaymentGatewayType type) {
    if (!_gateways.containsKey(type)) {
      throw Exception('Gateway not initialized: $type');
    }
    return _gateways[type]!;
  }

  /// Get default gateway
  PaymentGatewayInterface getDefaultGateway() {
    if (_defaultGateway == null) {
      throw Exception('No default gateway set');
    }
    return getGateway(_defaultGateway!);
  }

  /// Set default gateway
  void setDefaultGateway(PaymentGatewayType type) {
    if (!_gateways.containsKey(type)) {
      throw Exception('Gateway not initialized: $type');
    }
    _defaultGateway = type;
  }

  /// Get all initialized gateways
  List<PaymentGatewayInterface> getAllGateways() {
    return _gateways.values.toList();
  }

  /// Get gateways supporting specific payment method
  List<PaymentGatewayInterface> getGatewaysForMethod(PaymentMethodType method) {
    return _gateways.values
        .where((gateway) => gateway.isMethodSupported(method))
        .toList();
  }

  /// Get gateway by payment method (returns first available)
  PaymentGatewayInterface? getGatewayForMethod(PaymentMethodType method) {
    final gateways = getGatewaysForMethod(method);
    return gateways.isNotEmpty ? gateways.first : null;
  }

  /// Check if gateway is initialized
  bool isGatewayInitialized(PaymentGatewayType type) {
    return _gateways.containsKey(type);
  }

  /// Get gateway configuration
  PaymentGatewayConfig getGatewayConfig(PaymentGatewayType type) {
    return getGateway(type).config;
  }

  /// Get all gateway configurations
  List<PaymentGatewayConfig> getAllGatewayConfigs() {
    return _gateways.values.map((gateway) => gateway.config).toList();
  }
}
