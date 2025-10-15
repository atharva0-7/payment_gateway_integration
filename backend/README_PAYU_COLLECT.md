# PayU UPI Collect Flow Backend Implementation

This document describes the backend implementation of the PayU UPI collect flow for generic payment gateway integration.

## Overview

The PayU UPI collect flow allows merchants to request payments from customers using UPI (Unified Payments Interface) through PayU's payment gateway. This implementation provides a generic interface that works alongside Razorpay's collect flow.

## Features

- **VPA Validation**: Validate Virtual Payment Addresses (VPA) using PayU test environment
- **Collect Request Creation**: Create UPI collect requests with customizable parameters
- **Status Tracking**: Monitor the status of collect requests in real-time
- **Generic Response Format**: Consistent response structure across all payment gateways
- **Hash Generation & Verification**: Secure PayU integration with proper hash handling
- **Success/Failure Callbacks**: Handle payment callbacks from PayU
- **Test Environment Ready**: Configured for PayU test environment

## API Endpoints

### 1. VPA Validation
```
POST /api/payu/validate-vpa
```

**Request Body:**
```json
{
  "vpa": "test@paytm"
}
```

**Response:**
```json
{
  "success": true,
  "vpa": "test@paytm",
  "is_valid": true,
  "payer_name": "Test User",
  "gateway": "payu",
  "message": "VPA is valid"
}
```

### 2. Create Collect Request
```
POST /api/payu/create-collect
```

**Request Body:**
```json
{
  "vpa": "test@paytm",
  "amount": 10000,
  "currency": "INR",
  "description": "Payment for order #123",
  "reference_id": "collect_1234567890",
  "customer_name": "Test User",
  "customer_email": "test@example.com",
  "customer_phone": "9999999999"
}
```

**Response:**
```json
{
  "success": true,
  "payment_id": "TXN1640991600",
  "order_id": "collect_1234567890",
  "status": "initiated",
  "message": "Collect request created successfully",
  "data": {
    "gateway": "payu",
    "collect_url": "https://test.payu.in/_payment?key=gtKFFx&txnid=TXN1640991600&amount=10000&productinfo=Payment for order #123&firstname=Test User&email=test@example.com&phone=9999999999&surl=http://localhost:5001/api/payu/success&furl=http://localhost:5001/api/payu/failure&service_provider=payu_paisa&udf1=test@paytm&udf2=UPI_COLLECT&udf3=collect_1234567890&udf4=INR&udf5={\"vpa\":\"test@paytm\",\"payment_type\":\"upi_collect\",\"gateway\":\"payu\"}&hash=abc123...",
    "transaction_id": "TXN1640991600",
    "expires_at": "2024-01-01T12:00:00Z",
    "vpa": "test@paytm",
    "payer_name": "Test User",
    "amount": 10000,
    "currency": "INR",
    "description": "Payment for order #123",
    "payment_data": {
      "key": "gtKFFx",
      "txnid": "TXN1640991600",
      "amount": "10000",
      "productinfo": "Payment for order #123",
      "firstname": "Test User",
      "email": "test@example.com",
      "phone": "9999999999",
      "surl": "http://localhost:5001/api/payu/success",
      "furl": "http://localhost:5001/api/payu/failure",
      "service_provider": "payu_paisa",
      "udf1": "test@paytm",
      "udf2": "UPI_COLLECT",
      "udf3": "collect_1234567890",
      "udf4": "INR",
      "udf5": "{\"vpa\":\"test@paytm\",\"payment_type\":\"upi_collect\",\"gateway\":\"payu\"}",
      "hash": "abc123..."
    }
  }
}
```

### 3. Check Collect Status
```
GET /api/payu/collect-status/{transaction_id}
```

**Response:**
```json
{
  "success": true,
  "transaction_id": "TXN1640991600",
  "status": "success",
  "message": "Status retrieved successfully",
  "data": {
    "gateway": "payu",
    "transaction_id": "TXN1640991600",
    "status": "success",
    "amount": 10000,
    "currency": "INR",
    "description": "Test payment",
    "vpa": "test@payu",
    "payer_name": "Test User",
    "created_at": "2024-01-01T11:00:00Z",
    "updated_at": "2024-01-01T11:30:00Z"
  }
}
```

### 4. Success Callback
```
GET/POST /api/payu/success
```

Handles successful payment callbacks from PayU and returns a success page.

### 5. Failure Callback
```
GET/POST /api/payu/failure
```

Handles failed payment callbacks from PayU and returns a failure page.

## Implementation Details

### PayuService Class

The `PayuService` class handles all PayU-specific operations:

