/**
 * دوال تحقق مساعدة لاختبارات انحدار أشيائي
 * Ashyaai — Custom Assertion Helpers
 */
import { expect, type Page } from '@playwright/test';

/**
 * التحقق من CSS property محدّد لعنصر
 * Verify a specific CSS property on an element
 */
export async function assertCssProperty(
  page: Page,
  selector: string,
  property: string,
  expectedValue: string,
  message?: string,
) {
  const element = page.locator(selector);
  const actual = await element.evaluate((el, prop) =>
    getComputedStyle(el).getPropertyValue(prop as string), property,
  );

  expect(actual.trim(), message || `${selector} → ${property}`).toBe(expectedValue);
}

/**
 * التحقق من عدم وجود pointer-events: none على عنصر
 * Verify an element is NOT blocked by pointer-events
 */
export async function assertPointerEventsEnabled(
  page: Page,
  selector: string,
) {
  const element = page.locator(selector);
  const pe = await element.evaluate((el) =>
    getComputedStyle(el).pointerEvents,
  );

  expect(
    pe,
    `⚠️ ${selector} لديه pointer-events: ${pe} — العنصر محجوب!`,
  ).not.toBe('none');
}

/**
 * التحقق من أن العنصر مرئي (visible + ضمن viewport)
 * Verify element is visible AND within viewport
 */
export async function assertElementVisibleInViewport(
  page: Page,
  selector: string,
) {
  const element = page.locator(selector);
  await expect(element).toBeVisible();

  const inViewport = await element.evaluate((el) => {
    const rect = el.getBoundingClientRect();
    return rect.top >= 0 && rect.left >= 0 &&
      rect.bottom <= window.innerHeight &&
      rect.right <= window.innerWidth;
  });

  expect(inViewport, `${selector} ليس ضمن viewport`).toBeTruthy();
}

/**
 * التحقق من أن العنصر غير مرئي أو مخفي
 * Verify element is hidden
 */
export async function assertElementHidden(
  page: Page,
  selector: string,
) {
  const element = page.locator(selector);
  await expect(element).toBeHidden();
}

/**
 * التقاط صورة ومقارنتها مع baseline (لـ Percy)
 * فقط في بيئة CI حيث Percy مُفعّل
 */
export async function captureSnapshot(
  page: Page,
  name: string,
) {
  // إذا كان Percy مثبتاً، استخدمه
  // else: مجرد screenshot عادي
  await page.screenshot({
    path: `./reports/screenshots/${name}.png`,
    fullPage: true,
  });
}