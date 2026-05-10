# أشيائي — استراتيجية اختبار الانحدار

**تاريخ الإنشاء:** 9 مايو 2026  
**الهدف:** حماية إصلاحات الواجهة الأمامية من الانهيار عند التحديثات المستقبلية  
**التركيز:** شريط التنقل السفلي، زر الكاميرا البرتقالي، زر الفلتر

---

## الهيكل التنظيمي

```
tests/regression/
├── README.md                  ← هذا الملف — نظرة عامة
├── playwright.config.ts       ← إعدادات Playwright (عبر المتصفحات)
├── specs/
│   ├── bottom-nav.spec.ts     ← اختبارات شريط التنقل السفلي
│   ├── camera-btn.spec.ts     ← اختبارات زر الكاميرا
│   ├── filter-btn.spec.ts     ← اختبارات زر الفلتر
│   └── responsiveness.spec.ts  ← اختبارات الاستجابية عبر الأحجام
├── utils/
│   ├── selectors.ts           ← محددات CSS مركزية
│   └── asserts.ts             ← دوال تحقق مساعدة
├── .github/
│   └── workflows/
│       └── regression-tests.yml  ← GitHub Actions CI/CD
├── reports/                   ← نتائج الاختبارات (مولّدة تلقائياً)
└── monitoring/
    └── alert-config.json      ← تكوين تنبيهات الرصد
```

---

## خارطة طريق تنفيذية

| الأولوية | المكوّن | الإطار | المدة التقديرية |
|----------|---------|--------|-----------------|
| 🥇 الأولى | Smoke Tests (أساسي) | Playwright + GitHub Actions | يوم واحد |
| 🥈 الثانية | Full Regression + Visual | Playwright + Percy | 2-3 أيام |
| 🥉 الثالثة | لوحة المراقبة + التنبيهات | Allure + Slack Webhook | 1-2 أيام |

---

## سير العمل المقترح

```
Git Push / PR
    │
    ▼
┌──────────────────┐
│  Smoke Tests     │  ← 3 دقائق (أولوية Critical)
│  (Chrome فقط)    │
└──────┬───────────┘
       │ فشل؟ ← إيقاف Merge ❌
       │ نجاح؟
       ▼
┌──────────────────┐
│  Full Regression │  ← 8 دقائق (Chrome + Firefox + Safari)
│  + Snapshots     │
└──────┬───────────┘
       │ فشل؟ ← إشعار Slack ❌
       │ نجاح؟
       ▼
    ✅ Merge جاهز