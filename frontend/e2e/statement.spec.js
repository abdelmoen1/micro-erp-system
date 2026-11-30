import { expect, test } from "@playwright/test";

// /s/{token}: the debt statement a shop sends its customer on WhatsApp. No sign-in, read only.
// The API is mocked with the shape of StatementLinkService::statement().

const TOKEN = "AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdefg";

const statement = {
  store: { name: "بقالة أبو خالد" },
  customer: { name: "محمد أحمد" },
  total_due: "1214.50",
  currency: "ILS",
  generated_at: "2026-11-30T08:00:00Z",
  invoices: [
    {
      number: 41, kind: "sale", date: "2026-11-27T09:00:00Z", originated_on: null, due_date: "2026-11-28", overdue: true,
      subtotal_amount: "89.50", discount_amount: "5.00", total_amount: "84.50", paid_at_sale: "20.00", paid_later: "0.00",
      paid_amount: "20.00", returned_amount: "0.00", remaining_amount: "64.50",
      items: [
        { name: "أرز مصري 5 كغ", unit: "piece", sale_unit: "piece", pack_size: null, quantity: "1", base_quantity: "1", returned_quantity: "0", unit_price: "32.00", line_total: "32.00" },
        { name: "جبنة بيضاء", unit: "kg", sale_unit: "kg", pack_size: null, quantity: "0.750", base_quantity: "0.750", returned_quantity: "0.000", unit_price: "12.00", line_total: "9.00" },
        { name: "ماء معدني", unit: "piece", sale_unit: "pack", pack_size: 6, quantity: "1", base_quantity: "6", returned_quantity: "0", unit_price: "19.00", line_total: "19.00" },
      ],
    },
    {
      number: 7, kind: "opening_debt", date: "2026-10-01T09:00:00Z", originated_on: "2026-07-30", due_date: null, overdue: false,
      subtotal_amount: "1150.00", discount_amount: "0.00", total_amount: "1150.00", paid_at_sale: "0.00", paid_later: "0.00",
      paid_amount: "0.00", returned_amount: "0.00", remaining_amount: "1150.00", items: [],
    },
  ],
};

test("the customer sees the total, then opens an invoice to its lines", async ({ page }) => {
  let calls = 0;
  await page.route(`**/api/v1/public/statements/${TOKEN}`, (route) => {
    calls += 1;
    expect(route.request().headers().authorization).toBeUndefined();
    return route.fulfill({ json: { data: statement } });
  });
  await page.goto(`/s/${TOKEN}`);

  await expect(page.getByRole("heading", { level: 1, name: "بقالة أبو خالد" })).toBeVisible();
  await expect(page.getByText("محمد أحمد")).toBeVisible();
  await expect(page.getByText("₪ 1,214.50")).toBeVisible();
  await expect(page).toHaveTitle("كشف حساب من بقالة أبو خالد");
  await expect(page.locator('meta[name="robots"]')).toHaveAttribute("content", "noindex, nofollow");
  await expect(page.locator('meta[name="referrer"]')).toHaveAttribute("content", "no-referrer");
  await expect(page.getByText("متأخرة")).toBeVisible();

  const invoice = page.getByRole("button", { name: /فاتورة رقم 41/ });
  await expect(invoice).toHaveAttribute("aria-expanded", "false");
  await expect(page.getByRole("cell", { name: "جبنة بيضاء" })).toBeHidden();
  await invoice.click();
  await expect(invoice).toHaveAttribute("aria-expanded", "true");
  const panel = page.locator(`#${await invoice.getAttribute("aria-controls")}`.replace(/:/g, "\\:"));
  await expect(panel.getByRole("rowheader", { name: "جبنة بيضاء" })).toBeVisible();
  await expect(panel.getByText("0.750")).toBeVisible();
  await expect(panel.getByText("كرتونة")).toBeVisible();
  await expect(panel.getByText("الخصم")).toBeVisible();
  await expect(panel.getByText("−₪ 5.00")).toBeVisible();
  await expect(panel.getByText("−₪ 20.00")).toBeVisible();

  // The old debt has no lines to show.
  await page.getByRole("button", { name: /دين سابق/ }).click();
  await expect(page.getByText("دين من قبل الفواتير المسجلة، بدون أصناف.")).toBeVisible();

  // Read only: nothing on the page writes.
  await expect(page.locator("form, input, textarea")).toHaveCount(0);
  expect(calls).toBe(1);
});

test("a stopped or renewed link tells the customer to ask the shop", async ({ page }) => {
  await page.route("**/api/v1/public/statements/**", (route) =>
    route.fulfill({ status: 404, json: { message: "هذا الرابط غير صالح أو أوقفه المحل.", code: "STATEMENT_LINK_INVALID" } }),
  );
  await page.goto(`/s/${TOKEN}`);
  await expect(page.getByRole("heading", { name: "هذا الرابط لا يعمل" })).toBeVisible();
  await expect(page.getByRole("button", { name: "حاول مرة أخرى" })).toHaveCount(0);
});

test("on a phone the page never scrolls sideways", async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 760 });
  await page.route(`**/api/v1/public/statements/${TOKEN}`, (route) => route.fulfill({ json: { data: statement } }));
  await page.goto(`/s/${TOKEN}`);
  await page.getByRole("button", { name: /فاتورة رقم 41/ }).click();
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
  expect(overflow).toBeLessThanOrEqual(0);
});
