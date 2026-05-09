# 🔐 إعداد OAuth 2.0 و Google Sign-In

## 📍 الهدف
تفعيل تسجيل الدخول عبر Google وإعداد شاشة الموافقة (OAuth Consent Screen) مع OAuth 2.0 Client ID لـ ASHYAAE.

---

## ✅ الخطوة 1: إعداد OAuth Consent Screen

### 1.1 الوصول إلى Consent Screen

**تذهب إلى:**
```
Google Cloud Console (console.cloud.google.com)
  ↓
اختر project: ashyaae
  ↓
APIs & Services → OAuth consent screen
```

**الرابط المباشر:**
```
https://console.cloud.google.com/apis/consent?project=ashyaae
```

---

### 1.2 اختر User Type

1. اضغط **Create** (أو Edit إن كانت موجودة)
2. اختر **User Type**: 
   - ✓ **External** (للـ Development/Testing)
3. اضغط **Create**

---

### 1.3 ملء معلومات التطبيق

**Fill in these fields:**

| الحقل | القيمة |
|------|--------|
| **App name** | أشيائي (ASHYAAE) |
| **User support email** | sajad.vip56@gmail.com |
| **App logo** (اختياري) | صورة التطبيق |

---

### 1.4 إضافة Scopes (الصلاحيات)

في قسم **Scopes**:

1. اضغط **Add or Remove Scopes**
2. ابحث وأضف:
   - ✓ `.../auth/userinfo.email` (إرسال رسائل البريد الإلكتروني)
   - ✓ `.../auth/userinfo.profile` (الملف الشخصي الأساسي)
   - ✓ `openid` (معرف المستخدم الفريد)

3. اضغط **Update**
4. اضغط **Save and Continue**

---

### 1.5 إضافة Test Users

في قسم **Test users**:

1. اضغط **Add Users**
2. أضف البريد الإلكتروني:
   ```
   sajad.vip56@gmail.com
   ```
3. اضغط **Add**
4. اضغط **Save and Continue**
5. اضغط **Back to Dashboard**

---

## ✅ الخطوة 2: إنشاء OAuth 2.0 Client ID

### 2.1 الوصول إلى Credentials

**تذهب إلى:**
```
Google Cloud Console (console.cloud.google.com)
  ↓
اختر project: ashyaae
  ↓
APIs & Services → Credentials
```

**الرابط المباشر:**
```
https://console.cloud.google.com/apis/credentials?project=ashyaae
```

---

### 2.2 إنشاء Client ID جديد

1. اضغط **+ Create Credentials**
2. اختر **OAuth 2.0 Client ID**
3. سيطلب منك تفعيل OAuth 2.0 API (اضغط **Configure Consent Screen** إن لزم)
4. بعد التأكيد، اختر **Application type**:
   - ✓ **Web application**

---

### 2.3 ملء تفاصيل Web Application

**Name:**
```
ASHYAAE Web Dev Client
```

**Authorized JavaScript origins:**
```
http://localhost
http://localhost:65514
http://127.0.0.1:65514
```

**Authorized redirect URIs:**
```
http://localhost:65514/
http://localhost:65514/__/auth/callback
http://127.0.0.1:65514/
http://127.0.0.1:65514/__/auth/callback
```

---

### 2.4 نسخ البيانات

بعد الضغط على **Create**:

1. ستظهر نافذة بـ **Client ID** و **Client Secret**
2. **نسخ:**
   - **Client ID**: `xxxxxxxxxxxxx.apps.googleusercontent.com`
   - **Client Secret**: `xxxxxxxxxxxxxxxx` (احفظه بأمان)

3. اضغط **OK**

---

## 📝 تحديث Firebase Configuration (Web)

### في `lib/firebase_options.dart`

