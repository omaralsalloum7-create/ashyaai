import 'dart:developer' as dev;
import 'package:firebase_core/firebase_core.dart';

class AppFailure implements Exception {
  final String message;
  final String? code;

  AppFailure(this.message, {this.code});

  @override
  String toString() => 'AppFailure(message: $message, code: $code)';
}

class ErrorHandler {
  static AppFailure handle(dynamic error, [StackTrace? stackTrace]) {
    dev.log(
      'Error occurred',
      error: error,
      stackTrace: stackTrace,
      name: 'ErrorHandler',
    );

    if (error is AppFailure) {
      return error;
    }

    if (error is FirebaseException) {
      return _handleFirebaseException(error);
    }

    return AppFailure('حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.');
  }

  static AppFailure _handleFirebaseException(FirebaseException e) {
    String message;
    switch (e.code) {
      case 'permission-denied':
        message = 'ليس لديك الصلاحيات الكافية للوصول إلى هذه البيانات.';
        break;
      case 'unavailable':
        message = 'الخدمة غير متوفرة حالياً. تحقق من اتصالك بالإنترنت.';
        break;
      case 'failed-precondition':
        // هذا الخطأ غالباً ما يعني نقص في الفهارس (Indexes)
        if (e.message?.contains('index') ?? false) {
          message = 'يتطلب هذا الاستعلام إنشاء فهرس في Firebase. تفقد الـ Console للمتصفح.';
        } else {
          message = 'فشل في تنفيذ الطلب بسبب حالة النظام.';
        }
        break;
      default:
        message = 'حدث خطأ في قاعدة البيانات: ${e.message ?? e.code}';
    }
    return AppFailure(message, code: e.code);
  }
}
