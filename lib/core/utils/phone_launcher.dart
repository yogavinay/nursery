import 'package:url_launcher/url_launcher.dart';

class PhoneLauncher {
  /// Launch phone dialer with the given number
  static Future<void> makeCall(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  /// Launch WhatsApp with pre-filled message
  static Future<void> openWhatsApp(
    String phoneNumber, {
    String message = 'Hi, I am interested in ordering plants',
  }) async {
    // Remove any non-digit characters
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final number = cleanNumber.startsWith('91') ? cleanNumber : '91$cleanNumber';
    final uri = Uri.parse(
      'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Open Google Maps link
  static Future<void> openMaps(String mapsLink) async {
    final uri = Uri.parse(mapsLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Share text via platform share sheet
  static Future<void> shareText(String text) async {
    // Uses url_launcher to create a share intent
    final uri = Uri(
      scheme: 'sms',
      path: '',
      queryParameters: {'body': text},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
