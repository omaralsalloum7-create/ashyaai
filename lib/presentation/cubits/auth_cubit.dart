import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:html' as html;

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth;

  AuthCubit({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(const AuthInitial());

  /// إرسال كود التحقق للرقم السوري
  Future<void> sendOTP(String phoneNumber) async {
    emit(const AuthLoading());

    final formatted = _formatSyrianNumber(phoneNumber);
    if (formatted == null) {
      emit(const AuthError('يرجى إدخال رقم سوري صحيح (مثلاً: 0912345678)'));
      return;
    }

    try {
      if (kIsWeb) {
        // Debug: Log the phone number format
        print('[AuthCubit] sendOTP called with phone: $formatted');
        print('[AuthCubit] recaptcha-container should exist in web/index.html');

        // Initialize Recaptcha for web (normal visible mode - shows checkbox)
        final verifier = RecaptchaVerifier(
          auth: FirebaseAuthPlatform.instance,
          container: 'recaptcha-container',
          size: RecaptchaVerifierSize.normal,
        );

        print('[AuthCubit] Calling signInWithPhoneNumber...');

        final confirmationResult = await _auth.signInWithPhoneNumber(
          formatted,
          verifier,
        );

        print(
            '[AuthCubit] verificationId received: ${confirmationResult.verificationId}');

        emit(AuthCodeSent(
          phoneNumber: phoneNumber,
          verificationId: confirmationResult.verificationId,
          confirmationResult: confirmationResult,
        ));
      } else {
        await _auth.verifyPhoneNumber(
          phoneNumber: formatted,
          timeout: const Duration(seconds: 60),
          verificationCompleted: (PhoneAuthCredential credential) async {
            final result = await _auth.signInWithCredential(credential);
            emit(AuthSuccess(uid: result.user?.uid ?? ''));
          },
          verificationFailed: (FirebaseAuthException e) {
            emit(AuthError(_getAuthErrorMessage(e)));
          },
          codeSent: (String verificationId, int? resendToken) {
            emit(AuthCodeSent(
              phoneNumber: phoneNumber,
              verificationId: verificationId,
            ));
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
        );
      }
    } on FirebaseAuthException catch (e) {
      print('[AuthCubit] Firebase Auth Error: ${e.code} - ${e.message}');
      emit(AuthError(_getAuthErrorMessage(e)));
    } catch (e) {
      print('[AuthCubit] Unexpected Error: $e');
      emit(AuthError('عذراً، فشل إرسال الرمز: $e'));
    }
  }

  /// التحقق من الكود المُدخل
  Future<void> verifyOTP({
    required String verificationId,
    required String code,
    dynamic confirmationResult,
  }) async {
    emit(const AuthLoading());

    try {
      if (kIsWeb && confirmationResult != null) {
        final UserCredential result = await (confirmationResult as dynamic)
            .confirm(code) as UserCredential;
        emit(AuthSuccess(uid: result.user?.uid ?? ''));
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: code,
        );
        final result = await _auth.signInWithCredential(credential);
        emit(AuthSuccess(uid: result.user?.uid ?? ''));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getAuthErrorMessage(e)));
    } catch (e) {
      emit(const AuthError('فشل التحقق من الرمز، حاول مرة أخرى'));
    }
  }

  /// إعادة المحاولة / تسجيل خروج
  void reset() => emit(const AuthInitial());

  /// تسجيل الدخول عبر Google
  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());

    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final result = await _auth.signInWithPopup(provider);
        emit(AuthSuccess(uid: result.user?.uid ?? ''));
      } else {
        final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          emit(const AuthInitial());
          return;
        }
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        final result = await _auth.signInWithCredential(credential);
        emit(AuthSuccess(uid: result.user?.uid ?? ''));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getAuthErrorMessage(e)));
    } catch (e) {
      emit(AuthError('فشل تسجيل الدخول عبر Google: $e'));
    }
  }

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'رقم الهاتف المدخل غير صحيح';
      case 'too-many-requests':
        return 'تم إرسال طلبات كثيرة، يرجى المحاولة لاحقاً';
      case 'quota-exceeded':
        return 'تم تجاوز الحد المسموح للرسائل النصية اليوم';
      case 'invalid-verification-code':
        return 'كود التحقق غير صحيح، يرجى التأكد من الرقم';
      case 'session-expired':
        return 'انتهت صلاحية الجلسة، اطلب كوداً جديداً';
      case 'user-disabled':
        return 'هذا الحساب معطل حالياً';
      case 'operation-not-allowed':
        return 'هذه الطريقة في تسجيل الدخول غير مفعلة';
      default:
        return 'حدث خطأ غير متوقع: ${e.message}';
    }
  }

  /// تسجيل الدخول عبر Apple (قريباً)
  Future<void> signInWithApple() async {
    emit(const AuthError('تسجيل الدخول عبر Apple سيكون متاحاً قريباً'));
  }

  /// استعادة كلمة المرور
  Future<void> resetPassword(String email) async {
    if (email.isEmpty) {
      emit(const AuthError('يرجى إدخال البريد الإلكتروني أولاً'));
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      emit(const AuthInitial()); // Reset after success or show success state
    } catch (e) {
      emit(AuthError('فشل إرسال رابط استعادة كلمة السر: $e'));
    }
  }

  // ─── مساعد: تحويل الرقم السوري إلى صيغة E.164 ──────────────────
  String? _formatSyrianNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');

    // 09xxxxxxxx → 10 أرقام
    if (digits.length == 10 && digits.startsWith('09')) {
      return '+963${digits.substring(1)}'; // +963 9xxxxxxxx
    }
    // 9xxxxxxxx → 9 أرقام بدون صفر
    if (digits.length == 9 && digits.startsWith('9')) {
      return '+963$digits';
    }
    return null;
  }
}
