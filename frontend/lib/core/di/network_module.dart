import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../network/api_client.dart';
import '../network/endpoints.dart';
import '../../data/datasources/payment_remote_datasource_v2.dart';

class NetworkModule {
  static void configure(GetIt getIt) {
    // HTTP Client
    getIt.registerLazySingleton<http.Client>(() => http.Client());


    // API Client
    getIt.registerLazySingleton<ApiClient>(
      () => ApiClient(
        client: getIt<http.Client>(),
        baseUrl: ApiEndpoints.baseUrl,
        defaultHeaders: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Data Sources
    getIt.registerLazySingleton<PaymentRemoteDataSource>(
      () => PaymentRemoteDataSourceImpl(
        apiClient: getIt<ApiClient>(),
      ),
    );
  }
}
