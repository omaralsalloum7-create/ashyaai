import 'package:url_launcher/url_launcher.dart';

class WhatsAppLauncher {
  WhatsAppLauncher._();

  /// فتح محادثة واتساب مع رقم الهاتف ورسالة نصية
  /// [phone] يجب أن يكون بصيغة دولية بدون + (مثال: 963912345678)
  static Future<bool> launch(String phone, String message) async {
    // تنظيف الرقم من الرموز
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    final encodedMessage = Uri.encodeComponent(message);

    final waUrl = Uri.parse('https://wa.me/$cleanPhone?text=$encodedMessage');

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
        return true;
      }
    } catch (_) {}

    return false;
  }

  /// بناء رسالة تواصل افتراضية للمنتج
  static String buildProductMessage({
    required String productTitle,
    required String price,
  }) {
    return 'مرحباً، أنا مهتم بمنتجك "$productTitle" المعروض بسعر $price ل.س على أشيائي. هل لا يزال متاحاً؟';
  }
}
