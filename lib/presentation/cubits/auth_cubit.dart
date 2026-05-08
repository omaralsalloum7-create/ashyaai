import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth;

  AuthCubit({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(const AuthInitial());

  /// إرسال كود التحقق للرقم السوري
  Future<void> sendOTP(String phoneNumber) async {
    emit(const AuthLoading());

    // تحويل الرقم السوري 09xxxxxxxx → +963 9xxxxxxxx
    final formatted = _formatSyrianNumber(phoneNumber);
    if (formatted == null) {
      emit(const AuthError(
          'رقم الهاتف غير صحيح. يجب أن يبدأ بـ 09 ويتكون من 10 أرقام'));
      return;
    }

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: formatted,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // تحقق تلقائي (Android فقط)
          try {
            final result = await _auth.signInWithCredential(credential);
            emit(AuthSuccess(uid: result.user?.uid ?? ''));
          } catch (e) {
            emit(AuthError('فشل التحقق التلقائي: $e'));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          String msg;
          switch (e.code) {
            case 'invalid-phone-number':
              msg = 'رقم الهاتف غير صالح';
              break;
            case 'too-many-requests':
              msg = 'طلبات كثيرة جداً، حاول لاحقاً';
              break;
            case 'quota-exceeded':
              msg = 'تم تجاوز الحد المسموح، حاول لاحقاً';
              break;
            default:
              msg = 'فشل إرسال الكود: ${e.message}';
          }
          emit(AuthError(msg));
        },
        codeSent: (String verificationId, int? resendToken) {
          emit(AuthCodeSent(
            phoneNumber: phoneNumber,
            verificationId: verificationId,
          ));
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // انتهى وقت الاسترداد التلقائي
        },
      );
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع: $e'));
    }
  }

  /// التحقق من الكود المُدخل
  Future<void> verifyOTP({
    required String verificationId,
    required String code,
  }) async {
    emit(const AuthLoading());

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      );
      final result = await _auth.signInWithCredential(credential);
      emit(AuthSuccess(uid: result.user?.uid ?? ''));
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'invalid-verification-code':
          msg = 'كود التحقق غير صحيح';
          break;
        case 'session-expired':
          msg = 'انتهت صلاحية الكود، أعد إرسال كود جديد';
          break;
        default:
          msg = 'فشل التحقق: ${e.message}';
      }
      emit(AuthError(msg));
    } catch (e) {
      emit(AuthError('حدث خطأ غير متوقع: $e'));
    }
  }

  /// إعادة المحاولة / تسجيل خروج
  void reset() => emit(const AuthInitial());

  /// تسجيل الدخول عبر Google
  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // ألغى المستخدم العملية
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
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'account-exists-with-different-credential':
          msg = 'هذا الحساب مرتبط بطريقة تسجيل دخول أخرى';
          break;
        case 'invalid-credential':
          msg = 'بيانات Google غير صالحة، حاول مرة أخرى';
          break;
        case 'user-disabled':
          msg = 'هذا الحساب معطل';
          break;
        default:
          msg = 'فشل تسجيل الدخول عبر Google: ${e.message}';
      }
      emit(AuthError(msg));
    } catch (e) {
      emit(const AuthError('حدث خطأ أثناء تسجيل الدخول عبر Google'));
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
