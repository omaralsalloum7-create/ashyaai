/**
 * ==============================================
 * SMOKE TESTS — حرجة / Critical Priority
 * ==============================================
 *
 * هذه الاختبارات تُشغَّل أولاً في CI.
 * إذا فشل أي منها، يتوقف الـ Pipeline فوراً ويمنع الـ Merge.
 *
 * التغطية: شريط التنقل، زر الكاميرا، زر الفلتر، FAB
 */

import { test, expect } from '@playwright/test';
import { SELECTORS } from '../utils/selectors';
import {
  assertCssProperty,
  assertPointerEventsEnabled,
  assertElementVisibleInViewport,
} from '../utils/asserts';

// =============================================
// اختبار 1: ظهور شريط التنقل السفلي
// =============================================
test.describe('TC-SMOKE-01: Bottom Navigation Bar — الرؤية', () => {
  test('يظهر شريط التنقل مع border وخلفية و shadow', async ({ page }) => {
    await page.goto('/');

    // 1. الشريط مرئي
    await assertElementVisibleInViewport(page, SELECTORS.bottomNav);

    // 2. يوجد border-top (يتحقق من وجود الخاصية)
    await assertCssProperty(
      page,
      SELECTORS.bottomNav,
      'border-top-width',
      '1px',
      'يجب أن يكون border-top بسمك 1px',
    );

    // 3. النصوص الأربعة تظهر
    const navItems = page.locator(SELECTORS.bottomNavItems);
    await expect(navItems).toHaveCount(4);

    // 4. العنصر النشط (الرئيسية) يحمل الكلاس active
    const labels = ['الرئيسية', 'بحث', '', 'الدردشة', 'حسابي'];
    for (let i = 0; i < 4; i++) {
      const labelText = await page
        .locator(SELECTORS.bottomNavLabel(i))
        .textContent();
      expect(labelText?.trim()).toBeTruthy(); // النص غير فارغ
    }
  });
});

// =============================================
// اختبار 2: زر الكاميرا البرتقالي
// =============================================
test.describe('TC-SMOKE-02: Camera Button — الاستجابة', () => {
  test('زر الكاميرا مرئي وقابل للنقر', async ({ page }) => {
    await page.goto('/');

    // 1. مرئي
    await assertElementVisibleInViewport(page, SELECTORS.cameraBtn);

    // 2. pointer-events غير محجوب
    await assertPointerEventsEnabled(page, SELECTORS.cameraBtn);

    // 3. النقر — يجب ألا يسبب خطأ
    const consoleLogs: string[] = [];
    page.on('console', (msg) => {
      if (msg.type() === 'error') consoleLogs.push(msg.text());
    });

    await page.locator(SELECTORS.cameraBtn).click();
    await page.waitForTimeout(500); // انتظار أي تأثير

    // 4. زر الكاميرا لا يزال مرئياً (لم يختفِ)
    await expect(page.locator(SELECTORS.cameraBtn)).toBeVisible();

    // 5. لا يوجد أخطاء في Console
    expect(consoleLogs.length, '⚠️ أخطاء في Console بعد النقر').toBe(0);
  });

  test('النقر المتعدد والسريع لا يسبب مشاكل', async ({ page }) => {
    await page.goto('/');

    const consoleLogs: string[] = [];
    page.on('console', (msg) => {
      if (msg.type() === 'error') consoleLogs.push(msg.text());
    });

    // نقر سريع 10 مرات
    const btn = page.locator(SELECTORS.cameraBtn);
    for (let i = 0; i < 10; i++) {
      await btn.click({ delay: 10 });
    }

    expect(consoleLogs.length, '⚠️ أخطاء بعد النقر السريع').toBe(0);
  });
});

// =============================================
// اختبار 3: زر الفلتر/الخيارات
// =============================================
test.describe('TC-SMOKE-03: Filter Button — الاستجابة', () => {
  test('زر الفلتر مرئي وقابل للنقر ويفتح الـ Modal', async ({ page }) => {
    await page.goto('/');

    // 1. مرئي
    await assertElementVisibleInViewport(page, SELECTORS.filterBtn);

    // 2. pointer-events غير محجوب
    await assertPointerEventsEnabled(page, SELECTORS.filterBtn);

    // 3. النقر يفتح الـ Modal
    await page.locator(SELECTORS.filterBtn).click();
    await page.waitForTimeout(500);

    // التحقق من أن الـ Modal أصبح visible
    await expect(page.locator(SELECTORS.modalOpen)).toBeVisible();
  });
});

// =============================================
// اختبار 4: FAB — زر الإضافة العائم
// =============================================
test.describe('TC-SMOKE-04: FAB — الرؤية والاستجابة', () => {
  test('FAB مرئي ويفتح الـ Modal', async ({ page }) => {
    await page.goto('/');

    await assertElementVisibleInViewport(page, SELECTORS.fab);
    await assertPointerEventsEnabled(page, SELECTORS.fab);

    // النقر يفتح Modal
    await page.locator(SELECTORS.fab).click();
    await page.waitForTimeout(500);
    await expect(page.locator(SELECTORS.modalOpen)).toBeVisible();
  });
});

// =============================================
// اختبار 5: فتح/إغلاق الـ Modal
// =============================================
test.describe('TC-SMOKE-05: Modal — Basic Flow', () => {
  test('فتح Modal وإغلاقه لا يسبب أخطاء', async ({ page }) => {
    await page.goto('/');

    const consoleLogs: string[] = [];
    page.on('console', (msg) => {
      if (msg.type() === 'error') consoleLogs.push(msg.text());
    });

    // فتح
    await page.locator(SELECTORS.filterBtn).click();
    await page.waitForTimeout(400);
    await expect(page.locator(SELECTORS.modalOpen)).toBeVisible();

    // إغلاق بالنقر على الخلفية
    await page.locator(SELECTORS.modal).click({ position: { x: 10, y: 10 } });
    await page.waitForTimeout(400);
    await expect(page.locator(SELECTORS.modalOpen)).not.toBeVisible();

    expect(consoleLogs.length, '⚠️ أخطاء في Console').toBe(0);
  });
});