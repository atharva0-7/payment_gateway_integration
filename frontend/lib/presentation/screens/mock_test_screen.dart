import 'package:flutter/material.dart';

class MockTestScreen extends StatefulWidget {
  const MockTestScreen({super.key});

  @override
  State<MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<MockTestScreen> {
  bool _isMockEnabled = false;
  String _statusMessage = 'Mock testing is disabled';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mock Testing'),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mock Status Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isMockEnabled
                              ? Icons.science
                              : Icons.science_outlined,
                          color: _isMockEnabled ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _isMockEnabled
                                ? 'Mock Mode Enabled'
                                : 'Mock Mode Disabled',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color:
                                  _isMockEnabled ? Colors.green : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Mock Controls
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mock Controls',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Enable Mock Mode'),
                      subtitle: const Text('Use simulated payment responses'),
                      value: _isMockEnabled,
                      onChanged: (value) {
                        setState(() {
                          _isMockEnabled = value;
                          _statusMessage =
                              value
                                  ? 'Mock mode enabled. All payments will be simulated.'
                                  : 'Mock mode disabled. Real payments will be processed.';
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Test Scenarios
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Scenarios',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTestScenario(
                      title: 'Successful Payment',
                      description: 'Simulate a successful payment',
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onTap: () => _runTestScenario('success'),
                    ),
                    const SizedBox(height: 12),
                    _buildTestScenario(
                      title: 'Failed Payment',
                      description: 'Simulate a failed payment',
                      icon: Icons.error,
                      color: Colors.red,
                      onTap: () => _runTestScenario('failed'),
                    ),
                    const SizedBox(height: 12),
                    _buildTestScenario(
                      title: 'Network Error',
                      description: 'Simulate a network error',
                      icon: Icons.wifi_off,
                      color: Colors.orange,
                      onTap: () => _runTestScenario('network_error'),
                    ),
                    const SizedBox(height: 12),
                    _buildTestScenario(
                      title: 'Timeout Error',
                      description: 'Simulate a timeout error',
                      icon: Icons.timer_off,
                      color: Colors.purple,
                      onTap: () => _runTestScenario('timeout'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Mock Settings
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mock Settings',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Response Delay: 2 seconds'),
                    const Text('Success Rate: 80%'),
                    const Text('Error Rate: 20%'),
                    const Text('Network Timeout: 30 seconds'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestScenario({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      description,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  void _runTestScenario(String scenario) {
    if (!_isMockEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enable mock mode first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    String message;
    Color color;

    switch (scenario) {
      case 'success':
        message = 'Mock payment successful!';
        color = Colors.green;
        break;
      case 'failed':
        message = 'Mock payment failed!';
        color = Colors.red;
        break;
      case 'network_error':
        message = 'Mock network error occurred!';
        color = Colors.orange;
        break;
      case 'timeout':
        message = 'Mock timeout error occurred!';
        color = Colors.purple;
        break;
      default:
        message = 'Mock test completed!';
        color = Colors.blue;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }
}
