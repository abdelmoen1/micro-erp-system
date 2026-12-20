import { expect, test } from "@playwright/test";

// The landing page has no price list (owner decision 2026-12-20: prices are talked through with each
// shop). Even with priced plans on the API, the page shows none and never asks for them. Downloads:
// Google Play first, and the newest APK from GitHub beside it.

const plan = (id, code, name, months, price, staff) => ({
  id, code, name, description: null, duration_months: months, price, currency: "ILS",
  features: ["staff", "suppliers", "csv_import"], limits: { max_employees: staff },
});

const features = { staff: "دعوة موظفين جدد", suppliers: "تسجيل مشتريات ودفعات ومرتجعات الموردين", csv_import: "استيراد الأصناف من ملف" };

test("the landing page shows no prices, even when the admin has priced plans", async ({ page }) => {
  let asked = false;
  await page.route("**/api/v1/public/plans", (route) => {
    asked = true;
    return route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({ data: [plan(1, "monthly", "شهري", 1, "50.00", 2)], meta: { trial_days: 7, features } }),
    });
  });
  await page.goto("/");

  await expect(page.getByRole("heading", { name: "دفتر محلك، على جوالك" })).toBeVisible();
  await expect(page.locator("#pricing")).toHaveCount(0);
  await expect(page.getByRole("link", { name: "الأسعار" })).toHaveCount(0);
  await expect(page.locator("main")).not.toContainText("بالشهر");
  expect(asked).toBe(false);
});

test("the download offers Google Play and the newest APK from GitHub", async ({ page }) => {
  await page.goto("/");
  const section = page.locator("#app");
  await expect(section.getByRole("link", { name: /Google Play/ })).toHaveAttribute("href", "https://play.google.com/store/apps/details?id=com.hisbah.smartshop");
  await expect(section.getByRole("link", { name: "تنزيل مباشر (APK)" })).toHaveAttribute(
    "href",
    "https://github.com/abdelmoen1/micro-erp-system/releases/latest/download/hisbah.apk",
  );
  // The hero's download has it too.
  await expect(page.locator(".l-hero").getByRole("link", { name: "تنزيل مباشر (APK)" })).toBeVisible();
});
