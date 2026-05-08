# TODO — تحسين تطبيق أشيائي (اشيائي)

## Step 1
- [ ] تحديث RTL عالميًا داخل `lib/app.dart` (Directionality + locale).

## Step 2
- [ ] تحسين `HomeScreen`:
  - [ ] تعديل SearchBar لإزالة setState المتكرر + suffixIcon بذكاء عبر listener.
  - [ ] الحفاظ على نفس وظائف البحث والـ clear.

## Step 3
- [ ] تحسين `HomeCubit`:
  - [ ] إصلاح `loadMore()` للتعامل الآمن مع state في حالات الاستثناء بدون casts غير ضرورية.
  - [ ] تحسين منطق `catch` وتحديث paginationError.

## Step 4
- [ ] تحسين سلاسة الأداء بسيط:
  - [ ] تقليل إعادة حساب الفلاتر داخل `_emitFiltered` عند الإمكان.

## Step 5
- [ ] تنفيذ اختبارات:
  - [ ] `flutter test`

## Step 6
- [ ] تشغيل التطبيق يدويًا والتأكد من:
  - [ ] البحث/clear يعملان بدون تقطيع
  - [ ] RTL يعمل في كل الشاشة
  - [ ] pagination يعرض error عند فشل تحميل المزيد

