import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../data/datasources/payment_remote_datasource_v2.dart';
import '../data/datasources/payment_local_datasource.dart';
import '../data/repositories/payment_repository_impl.dart';
import '../domain/repositories/payment_repository.dart';
import '../domain/usecases/payment_usecases.dart';
import '../presentation/providers/payment_provider.dart';
import '../presentation/providers/payment_gateway_provider.dart';
import '../presentation/providers/payment_flow_provider.dart';
import '../domain/services/payment_service.dart';
import '../core/network/api_client.dart';
import '../core/network/endpoints.dart';
import '../core/network/network_info.dart';
import '../data/services/bank_service.dart';
import '../data/services/upi_collect_service.dart';
import '../core/payment_gateway/payment_gateway_manager.dart'
    as gateway_manager;

final sl = GetIt.instance;

Future<void> init() async {
  // External dependencies
  sl.registerLazySingleton<http.Client>(() => http.Client());

  // Network Info
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // API Client
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      client: sl<http.Client>(),
      baseUrl: ApiEndpoints.baseUrl,
      enableLogging: true, // Enable logging by default
      defaultHeaders: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // Payment Gateway Manager
  sl.registerLazySingleton<gateway_manager.PaymentGatewayManager>(
    () => gateway_manager.PaymentGatewayManager(),
  );

  // Payment Service
  sl.registerLazySingleton<PaymentService>(
    () => PaymentService(sl<gateway_manager.PaymentGatewayManager>()),
  );

  // Bank Service
  sl.registerLazySingleton<BankService>(
    () => BankService(apiClient: sl<ApiClient>()),
  );

  // UPI Collect Service
  sl.registerLazySingleton<UpiCollectService>(
    () => UpiCollectService(apiClient: sl<ApiClient>()),
  );

  // Data sources
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  sl.registerLazySingleton<PaymentLocalDataSource>(
    () => PaymentLocalDataSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => CreateOrderUseCase(sl()));
  sl.registerLazySingleton(() => CreatePaymentUseCase(sl()));
  sl.registerLazySingleton(() => CapturePaymentUseCase(sl()));
  sl.registerLazySingleton(() => GetPaymentStatusUseCase(sl()));
  sl.registerLazySingleton(() => WatchPaymentStatusUseCase(sl()));
  sl.registerLazySingleton(() => VerifyWebhookUseCase(sl()));

  // Providers
  sl.registerFactory(
    () => PaymentProvider(
      createOrderUseCase: sl(),
      createPaymentUseCase: sl(),
      capturePaymentUseCase: sl(),
      getPaymentStatusUseCase: sl(),
      watchPaymentStatusUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => PaymentGatewayProvider(sl<gateway_manager.PaymentGatewayManager>()),
  );

  sl.registerFactory(() => PaymentFlowProvider());

  // Initialize payment gateways
  try {
    await sl<gateway_manager.PaymentGatewayManager>().initializeAll();
    print('✅ Payment gateways initialized successfully');
  } catch (e) {
    print('❌ Error initializing payment gateways: $e');
  }
}
