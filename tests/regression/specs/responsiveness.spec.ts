/**
 * ==============================================
 * FULL REGRESSION — اختبارات الاستجابية
 * ==============================================
 *
 * تُشغَّل على أحجام شاشات متعددة (360px → 1920px)
 * للتأكد من أن الإصلاحات لا تنكسر عند أي حجم.
 *
 * الأولوية: High
 */

import { test, expect } from '@playwright/test';
import { SELECTORS } from '../utils/selectors';
import {
  assertElementVisibleInViewport,
  assertPointerEventsEnabled,
  captureSnapshot,
} from '../utils/asserts';

// نطاقات الشاشة التي سيُجرى عليها الاختبار
const VIEWPORTS = {
  'mobile-small': { width: 360, height: 800 },    // Galaxy S8
  'mobile-medium': { width: 390, height: 844 },   // iPhone 14
  'mobile-large': { width: 414, height: 896 },     // iPhone 11 PM
  'tablet-portrait': { width: 768, height: 1024 },  // iPad
  'tablet-landscape': { width: 1024, height: 768 },
  'desktop': { width: 1440, height: 900 },
  'desktop-wide': { width: 1920, height: 1080 },
};

// =============================================
// اختبار 1: شريط التنقل مرئي في كل الأحجام
// =============================================
for (const [deviceName, viewport] of Object.entries(VIEWPORTS)) {
  test.describe(`TC-RESP-01: Bottom Nav في ${deviceName}`, () => {
    test.use({ viewport });

    test('الشريط مرئي وجميع النصوص الأربعة تظهر', async ({ page }) => {
      await page.goto('/');

      // 1. الشريط مرئي ضمن viewport
      await assertElementVisibleInViewport(page, SELECTORS.bottomNav);

      // 2. الأزرار الأربعة موجودة
      const navButtons = page.locator(SELECTORS.bottomNavItems);
      await expect(navButtons).toHaveCount(4);

      // 3. النصوص غير مقطوعة
      const labels = await navButtons.allTextContents();
      for (const label of labels) {
        expect(label.trim().length).toBeGreaterThanOrEqual(4); // أقل كلمة "بحث"
      }

      // 4. سكرينشوت
      await captureSnapshot(page, `bottom-nav-${deviceName}`);
    });
  });
}

// =============================================
// اختبار 2: زر الكاميرا + الفلتر مرئيان وقابلان للنقر
// =============================================
for (const [deviceName, viewport] of Object.entries(VIEWPORTS)) {
  test.describe(`TC-RESP-02: أزرار البحث في ${deviceName}`, () => {
    test.use({ viewport });

    test('زر الكاميرا وزر الفلتر مرئيان', async ({ page }) => {
      await page.goto('/');

      // كاميرا
      await assertElementVisibleInViewport(page, SELECTORS.cameraBtn);
      await assertPointerEventsEnabled(page, SELECTORS.cameraBtn);

      // فلتر
      await assertElementVisibleInViewport(page, SELECTORS.filterBtn);
      await assertPointerEventsEnabled(page, SELECTORS.filterBtn);

      // سكرينشوت
      await captureSnapshot(page, `search-buttons-${deviceName}`);
    });
  });
}

// =============================================
// اختبار 3: FAB مرئي وغير متداخل
// =============================================
for (const [deviceName, viewport] of Object.entries(VIEWPORTS)) {
  test.describe(`TC-RESP-03: FAB في ${deviceName}`, () => {
    test.use({ viewport });

    test('FAB مرئي ولا يتداخل مع التنقل السفلي', async ({ page }) => {
      await page.goto('/');

      // 1. مرئي
      await assertElementVisibleInViewport(page, SELECTORS.fab);

      // 2. pointer-events غير محجوب
      await assertPointerEventsEnabled(page, SELECTORS.fab);

      // 3. التحقق من عدم تداخل FAB مع Bottom Nav:
      const fabBox = await page.locator(SELECTORS.fab).boundingBox();
      const navBox = await page.locator(SELECTORS.bottomNav).boundingBox();

      if (fabBox && navBox) {
        // FAB يجب أن يكون أعلى من Bottom Nav
        expect(
          fabBox.y + fabBox.height,
          '⚠️ FAB يتداخل مع Bottom Nav!',
        ).toBeLessThanOrEqual(navBox.y);
      }

      await captureSnapshot(page, `fab-${deviceName}`);
    });
  });
}

// =============================================
// اختبار 4: الـ Modal يفتح ويُغلَق بشكل صحيح
// =============================================
for (const [deviceName, viewport] of Object.entries(VIEWPORTS)) {
  test.describe(`TC-RESP-04: Modal في ${deviceName}`, () => {
    test.use({ viewport });

    test('فتح وإغلاق Modal', async ({ page }) => {
      await page.goto('/');

      // فتح
      await page.locator(SELECTORS.filterBtn).click();
      await page.waitForTimeout(500);
      await expect(page.locator(SELECTORS.modalOpen)).toBeVisible();

      // التحقق من وجود محتوى الـ Modal
      await expect(page.locator(SELECTORS.modalTitle)).toBeVisible();
      await expect(page.locator(SELECTORS.uploadArea)).toBeVisible();
      await expect(page.locator(SELECTORS.submitBtn)).toBeVisible();

      await captureSnapshot(page, `modal-open-${deviceName}`);

      // إغلاق
      await page.locator(SELECTORS.modal).click({ position: { x: 10, y: 10 } });
      await page.waitForTimeout(500);
      await expect(page.locator(SELECTORS.modalOpen)).not.toBeVisible();
    });
  });
}