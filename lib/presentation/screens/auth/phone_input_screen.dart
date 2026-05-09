import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../cubits/auth_cubit.dart';
import '../../cubits/auth_state.dart';
import '../../widgets/syrian_flag_widget.dart';

class PhoneInputScreen extends StatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  State<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends State<PhoneInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _phoneFocusNode = FocusNode();

  /// تنظيف جميع الموارد لمنع تسريب الذاكرة
  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  /// إرسال OTP بعد التحقق من صحة النموذج
  void _submit() {
    _phoneFocusNode.unfocus();

    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().sendOTP(_phoneController.text.trim());
    }
  }

  /// التحقق من صحة رقم الهاتف السوري
  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }

    final digitsOnly = value.trim().replaceAll(RegExp(r'\s+'), '');

    if (!RegExp(r'^\d+$').hasMatch(digitsOnly)) {
      return 'يرجى إدخال أرقام فقط';
    }

    if (digitsOnly.length < 9 || digitsOnly.length > 10) {
      return 'رقم الهاتف يجب أن يكون 9 أو 10 أرقام';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthCodeSent) {
          // استخدام queryParameters لضمان بقاء البيانات عند تحديث الصفحة (Flutter Web)
          context.push(
            '/auth/otp'
            '?phone=${Uri.encodeComponent(state.phoneNumber)}'
            '&vid=${Uri.encodeComponent(state.verificationId)}',
          );
        }

        if (state is AuthError) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    const Center(child: SyrianFlagWidget(size: 100)),
                    const SizedBox(height: 40),

                    /// حقل إدخال رقم الهاتف
                    TextFormField(
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      decoration: const InputDecoration(
                        labelText: 'رقم الهاتف',
                        prefixText: '+963 ',
                        border: OutlineInputBorder(),
                        hintText: '09XXXXXXXX',
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      onEditingComplete: _submit,
                      enabled: !isLoading,
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 24),

                    /// زر المتابعة — يُعطَّل أثناء التحميل
                    ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.orange,
                        disabledBackgroundColor:
                            Colors.orange.withValues(alpha: 0.6),
                      ),
                      child: _buildButtonChild(isLoading),
                    ),
                    const SizedBox(height: 32),

                    /// فاصل "أو سجل عبر"
                    const _OrDivider(),
                    const SizedBox(height: 24),

                    /// أزرار تسجيل الدخول الاجتماعي
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SocialButton(
                          icon: Icons.mail,
                          color: Colors.red,
                          tooltip: 'تسجيل عبر Google',
                          onTap: isLoading ? null : _onGoogleTap,
                        ),
                        const SizedBox(width: 25),
                        _SocialButton(
                          icon: Icons.apple,
                          color: Colors.black,
                          tooltip: 'تسجيل عبر Apple',
                          onTap: isLoading ? null : _onAppleTap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// محتوى زر المتابعة: مؤشر تحميل أو نص
  Widget _buildButtonChild(bool isLoading) {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      );
    }
    return const Text(
      'متابعة',
      style: TextStyle(color: Colors.white, fontSize: 16),
    );
  }

  /// تسجيل الدخول عبر Google
  Future<void> _onGoogleTap() async {
    await context.read<AuthCubit>().signInWithGoogle();
  }

  /// TODO: ربط بـ AuthCubit عند تطبيق تسجيل Apple (قريباً)
  void _onAppleTap() {
    debugPrint('[PhoneInputScreen] Apple sign-in (not yet implemented)');
  }
}

// ─────────────────────────────────────────────
// Widgets مستقلة لتحسين القراءة وإعادة الاستخدام
// ─────────────────────────────────────────────

/// فاصل "أو سجل عبر" القابل لإعادة الاستخدام
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'أو سجل عبر',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        Expanded(child: Divider()),
      ],
    );
  }
}

/// زر تسجيل اجتماعي دائري مع دعم Accessibility
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: color, size: 30),
        ),
      ),
    );
  }
}
