# TODO — تحسين تطبيق أشيائي (اشيائي)

## Step 1
- [x] تحديث RTL عالميًا داخل `lib/app.dart` (Directionality + locale).

## Step 2
- [x] تحسين `HomeScreen`:
  - [x] تعديل SearchBar لإزالة setState المتكرر + suffixIcon بذكاء عبر listener.
  - [x] الحفاظ على نفس وظائف البحث والـ clear.

## Step 3
- [x] تحسين `HomeCubit`:
  - [x] إصلاح `loadMore()` للتعامل الآمن مع state في حالات الاستثناء بدون casts غير ضرورية.
  - [x] تحسين منطق `catch` وتحديث paginationError.

## Step 4
- [x] تحسين سلاسة الأداء بسيط:
  - [x] تقليل إعادة حساب الفلاتر داخل `_emitFiltered` عند الإمكان.

## Step 5
- [ ] تنفيذ اختبارات:
  - [ ] `flutter test`

## Step 6
- [ ] تشغيل التطبيق يدويًا والتأكد من:
  - [ ] البحث/clear يعملان بدون تقطيع
  - [ ] RTL يعمل في كل الشاشة
  - [ ] pagination يعرض error عند فشل تحميل المزيد

## Step 7
- [x] ربط التبويبات الأربع عبر GoRouter (`StatefulShellRoute.indexedStack`)
  - [x] Home / Search / Chat / Profile
  - [x] تحديث `MainScaffold` ليدعم `StatefulNavigationShell`

## Step 8 — Diagnostics Package (No MaterialLocalizations found)
- [ ] إنشاء الحزمة الداخلية تحت `lib/core/diagnostics/`
  - [ ] `diagnostic_models.dart`
  - [ ] `material_localization_checker.dart`
  - [ ] `pubspec_checker.dart`
  - [ ] `diagnostic_report_builder.dart`
  - [ ] `diagnostic_overlay.dart`
  - [ ] `diagnostic_logger.dart`
- [ ] دمج اختياري في `lib/app.dart` عبر `enableDiagnosticsOverlay`
- [ ] إضافة مثال استخدام `example_usage.dart`
- [ ] إضافة توثيق `lib/core/diagnostics/README.md`
- [ ] دعم RTL/العربية في الرسائل والتقارير
- [ ] دعم copy report إلى Clipboard
