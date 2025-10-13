import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../data/datasources/payment_remote_datasource_v2.dart';
import '../data/datasources/payment_local_datasource.dart';
import '../data/repositories/payment_repository_impl.dart';
import '../domain/repositories/payment_repository.dart';
import '../domain/usecases/payment_usecases.dart';
import '../presentation/providers/payment_provider.dart';
import '../core/network/api_client.dart';
import '../core/network/endpoints.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External dependencies
  sl.registerLazySingleton<http.Client>(() => http.Client());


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

  // Data sources
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(
      apiClient: sl<ApiClient>(),
    ),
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
}
