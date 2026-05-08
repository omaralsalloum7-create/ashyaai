# TODO — تحسين تطبيق أشيائي (اشيائي)

## Step 1
- [x] تحديث RTL عالميًا داخل `lib/app.dart` (Directionality + locale).

## Step 2
- [x] تحسين `HomeScreen`:
  - [x] تعديل SearchBar لإزالة setState المتكرر + suffixIcon بذكاء عبر listener.
  - [x] الحفاظ على نفس وظائف البحث والـ clear.

## Step 3
- [ ] تحسين `HomeCubit`:
  - [ ] إصلاح `loadMore()` للتعامل الآمن مع state في حالات الاستثناء بدون casts غير ضرورية.
  - [ ] تحسين منطق `catch` وتحديث paginationError.

## Step 4
- [ ] تحسين سلاسة الأداء بسيط:
  - [ ] تقليل إعادة حساب الفلاتر داخل `_emitFiltered` عند الإمكان.

## Step 5
- [ ] ربط التبويبات عبر GoRouter:
  - [x] تحويل الصفحة الرئيسية إلى `StatefulShellRoute.indexedStack`.
  - [x] ربط التبويبات الأربعة (الرئيسية/البحث/الدردشة/حسابي) في `app.dart`.
  - [x] تحديث `MainScaffold` لدعم `StatefulNavigationShell`.

## Step 6
- [ ] تنفيذ اختبارات:
  - [ ] `flutter analyze`
  - [ ] `flutter test`

## Step 7
- [ ] تشغيل التطبيق يدويًا والتأكد من:
  - [ ] البحث/clear يعملان بدون تقطيع
  - [ ] RTL يعمل في كل الشاشة
  - [ ] pagination يعرض error عند فشل تحميل المزيد
  - [ ] تنقل BottomNavigation يعمل بين التبويبات الأربعة

