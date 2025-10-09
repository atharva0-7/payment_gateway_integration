import 'package:url_launcher/url_launcher.dart';

class UpiAppService {
  static const Map<String, Map<String, String>> upiApps = {
    'google_pay': {
      'package': 'com.google.android.apps.nfp',
      'name': 'Google Pay',
      'icon': '🟢',
      'scheme': 'tez://',
    },
    'phonepe': {
      'package': 'com.phonepe.app',
      'name': 'PhonePe',
      'icon': '🟣',
      'scheme': 'phonepe://',
    },
    'paytm': {
      'package': 'net.one97.paytm',
      'name': 'Paytm',
      'icon': '🔵',
      'scheme': 'paytmmp://',
    },
    'bharatpe': {
      'package': 'com.bharatpe.app',
      'name': 'BharatPe',
      'icon': '🟠',
      'scheme': 'bharatpe://',
    },
    'mobikwik': {
      'package': 'com.mobikwik_new',
      'name': 'MobiKwik',
      'icon': '🟡',
      'scheme': 'mobikwik://',
    },
  };

  static Future<List<UpiApp>> getAvailableUpiApps() async {
    // For now, return all UPI apps as available
    // In a real app, you would check which apps are actually installed
    List<UpiApp> availableApps = [];

    for (String key in upiApps.keys) {
      final appInfo = upiApps[key]!;
      availableApps.add(
        UpiApp(
          id: key,
          name: appInfo['name']!,
          icon: appInfo['icon']!,
          package: appInfo['package']!,
          scheme: appInfo['scheme']!,
        ),
      );
    }

    return availableApps;
  }

  static Future<bool> launchUpiApp({
    required UpiApp app,
    required String upiId,
    required double amount,
    required String transactionId,
    required String merchantName,
  }) async {
    try {
      // Create UPI deep link
      final upiUrl = _createUpiUrl(
        app: app,
        upiId: upiId,
        amount: amount,
        transactionId: transactionId,
        merchantName: merchantName,
      );

      print('Launching UPI URL: $upiUrl');

      // Launch the UPI app
      final uri = Uri.parse(upiUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      } else {
        // Fallback: try to open the app using package name
        final packageUri = Uri.parse('package:${app.package}');
        if (await canLaunchUrl(packageUri)) {
          await launchUrl(packageUri, mode: LaunchMode.externalApplication);
          return true;
        }
        return false;
      }
    } catch (e) {
      print('Error launching UPI app: $e');
      return false;
    }
  }

  static String _createUpiUrl({
    required UpiApp app,
    required String upiId,
    required double amount,
    required String transactionId,
    required String merchantName,
  }) {
    // Create UPI deep link based on app
    switch (app.id) {
      case 'google_pay':
        return 'tez://upi/pay?pa=$upiId&pn=$merchantName&am=${amount.toStringAsFixed(2)}&cu=INR&tr=$transactionId';
      case 'phonepe':
        return 'phonepe://pay?pa=$upiId&pn=$merchantName&am=${amount.toStringAsFixed(2)}&cu=INR&tr=$transactionId';
      case 'paytm':
        return 'paytmmp://pay?pa=$upiId&pn=$merchantName&am=${amount.toStringAsFixed(2)}&cu=INR&tr=$transactionId';
      default:
        return 'upi://pay?pa=$upiId&pn=$merchantName&am=${amount.toStringAsFixed(2)}&cu=INR&tr=$transactionId';
    }
  }
}

class UpiApp {
  final String id;
  final String name;
  final String icon;
  final String package;
  final String scheme;

  UpiApp({
    required this.id,
    required this.name,
    required this.icon,
    required this.package,
    required this.scheme,
  });
}
