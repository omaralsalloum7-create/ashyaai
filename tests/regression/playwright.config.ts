import { defineConfig, devices } from '@playwright/test';

/**
 * إعدادات Playwright لاختبارات انحدار تطبيق أشيائي
 * Ashyaai — Regression Test Configuration
 *
 * @see https://playwright.dev/docs/test-configuration
 */
export default defineConfig({
  // دليل ملفات الاختبارات
  testDir: './specs',

  // مهلة كل اختبار — 30 ثانية كافية للـ Flutter Web
  timeout: 30_000,

  // عدد مرات إعادة المحاولة عند الفشل
  retries: process.env.CI ? 2 : 0,

  // استخدام كل الـ CPU cores المتاحة لتسريع التنفيذ
  workers: process.env.CI ? 4 : undefined,

  // تقرير النتائج
  reporter: [
    ['list'],                         // تقرير نصي في الـ terminal
    ['html', { outputFolder: './reports/html' }], // تقرير HTML تفاعلي
    ['json', { outputFile: './reports/results.json' }], // JSON للتحليل
    ...(process.env.CI
      ? [['@percy/playwright', { outputFolder: './reports/percy' }]]
      : []),
  ],

  // ========== الإعدادات المشتركة لكل الاختبارات ==========
  use: {
    // قاعدة URL — غيّر حسب البيئة
    baseURL: process.env.BASE_URL || 'http://localhost:65514',

    // التقط سكرينشوت عند الفشل فقط (لتوفير المساحة)
    screenshot: 'only-on-failure',

    // سجّل الفيديو عند الفشل فقط
    video: 'retain-on-failure',

    // تتبّع الـ network requests
    trace: 'retain-on-failure',

    // تجاهل أخطاء HTTPS (للبيئات المحلية)
    ignoreHTTPSErrors: true,
  },

  // ========== المشاريع — كل مشروع = متصفح + حجم شاشة ==========
  projects: [
    // ---------- SMOKE TESTS — تعمل أولاً (Critical Priority) ----------
    {
      name: 'smoke-chrome-mobile',
      testMatch: /smoke-critical\.spec\.ts/,
      use: {
        browserName: 'chromium',
        ...devices['iPhone 12'], // 390x844
      },
    },

    // ---------- FULL REGRESSION — تعمل على PR ----------
    {
      name: 'chrome-mobile',
      use: {
        browserName: 'chromium',
        ...devices['iPhone 12'], // 390x844
      },
    },
    {
      name: 'chrome-small-mobile',
      use: {
        browserName: 'chromium',
        viewport: { width: 360, height: 800 }, // Galaxy S8
      },
    },
    {
      name: 'chrome-tablet',
      use: {
        browserName: 'chromium',
        ...devices['iPad Pro 11'], // 834x1194
      },
    },
    {
      name: 'chrome-desktop',
      use: {
        browserName: 'chromium',
        viewport: { width: 1440, height: 900 },
      },
    },
    {
      name: 'chrome-wide-desktop',
      use: {
        browserName: 'chromium',
        viewport: { width: 1920, height: 1080 },
      },
    },
    {
      name: 'firefox-mobile',
      use: {
        browserName: 'firefox',
        viewport: { width: 390, height: 844 },
      },
    },
    {
      name: 'webkit-mobile', // Safari
      use: {
        browserName: 'webkit',
        ...devices['iPhone 12'],
      },
    },
  ],

  // ========== خوادم محلية ==========
  // إذا أردت أن Playwright يشغّل Flutter تلقائياً:
  // webServer: {
  //   command: 'flutter run -d chrome --web-port 65514 --web-renderer canvaskit',
  //   port: 65514,
  //   timeout: 60_000,
  //   reuseExistingServer: !process.env.CI,
  // },
});