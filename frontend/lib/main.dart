import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'di/injection_container.dart' as di;
import 'presentation/screens/home_screen.dart';
import 'presentation/providers/payment_provider.dart';
import 'theme/app_theme.dart';
import 'core/network/logging_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure logging for development
  LoggingConfig.configureForEnvironment('development');
  print('🚀 App starting with logging level: ${LoggingConfig.logLevelName}');

  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<PaymentProvider>()),
      ],
      child: MaterialApp(
        title: 'Payment Gateway Integratoin',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
