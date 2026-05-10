import 'package:ashyaai/presentation/cubits/auth_cubit.dart';
import 'package:ashyaai/presentation/cubits/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFF121212), // خلفية داكنة جداً
          body: Stack(
            children: [
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // شعار التطبيق مع توهج نيون
                      _buildLogo(),
                      const SizedBox(height: 50),
                      // خيارات تسجيل الدخول
                      _buildSocialButton(
                        label: "المتابعة باستخدام Google",
                        icon: FontAwesomeIcons.google,
                        color: Colors.white,
                        textColor: Colors.black,
                        onTap: () =>
                            context.read<AuthCubit>().signInWithGoogle(),
                      ),
                      const SizedBox(height: 15),
                      _buildSocialButton(
                        label: "المتابعة باستخدام Apple ID",
                        icon: FontAwesomeIcons.apple,
                        color: Colors.black,
                        textColor: Colors.white,
                        isNeon: true, // إضافة حدود متوهجة
                        onTap: () =>
                            context.read<AuthCubit>().signInWithApple(),
                      ),
                      const SizedBox(height: 15),
                      _buildSocialButton(
                        label: "رقم هاتف سوري",
                        icon: Icons.phone_android,
                        color: Colors.orange,
                        textColor: Colors.white,
                        onTap: () => _showPhoneLogin(context),
                      ),
                      const SizedBox(height: 30),
                      // روابط إضافية
                      TextButton(
                        onPressed: () => _showForgotPasswordDialog(context),
                        child: const Text("نسيت كلمة السر؟",
                            style: TextStyle(color: Colors.grey)),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("ليس لديك حساب؟",
                              style: TextStyle(color: Colors.white)),
                          TextButton(
                            onPressed: () => _showRegisterPlaceholder(context),
                            child: Text("إنشاء حساب جديد",
                                style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontFamily:
                                        GoogleFonts.cairo().fontFamily)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (state is AuthLoading)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة كلمة السر', textAlign: TextAlign.right),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(
            hintText: 'أدخل بريدك الإلكتروني',
            border: OutlineInputBorder(),
          ),
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthCubit>().resetPassword(emailController.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم إرسال رابط الاستعادة إذا كان الحساب موجوداً')),
              );
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _showRegisterPlaceholder(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('صفحة التسجيل التقليدي قريباً. استخدم Google أو الهاتف حالياً.')),
    );
  }

  // تصميم الزر الموحد بنمط النيون
  Widget _buildSocialButton(
      {required String label,
      required IconData icon,
      required Color color,
      required Color textColor,
      required VoidCallback onTap,
      bool isNeon = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          border: isNeon
              ? Border.all(color: Colors.orange.withOpacity(0.5), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isNeon ? Colors.orange.withOpacity(0.3) : Colors.black26,
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: GoogleFonts.cairo().fontFamily)),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.orange.withOpacity(0.2),
                  blurRadius: 40,
                  spreadRadius: 10)
            ],
          ),
          child: const Icon(
            Icons.shopping_bag_rounded, // Placeholder if logo.png not found
            size: 80,
            color: Colors.orange,
          ),
        ),
        const SizedBox(height: 10),
        Text("أشيائي",
            style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontFamily: GoogleFonts.cairo().fontFamily)),
      ],
    );
  }

  void _handleGoogleSignIn(BuildContext context) {
    // Placeholder for Google Sign-In
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تسجيل الدخول باستخدام Google قريباً')),
    );
  }

  void _handleAppleSignIn(BuildContext context) {
    // Placeholder for Apple Sign-In
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تسجيل الدخول باستخدام Apple ID قريباً')),
    );
  }

  void _showPhoneLogin(BuildContext context) {
    context.pushNamed('phone_input');
  }
}
