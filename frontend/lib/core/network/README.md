# Network Layer Documentation

This network layer provides a robust, reusable HTTP client with proper error handling, retry mechanisms, and response parsing.

## 🏗️ Architecture

```
core/network/
├── api_client.dart          # Main HTTP client
├── api_exception.dart       # Custom exception types
├── api_response.dart        # Response wrapper
├── endpoints.dart           # API endpoint constants
├── network_info.dart        # Network connectivity checker
├── retry_helper.dart        # Retry mechanism utilities
└── usage_example.dart       # Usage examples
```

## 🚀 Features

### ✅ **HTTP Client (`ApiClient`)**
- Generic GET, POST, PUT, DELETE, PATCH methods
- Automatic JSON encoding/decoding
- Custom headers support
- Query parameters support
- Centralized error handling

### ✅ **Error Handling (`ApiException`)**
- Specific exception types for different error scenarios
- User-friendly error messages
- Network connectivity detection
- HTTP status code mapping

### ✅ **Response Wrapper (`ApiResponse`)**
- Success/error state management
- Type-safe data access
- Fallback values support
- Raw data access

### ✅ **Retry Mechanism (`RetryHelper`)**
- Exponential backoff
- Custom retry conditions
- Configurable retry limits
- Smart retry logic

### ✅ **Network Info (`NetworkInfo`)**
- Internet connectivity checking
- Pre-request validation

## 📖 Usage Examples

### Basic API Call
```dart
final response = await _apiClient.get<Map<String, dynamic>>(
  '/users/123',
  fromJson: (json) => json,
);

if (response.isSuccess) {
  print('Data: ${response.data}');
} else {
  print('Error: ${response.message}');
}
```

### POST Request with Custom Headers
```dart
final response = await _apiClient.post<Map<String, dynamic>>(
  '/users',
  headers: {
    'Authorization': 'Bearer token123',
  },
  body: {
    'name': 'John Doe',
    'email': 'john@example.com',
  },
  fromJson: (json) => json,
);
```

### Error Handling
```dart
try {
  final response = await _apiClient.get<Map<String, dynamic>>(
    '/users/123',
    fromJson: (json) => json,
  );
  // Handle success
} on ApiException catch (e) {
  print('API Error: ${e.userFriendlyMessage}');
} catch (e) {
  print('Generic Error: ${ErrorHandler.handleGenericException(e)}');
}
```

### Retry Mechanism
```dart
final response = await RetryHelper.retry(
  () => _apiClient.get<Map<String, dynamic>>(
    '/users/123',
    fromJson: (json) => json,
  ),
  maxRetries: 3,
);
```

## 🔧 Configuration

### Dependency Injection
```dart
// Register dependencies
sl.registerLazySingleton<ApiClient>(
  () => ApiClient(
    client: sl<http.Client>(),
    baseUrl: ApiEndpoints.baseUrl,
    defaultHeaders: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ),
);
```

### Endpoints Configuration
```dart
class ApiEndpoints {
  static const String baseUrl = 'http://10.0.2.2:5001/api';
  static const String createOrder = '/create-order';
  static const String paymentStatus = '/payment-status';
  // ... more endpoints
}
```

## 🎯 Benefits

### ✅ **Eliminates Repetitive Code**
- No more try-catch in every API call
- Centralized error handling
- Consistent response parsing

### ✅ **Better Error Management**
- Specific exception types
- User-friendly error messages
- Network connectivity awareness

### ✅ **Robust Network Handling**
- Automatic retry mechanisms
- Exponential backoff
- Smart retry conditions

### ✅ **Type Safety**
- Generic response handling
- Compile-time type checking
- Safe data access

### ✅ **Maintainability**
- Single responsibility principle
- Easy to test and mock
- Consistent API across the app

## 🔄 Migration from Old Code

### Before (Old Way)
```dart
try {
  final response = await _client.post(
    Uri.parse('$_baseUrl/create-order'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(requestBody),
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return OrderEntity.fromJson(data);
  } else {
    throw Exception('Failed to create order: ${response.statusCode}');
  }
} catch (e) {
  throw Exception('Error creating order: $e');
}
```

### After (New Way)
```dart
final response = await _apiClient.post<OrderEntity>(
  ApiEndpoints.createOrder,
  body: requestBody,
  fromJson: OrderEntity.fromJson,
);

return response.requireData;
```

## 🧪 Testing

The network layer is designed to be easily testable:

```dart
// Mock ApiClient for testing
class MockApiClient extends Mock implements ApiClient {}

// Test example
test('should create order successfully', () async {
  when(() => mockApiClient.post<OrderEntity>(
    any(),
    body: any(named: 'body'),
    fromJson: any(named: 'fromJson'),
  )).thenAnswer((_) async => ApiResponse.success(
    data: testOrder,
    statusCode: 200,
  ));

  final result = await dataSource.createOrder(
    amount: 10000,
    currency: 'INR',
    receipt: 'test123',
  );

  expect(result, equals(testOrder));
});
```

## 📝 Best Practices

1. **Always use the network layer** instead of direct HTTP calls
2. **Handle exceptions properly** using ApiException types
3. **Use retry mechanisms** for network operations
4. **Define clear endpoints** in the endpoints file
5. **Test with mocked dependencies** for unit tests
6. **Use type-safe response handling** with generics
