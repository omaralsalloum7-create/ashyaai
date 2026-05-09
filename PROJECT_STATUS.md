# 🎯 ملخص إعداد مشروع ASHYAAE

## ✅ ما تم إنجازه

### 1️⃣ تطبيق العمل (Running) ✓
- **المنفذ:** `http://localhost:65514`
- **الأوامر:**
  - في Terminal: `flutter run -d chrome --web-port 65514`
  - أو استخدم: `run_flutter.bat` (Windows)

### 2️⃣ Firebase مهيّأة ✓
- `firebase_options.dart` تم تحديثها مع `apiKey`
- Firebase Console: مُربوطة بـ `ashyaae` project

### 3️⃣ Google Sign-In جاهز ✓
- `AuthCubit.signInWithGoogle()` مُنفذة
- `PhoneInputScreen` تحتوي على زر Google
- معالجة أخطاء شاملة

### 4️⃣ اختبارات جاهزة ✓
- `test/widget_test.dart` - اختبارات شاملة
- تغطي: ProductModel, HomeState, SyrianFlagWidget

---

## ⚠️ ما يحتاج إلى تصحيح (من جانبك)

### 🔴 المشكلة الأساسية: اتصال Firestore
```
Error: net::ERR_ABORTED
```

**السبب المحتمل:**
- API `Cloud Firestore API` غير مُفعّلة
- API Key بدون صلاحيات كافية
- CORS blockage من Google Cloud

---

## 📋 الخطوات المطلوبة (يدويًا)

### خطوة 1️⃣: تفعيل الـ APIs

**اذهب إلى:**
```
https://console.cloud.google.com/apis/enabled?project=ashyaae
```

**تأكد من تفعيل (Enable):**
- ✓ Cloud Firestore API
- ✓ Identity Toolkit API
- ✓ Token Service API
- ✓ Google+ API

---

### خطوة 2️⃣: ضبط API Key

**اذهب إلى:**
```
https://console.cloud.google.com/apis/credentials?project=ashyaae
```

**جد API Key وعدّل:**
1. اضغط على Key (AIzaSyDz... أو AIzaSyCVFI...)
2. Application restrictions: اختر **None**
3. API restrictions: أضف الـ APIs أعلاه
4. اضغط **Save**

---

### خطوة 3️⃣: إعداد OAuth (اختياري لـ Google Sign-In)

**اذهب إلى:**
```
https://console.cloud.google.com/apis/consent?project=ashyaae
```

**اعدّ OAuth Consent Screen:**
- App name: أشيائي (ASHYAAE)
- Support email: sajad.vip56@gmail.com
- Scopes: email, profile, openid
- Test users: sajad.vip56@gmail.com

**أنشئ OAuth Client ID (Web):**
```
https://console.cloud.google.com/apis/credentials?project=ashyaae
```
- Application type: Web application
- Origins: http://localhost:65514
- Redirect URIs: http://localhost:65514/__/auth/callback

---

### خطوة 4️⃣: إنشاء Firestore Indexes (عند الحاجة)

**اذهب إلى:**
```
https://console.firebase.google.com/u/0/project/ashyaae/firestore/indexes
```

**أنشئ الفهارس:**
- Collection: `ads` | Fields: `is_active (Asc)`, `created_at (Desc)`
- Collection: `ads` | Fields: `governorate (Asc)`, `created_at (Desc)`
- Collection: `ads` | Fields: `category (Asc)`, `created_at (Desc)`

---

## 🚀 بعد إكمال الخطوات

### في Terminal:
```
R          (Hot Restart التطبيق)
```

### في المتصفح:
1. اضغط F5 لتحديث الصفحة
2. سترى البيانات إن كانت Firestore مُفعّلة ✓
3. أو ستطلب منك إنشاء Index ✓

---

## 📁 الملفات المهمة

