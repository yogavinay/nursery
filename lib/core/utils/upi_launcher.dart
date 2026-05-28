import 'package:url_launcher/url_launcher.dart';

class UpiLauncher {
  /// Build a UPI deep link URL for payment
  static String buildUpiUrl({
    required String upiId,
    required String payeeName,
    required double amount,
    required String orderId,
  }) {
    return 'upi://pay?'
        'pa=$upiId'
        '&pn=${Uri.encodeComponent(payeeName)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=INR'
        '&tn=${Uri.encodeComponent("Order $orderId - Sri Venkateswara Nursery")}';
  }

  /// Launch UPI payment intent
  static Future<bool> launchPayment({
    required String upiId,
    required String payeeName,
    required double amount,
    required String orderId,
  }) async {
    final url = buildUpiUrl(
      upiId: upiId,
      payeeName: payeeName,
      amount: amount,
      orderId: orderId,
    );

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }
}
