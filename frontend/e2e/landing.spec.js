import { expect, test } from "@playwright/test";

// The landing page's price list. The API is mocked with the shape of PublicPlanController: the plans
// the platform admin has priced and turned on, and the trial a new store gets.

const plan = (id, code, name, months, price, staff) => ({
  id, code, name, description: null, duration_months: months, price, currency: "ILS",
  features: ["staff", "suppliers", "csv_import"], limits: { max_employees: staff },
});

const features = { staff: "دعوة موظفين جدد", suppliers: "تسجيل مشتريات ودفعات ومرتجعات الموردين", csv_import: "استيراد الأصناف من ملف" };

const mockPlans = (page, body, status = 200) =>
  page.route("**/api/v1/public/plans", (route) => route.fulfill({ status, contentType: "application/json", body: JSON.stringify(body) }));

test("the landing page lists the admin's prices, what each works out to a month, and the trial", async ({ page }) => {
  await mockPlans(page, {
    data: [plan(1, "monthly", "شهري", 1, "50.00", 2), plan(2, "semiannual", "نصف سنوي", 6, "250.00", 3), plan(3, "annual", "سنوي", 12, "450.00", 5)],
    meta: { trial_days: 7, features },
  });
  await page.goto("/");

  await expect(page.getByRole("banner").getByRole("link", { name: "الأسعار" })).toBeVisible();
  const section = page.locator("#pricing");
  await expect(section.getByRole("heading", { name: "كم الاشتراك؟" })).toBeVisible();
  await expect(section).toContainText("أول 7 أيام مجاناً");

  const rows = section.locator(".l-plan");
  await expect(rows).toHaveCount(3);
  await expect(rows.nth(0)).toContainText("50 ₪");
  await expect(rows.nth(0)).toContainText("تدفع شهراً بشهر");
  await expect(rows.nth(0)).toContainText("المالك ومعه حتى موظفَين");
  await expect(rows.nth(1)).toContainText("250 ₪");
  await expect(rows.nth(1)).toContainText("يعني 41.67 ₪ بالشهر");
  await expect(rows.nth(1)).toContainText("توفّر 50 ₪");
  await expect(rows.nth(2)).toContainText("450 ₪");
  await expect(rows.nth(2)).toContainText("يعني 37.50 ₪ بالشهر");
  await expect(rows.nth(2)).toContainText("توفّر 150 ₪");
  await expect(rows.nth(2)).toContainText("المالك ومعه حتى 5 موظفين");
  await expect(section).toContainText("أصناف بلا حد");
});

test("with no priced plan the page shows no price section and no link to it", async ({ page }) => {
  await mockPlans(page, { data: [], meta: { trial_days: 7, features } });
  await page.goto("/");

  await expect(page.getByRole("heading", { name: "دفتر محلك، على جوالك" })).toBeVisible();
  await expect(page.locator("#pricing")).toHaveCount(0);
  await expect(page.getByRole("link", { name: "الأسعار" })).toHaveCount(0);
});

test("a failed price request says so and can be retried", async ({ page }) => {
  let down = true;
  await page.route("**/api/v1/public/plans", (route) => {
    return down
      ? route.fulfill({ status: 500, contentType: "application/json", body: JSON.stringify({ error: { code: "SERVER_ERROR", message: "x" } }) })
      : route.fulfill({ status: 200, contentType: "application/json", body: JSON.stringify({ data: [plan(1, "monthly", "شهري", 1, "50.00", 2)], meta: { trial_days: 7, features } }) });
  });
  await page.goto("/");

  const section = page.locator("#pricing");
  await expect(section.getByRole("alert")).toContainText("تعذّر تحميل الأسعار", { timeout: 15_000 });
  down = false;
  await section.getByRole("button", { name: "أعد المحاولة" }).click();
  await expect(section.locator(".l-plan")).toHaveCount(1);
  await expect(section).toContainText("50 ₪");
});
