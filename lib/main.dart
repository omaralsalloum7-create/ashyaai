import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/ad_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initError = await _initializeApp();

  runApp(
    initError != null ? _ErrorApp(message: initError) : const AshyaaiApp(),
  );
}

// ─── تهيئة التطبيق ────────────────────────────────────────────────────────────

/// يُهيّئ Firebase والخدمات المعتمدة عليه بالترتيب الصحيح.
/// يعيد رسالة الخطأ إن فشل، أو null إن نجح كل شيء.
Future<String?> _initializeApp() async {
  // 1. Firebase أولاً — كل شيء يعتمد عليه
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('[Init] Firebase ✓');
  } catch (e, st) {
    debugPrint('[Init] Firebase ✗ $e\n$st');
    return 'فشل الاتصال بالخادم. تحقق من اتصالك بالإنترنت وأعد المحاولة.';
  }

  // 2. خدمة الإعلانات — اختيارية، لا توقف التطبيق عند فشلها
  try {
    await AdService.initialize();
    debugPrint('[Init] AdService ✓');
  } catch (e) {
    // نسجّل الخطأ فقط — التطبيق يعمل بدون إعلانات
    debugPrint('[Init] AdService ✗ (non-fatal) $e');
  }

  return null;
}

// ─── شاشة الخطأ عند فشل التهيئة ──────────────────────────────────────────────

/// تظهر فقط عند فشل Firebase — تعطي المستخدم خياراً لإعادة المحاولة.
class _ErrorApp extends StatelessWidget {
  final String message;

  const _ErrorApp({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 64, color: Colors.orange),
                const SizedBox(height: 24),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                  onPressed: () async {
                    // إعادة تشغيل التهيئة بدون إعادة تشغيل التطبيق
                    final error = await _initializeApp();
                    if (error == null) {
                      runApp(const AshyaaiApp());
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
