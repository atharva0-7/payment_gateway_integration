import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'di/injection_container.dart' as di;
import 'presentation/screens/home_screen.dart';
import 'presentation/providers/payment_provider.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