تأكد من وجود **iosClientId** (مهم للـ Google Sign-In على الويب):

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyCVFI7cUQz491rgwJdXnVkeCDbjrunQZgU',
  appId: '1:158913704400:web:ashyaae_web_app',
  messagingSenderId: '158913704400',
  projectId: 'ashyaae',
  authDomain: 'ashyaae.firebaseapp.com',
  storageBucket: 'ashyaae.firebasestorage.app',
  // ⚠️ مهم: هذا هو Client ID من Google Cloud Console
  iosClientId: '936394522745-345i2h0i4nda8ian5qgngbh5jouabdgj.apps.googleusercontent.com',
  measurementId: 'G-2NV0ZXYPZP',
);
```

---

## ✅ الخطوة 3: تفعيل Google Sign-In API

**تأكد من تفعيل:**

1. اذهب إلى: `APIs & Services → Enabled APIs & Services`
2. ابحث عن **Google+ API**
3. اضغط **Enable** (إن لم تكن مفعلة)

---

## 🧪 اختبار Google Sign-In

### في التطبيق:

1. **شغّل التطبيق:**
   ```bash
   flutter run -d chrome --web-port 65514
   ```

2. **اذهب إلى الشاشة:**
   - `http://localhost:65514/auth/phone`

3. **ابحث عن زر "تسجيل الدخول عبر Google"**
4. **اضغط عليه وتابع التعليمات**

### العملية المتوقعة:
1. ستُفتح نافذة Google Sign-In
2. اختر حساب `sajad.vip56@gmail.com`
3. في المرة الأولى، ستُطلب الموافقة على الصلاحيات
4. بعد الموافقة، ستُعود إلى التطبيق

---

## 📊 التحقق من الإعدادات

### في Browser Console (F12):

```javascript
// تحقق من Google Sign-In
firebase.auth().signInWithPopup(
  new firebase.auth.GoogleAuthProvider()
).then(result => {
  console.log('✓ Google Sign-In Success:', result.user.email);
}).catch(error => {
  console.log('✗ Error:', error.message);
});
```

---

## ❓ استكشاف الأخطاء

### الخطأ: "popup_blocked_by_browser"
**الحل:**
- اسمح بـ Popups من `localhost:65514`
- تحقق من Browser settings

### الخطأ: "INVALID_CLIENT"
**الحل:**
- تحقق من `iosClientId` في `firebase_options.dart`
- تأكد من توافق Client ID

### الخطأ: "REDIRECT_MISMATCH"
**الحل:**
- تأكد من إضافة `http://localhost:65514/__/auth/callback` في Redirect URIs
- أعد تشغيل التطبيق (Hot Restart)

### الخطأ: "Access denied"
**الحل:**
- تأكد من إضافة `sajad.vip56@gmail.com` كـ Test User
- اختر User Type: **External** (ليس Internal)

---

## 📋 قائمة التحقق النهائية

### في Google Cloud Console:
- [ ] OAuth Consent Screen مُعدّة
  - [ ] App name: "أشيائي (ASHYAAE)"
  - [ ] Support email: sajad.vip56@gmail.com
  - [ ] Scopes: email, profile, openid
  - [ ] Test users: sajad.vip56@gmail.com

- [ ] OAuth 2.0 Client ID (Web) مُنشأ
  - [ ] Name: ASHYAAE Web Dev Client
  - [ ] JavaScript origins: localhost:65514
  - [ ] Redirect URIs: localhost:65514/__/auth/callback

- [ ] Google+ API مُفعّلة

### في التطبيق:
- [ ] `firebase_options.dart` فيها `iosClientId` صحيح
- [ ] التطبيق يعمل على `http://localhost:65514`
- [ ] Google Sign-In button ظاهر في الشاشة

---

## 🔗 الروابط المهمة

| الأداة | الرابط |
|------|-------|
| Google Cloud Console | https://console.cloud.google.com |
| Firebase Console | https://console.firebase.google.com |
| OAuth Consent Screen | https://console.cloud.google.com/apis/consent?project=ashyaae |
| Credentials | https://console.cloud.google.com/apis/credentials?project=ashyaae |
| Google+ API | https://console.cloud.google.com/apis/library/plus.googleapis.com |

---

## 📚 الملفات المتعلقة

- `lib/firebase_options.dart` - تكوين Firebase
- `lib/presentation/cubits/auth_cubit.dart` - منطق التحقق
- `lib/presentation/screens/auth/phone_input_screen.dart` - شاشة Google Sign-In
- `SETUP_GUIDE.md` - الدليل الشامل

---

**ملاحظة:** بعد اكمال هذه الخطوات، Google Sign-In سيعمل بشكل كامل! ✅
