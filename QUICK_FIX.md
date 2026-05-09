# ⚡ خطوات سريعة لإصلاح ASHYAAE

## 🎯 ملخص سريع

التطبيق **يعمل** لكن Firestore محجوب. اتبع الخطوات التالية **الآن**:

---

## 🔧 الخطوات الفورية (5 دقائق)

### 1️⃣ افتح Google Cloud Console
```
https://console.cloud.google.com/home?project=ashyaae
```

### 2️⃣ فعّل الـ APIs (اضغط Enable)
```
https://console.cloud.google.com/apis/library/firestore.googleapis.com?project=ashyaae
→ Enable
```

### 3️⃣ كرّر للـ APIs الأخرى:
- [Identity Toolkit API](https://console.cloud.google.com/apis/library/identitytoolkit.googleapis.com)
- [Token Service API](https://console.cloud.google.com/apis/library/securetoken.googleapis.com)
- [Google+ API](https://console.cloud.google.com/apis/library/plus.googleapis.com)

### 4️⃣ ضبط API Key
```
https://console.cloud.google.com/apis/credentials?project=ashyaae
```
- ابحث عن: `AIzaSyCVFI...` أو `AIzaSyDz...`
- اضغط عليها
- Application restrictions: **None**
- API restrictions: حدد الـ APIs أعلاه
- Save

### 5️⃣ عد إلى Terminal واضغط `R`
```
R  (Hot Restart)
```

### 6️⃣ حدّث المتصفح
```
F5 (في المتصفح)
```

---

## ✅ ستلاحظ:

- ✓ الشاشة لن تكون بيضاء
- ✓ ستظهر البيانات أو طلب لإنشاء Index
- ✓ Google Sign-In سيعمل

---

## 📝 إذا ظهرت رسالة خطأ عن Indexes:

1. **انقر على الرابط في الرسالة** (يأخذك إلى Firebase Console)
2. اضغط **Create Index**
3. انتظر (قد يستغرق دقائق)
4. عد إلى المتصفح وحدّث F5

---

## 🏁 انتهيت عندما:

- [ ] جميع APIs مُفعّلة
- [ ] API Key مضبوط بدون قيود
- [ ] التطبيق يعرض البيانات (أو خيار إنشاء Index)
- [ ] Google Sign-In button يستجيب

---

## 🆘 إذا استمرت المشاكل:

جرّب:
```bash
# في Terminal
flutter clean
flutter pub get
flutter run -d chrome --web-port 65514
```

ثم كرّر الخطوات أعلاه.

---

**هذا يجب أن يحل 90% من المشاكل! ✨**