| الملف | الوصف |
|------|--------|
| `SETUP_GUIDE.md` | الدليل الشامل الأصلي |
| `OAUTH_SETUP_GUIDE.md` | شرح مفصل لـ OAuth و Google Sign-In |
| `FIRESTORE_SETUP_STEPS.md` | خطوات تصحيح اتصال Firestore |
| `lib/firebase_options.dart` | تكوين Firebase (مُحدّث) |
| `lib/presentation/cubits/auth_cubit.dart` | منطق التحقق (جاهز) |
| `lib/presentation/screens/auth/phone_input_screen.dart` | شاشة التسجيل (مُحدّثة) |
| `test/widget_test.dart` | اختبارات شاملة |

---

## 🧪 تشغيل الاختبارات

### في Terminal:
```bash
flutter test test/widget_test.dart
```

### النتائج المتوقعة:
- ✓ ProductModel unit tests (7 اختبارات)
- ✓ HomeState unit tests (3 اختبارات)
- ✓ HomeCubit filtering tests (5 اختبارات)
- ✓ SyrianFlagWidget widget tests (5 اختبارات)
- ✓ HomeScreen widget tests (5 اختبارات)
- **المجموع: 25 اختبار**

---

## 🔗 الروابط السريعة

| الخدمة | الرابط |
|--------|--------|
| Google Cloud Console | https://console.cloud.google.com |
| Firebase Console | https://console.firebase.google.com |
| ASHYAAE Project | https://console.cloud.google.com/home?project=ashyaae |
| APIs Dashboard | https://console.cloud.google.com/apis/enabled?project=ashyaae |
| Credentials | https://console.cloud.google.com/apis/credentials?project=ashyaae |
| Firestore DB | https://console.firebase.google.com/u/0/project/ashyaae/firestore |
| Firestore Indexes | https://console.firebase.google.com/u/0/project/ashyaae/firestore/indexes |

---

## 💾 التطبيق المحلي

### بدء التطبيق:
```bash
cd c:\Users\Lenovo\Downloads\ashyaai
flutter run -d chrome --web-port 65514
```

### أوامر Flutter:
- `r` - Hot reload
- `R` - Hot restart
- `q` - Quit

### عناوين الصفحات:
- **الرئيسية:** http://localhost:65514/
- **تسجيل:** http://localhost:65514/auth/phone
- **OTP:** http://localhost:65514/auth/otp?phone=...&vid=...
- **إضافة إعلان:** http://localhost:65514/add-ad
- **البحث:** http://localhost:65514/search
- **الدردشة:** http://localhost:65514/chat
- **الملف الشخصي:** http://localhost:65514/profile

---

## 📊 حالة المشروع

```
مشروع: ASHYAAE ✓
├── Firebase: مُهيّأة ✓
├── APIs: بانتظار التفعيل ⏳
├── OAuth: معدّة (متطلب يدوي) ⏳
├── Firestore: خطأ اتصال ❌
├── Indexes: معدّة (متطلب يدوي) ⏳
├── التطبيق: يعمل بنجاح ✓
└── الاختبارات: جاهزة ✓
```

---

## ❓ أسئلة شائعة

**س: كيف أختبر Google Sign-In؟**
ج: 
1. أكمل خطوات OAuth
2. اذهب إلى `/auth/phone`
3. اضغط على زر Google
4. استخدم `sajad.vip56@gmail.com`

**س: ماذا أفعل إذا كان Firestore بطيء؟**
ج:
1. تأكد من تفعيل APIs
2. أنشئ الفهارس المطلوبة
3. استخدم `forceRefresh: false` في الـ Cubit

**س: كيف أصحح أخطاء CORS؟**
ج:
1. تأكد من إضافة `localhost:65514` في Authorized Origins
2. استخدم `Application restrictions: None` للـ API Key

---

## 📞 الاتصال بالدعم

**صاحب المشروع:** sajad.vip56@gmail.com  
**Project ID:** ashyaae  
**منطقة Google Cloud:** (تحقق من console.cloud.google.com)

---

**آخر تحديث:** May 9, 2026  
**الحالة:** مُستقرة بانتظار تفعيل Firestore APIs
