# 🔧 خطوات تصحيح اتصال Firestore

## المشكلة الحالية
```
Error: net::ERR_ABORTED
GET request to firestore.googleapis.com failed
```

التطبيق **يعمل** لكن لا يستطيع الاتصال بـ Firestore.

---

## ✅ الخطوات المطلوبة (يدويًا في Google Cloud Console)

### 1️⃣ تفعيل الـ APIs المطلوبة

**تذهب إلى:**
```
Google Cloud Console → ashyaae project → APIs & Services → Enabled APIs & Services
```

**تأكد من تفعيل:**
- ✓ **Cloud Firestore API**
- ✓ **Identity Toolkit API** 
- ✓ **Token Service API**
- ✓ **Google+ API** (اختياري - فقط للـ Google Sign-In)

**كيفية التفعيل:**
1. اضغط **+ Enable APIs and Services**
2. ابحث عن الـ API
3. اضغط **Enable**

---

### 2️⃣ ضبط الـ API Key بدون قيود

**تذهب إلى:**
```
Google Cloud Console → ashyaae → APIs & Services → Credentials
```

**جد الـ API Key:**
- ابحث عن Key يبدأ بـ `AIzaSyDz...` أو `AIzaSyCVFI...`
- إذا لم يكن موجوداً، اضغط **+ Create Credentials** → **API Key**

**ضبط Key:**
1. اضغط على الـ Key
2. في **Application restrictions**:
   - اختر **None** (للـ localhost development)
3. في **API restrictions**:
   - اختر **Unrestricted** 
   - أو حدد يدويًا: `Cloud Firestore API`, `Identity Toolkit API`, `Token Service API`
4. اضغط **Save**

---

### 3️⃣ إضافة OAuth 2.0 Client ID للـ Web

**تذهب إلى:**
```
Google Cloud Console → ashyaae → APIs & Services → Credentials
```

**إنشاء Client ID جديد:**
1. اضغط **+ Create Credentials** → **OAuth 2.0 Client ID**
2. اختر **Web application**
3. أضف الأسماء:
   - **Name**: `ASHYAAE Web Dev Client`

4. في **Authorized JavaScript origins**، أضف:
   ```
   http://localhost
   http://localhost:65514
   http://127.0.0.1:65514
   ```

5. في **Authorized redirect URIs**، أضف:
   ```
   http://localhost:65514/
   http://localhost:65514/__/auth/callback
   http://127.0.0.1:65514/
   http://127.0.0.1:65514/__/auth/callback
   ```

6. اضغط **Create**

7. **نسخ الـ Client ID** (قد تحتاج له لاحقاً)

---

### 4️⃣ إنشاء Firestore Indexes (عند الحاجة)

عندما تضغط "إعادة المحاولة" في التطبيق:

- إذا ظهرت رسالة خطأ تتضمن رابط Firebase Console
- **انقر على الرابط مباشرة**
- سيأخذك إلى Firebase Console لإنشاء الفهرس المطلوب
- اضغط **Create Index** وانتظر (قد يستغرق دقائق)

**أو يدويًا:**
1. تذهب إلى [Firebase Console](https://console.firebase.google.com)
2. اختر project `ashyaae`
3. اذهب إلى **Firestore Database** → **Indexes**
4. اضغط **Create Index**
5. أضف الفهارس التالية (إذا لزمت):

   **Composite Indexes:**
   - Collection: `ads` | Fields: `created_at (Desc)`
   - Collection: `ads` | Fields: `is_active (Asc)`, `created_at (Desc)`
   - Collection: `ads` | Fields: `governorate (Asc)`, `created_at (Desc)`
   - Collection: `ads` | Fields: `category (Asc)`, `created_at (Desc)`

---

### 5️⃣ التحقق من Firestore Rules

**تذهب إلى:**
```
Firebase Console → ashyaae → Firestore Database → Rules
```

**تأكد من وجود هذه الـ Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // السماح للجميع بقراءة الإعلانات النشطة
    match /ads/{document=**} {
      allow read: if resource.data.is_active == true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.owner_id || request.auth.token.admin == true;
    }
    
    // السماح لكل مستخدم بقراءة وتحديث بيانات نفسه فقط
    match /users/{uid} {
      allow read: if request.auth.uid == uid;
      allow update: if request.auth.uid == uid;
    }
  }
}
```

اضغط **Publish**

---

## 🔄 بعد اتمام الخطوات

### في التطبيق:
1. اعد تشغيل التطبيق: اضغط `R` في Terminal
2. حديّث الصفحة في المتصفح (F5)
3. اضغط زر "إعادة المحاولة"
4. الآن يجب أن ترى البيانات! ✅

---

## 📊 اختبار الاتصال

### في Browser Console (F12):
```javascript
// تحقق من الاتصال بـ Firebase
firebase.firestore().collection('ads').limit(1).get()
  .then(() => console.log('✓ Firestore Connected'))
  .catch(e => console.log('✗ Error:', e.message))
```

---

## ❓ استكشاف الأخطاء

### إذا استمرت الأخطاء:

**خطأ: PERMISSION_DENIED**
→ تحقق من Firestore Rules

**خطأ: Indexes مفقودة**
→ تابع الرابط في رسالة الخطأ أو أنشئ يدويًا

**خطأ: Invalid API Key**
→ تأكد من `apiKey` في `firebase_options.dart`

**خطأ: CORS issues**
→ تأكد من إضافة `localhost:65514` في OAuth Client ID

---

## 📋 قائمة التحقق النهائية

- [ ] تفعيل Cloud Firestore API
- [ ] API Key مضبوط بدون قيود (None)
- [ ] OAuth Client ID متضمن لـ localhost:65514
- [ ] firebase_options.dart يحتوي على apiKey
- [ ] Firestore Rules منشورة
- [ ] Indexes مُنشأة (عند الحاجة)
- [ ] التطبيق يعمل على http://localhost:65514

---

**ملاحظة:** جميع الخطوات السابقة موثقة في `SETUP_GUIDE.md` أيضاً.
