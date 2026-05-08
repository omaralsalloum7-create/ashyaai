import 'dart:developer' as dev;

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

    // You can add more specific error handling here (e.g., FirebaseAuthException)
    return AppFailure(error.toString());
  }
}