1. **`validate_vpa(vpa)`**: Validates a VPA using PayU's test environment
2. **`create_collect_request(data)`**: Creates a new UPI collect request
3. **`get_collect_status(transaction_id)`**: Retrieves the status of a collect request
4. **`verify_payment_response(response_data)`**: Verifies PayU payment responses
5. **`handle_success_callback(response_data)`**: Handles successful payment callbacks
6. **`handle_failure_callback(response_data)`**: Handles failed payment callbacks

### Hash Generation

The service generates PayU-compatible hashes for security:

```python
def _generate_hash(self, data):
    """Generate PayU hash for authentication"""
    hash_string = f"{self.merchant_key}|{data['txnid']}|{data['amount']}|{data['productinfo']}|{data['firstname']}|{data['email']}|||||||||||{self.merchant_salt}"
    return hashlib.sha512(hash_string.encode()).hexdigest()
```

### Generic Response Format

All responses follow a consistent format:

```json
{
  "success": true/false,
  "payment_id": "string",
  "order_id": "string", 
  "status": "string",
  "message": "string",
  "data": {
    "gateway": "payu",
    "additional_data": "..."
  }
}
```

## Configuration

### PayU Test Environment

The service is configured for PayU test environment:

```python
self.merchant_key = "gtKFFx"  # PayU test merchant key
self.merchant_salt = "eCwWELxi"  # PayU test merchant salt
self.base_url = "https://test.payu.in"
```

### Callback URLs

Success and failure URLs are configured for local development:

```python
self.success_url = "http://localhost:5001/api/payu/success"
self.failure_url = "http://localhost:5001/api/payu/failure"
```

## Testing

### Running the Test Suite

```bash
# Start the backend server
python app.py

# In another terminal, run the test suite
python test_payu_collect.py
```

### Manual Testing

1. **VPA Validation**:
```bash
curl -X POST http://localhost:5001/api/payu/validate-vpa \
  -H "Content-Type: application/json" \
  -d '{"vpa": "test@paytm"}'
```

2. **Create Collect Request**:
```bash
curl -X POST http://localhost:5001/api/payu/create-collect \
  -H "Content-Type: application/json" \
  -d '{
    "vpa": "test@paytm",
    "amount": 10000,
    "currency": "INR",
    "description": "Test payment",
    "reference_id": "test_123"
  }'
```

3. **Check Status**:
```bash
curl http://localhost:5001/api/payu/collect-status/TXN1640991600
```

## Error Handling

The implementation includes comprehensive error handling:

- **Network errors**: Handled gracefully with appropriate error messages
- **API errors**: Backend error responses are properly parsed and returned
- **Validation errors**: VPA validation failures are handled with specific error codes
- **Hash verification**: Payment response verification with proper error handling

## Security Considerations

1. **Hash Generation**: All PayU requests include proper hash generation for security
2. **Response Verification**: Payment responses are verified using PayU's hash verification
3. **Test Environment**: Uses PayU test environment for safe testing
4. **Error Handling**: Sensitive error details are not exposed to end users

## Integration with Frontend

The backend provides generic responses that work seamlessly with the frontend:

1. **Consistent Response Format**: Same structure as Razorpay responses
2. **Gateway Identification**: All responses include `gateway: "payu"` field
3. **Error Handling**: Consistent error response format
4. **Status Codes**: Standardized status values across gateways

## Production Deployment

For production deployment:

1. **Update Merchant Credentials**: Replace test credentials with production values
2. **Update Callback URLs**: Set production success/failure URLs
3. **Enable HTTPS**: Ensure all communications use HTTPS
4. **Environment Variables**: Use environment variables for sensitive data
5. **Logging**: Implement proper logging for production monitoring

## Monitoring and Logging

The implementation includes comprehensive logging:

- Request/response logging for all endpoints
- Error logging with stack traces
- Payment status tracking
- Hash verification logging

## Future Enhancements

1. **Real PayU API Integration**: Replace simulation with actual PayU API calls
2. **Webhook Support**: Add webhook handling for real-time updates
3. **Database Integration**: Store payment data in database
4. **Retry Logic**: Add retry logic for failed requests
5. **Rate Limiting**: Implement rate limiting for API endpoints

## Troubleshooting

### Common Issues

1. **Hash Verification Failed**: Check merchant key and salt configuration
2. **VPA Validation Failed**: Ensure VPA format is correct (user@provider)
3. **Collect Request Failed**: Verify all required parameters are provided
4. **Callback Issues**: Check callback URL configuration

### Debug Mode

Enable debug logging by setting `DEBUG = True` in `config.py`.

## Support

For issues and questions:

1. Check the logs for error details
2. Verify PayU test environment configuration
3. Test with the provided test suite
4. Review the API documentation

## License

This implementation is part of the payment gateway integration project.
