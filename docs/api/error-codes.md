# API v1 — Error Envelope and Codes

Contract freeze for US-0106 (2026-10-13). Clients (Flutter, React) map **`code`**, never `message` text.
Any change here updates [`auth.http`](auth.http), the Flutter error mapping (US-1304) and the design state matrix (US-1505) in the same change.
`ErrorCodeContractTest` fails if the backend throws a code that is not listed below.

## Envelope

Every error response under `/api/v1` has this shape and the `X-Correlation-ID` header:

```json
{
  "message": "Arabic, user-presentable text",
  "code": "MACHINE_READABLE_CODE",
  "errors": { "field": ["message", "..."] },
  "correlation_id": "01M4TX2BQ5JA9MSMRA877EFV4Y"
}
```

- `errors` is always an object; it is `{}` when there are no field errors.
- `correlation_id` equals the `X-Correlation-ID` response header. A client may send its own `X-Correlation-ID` (8–64 characters: letters, digits, `-`); otherwise the server generates one. Unexpected errors (5xx) are logged server-side with the same ID.
- Successful object responses carry `meta.currency = "ILS"`. Money values are decimal **strings** (e.g. `"12.50"`), never numbers.

> **Known gap (DEF-19):** Laravel's built-in validation messages (`VALIDATION_FAILED`) are currently in English because the backend locale is `en` and no Arabic validation translations exist. Messages written by the application (all other codes) are Arabic. Clients must validate input locally and show their own Arabic text; server field errors are a fallback.

## Codes

### Generic (any endpoint)

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 400 | `BAD_REQUEST` | Malformed request | Show generic error |
| 401 | `UNAUTHENTICATED` | Missing, invalid, revoked or **expired** token (tokens expire after 30 days) | Clear the stored token; go to login; return to the same place after re-login |
| 403 | `FORBIDDEN` | The role is not allowed to do this (role matrix, US-0105) | Show "not allowed"; do not retry |
| 404 | `NOT_FOUND` | Unknown route, or a record that does not exist **or belongs to another store** | Show "not found" |
| 404 | `STATEMENT_LINK_INVALID` | `GET /public/statements/{token}`: the customer's statement link is wrong, stopped, renewed, its customer deleted or its store suspended (one answer for all, so nothing is learnt by guessing) | The website's /s page tells the customer to ask the shop for a new link |
| 405 | `METHOD_NOT_ALLOWED` | Wrong HTTP method | Developer error |
| 409 | `CONFLICT` | Generic conflict | Show error |
| 419 | `SESSION_EXPIRED` | Framework session/CSRF expiry (not used by token clients) | Treat as 401 |
| 422 | `VALIDATION_FAILED` | Field validation failed; see `errors` | Show inline field errors |
| 422 | `BUSINESS_RULE_VIOLATION` | Generic business-rule rejection without a specific code | Show `message` |
| 428 | `PRECONDITION_REQUIRED` | Generic precondition failure | Developer error |
| 429 | `TOO_MANY_REQUESTS` | Rate limited. `Retry-After` header (seconds) is present; on login `errors.retry_after[0]` too | Disable the action and show a countdown from `Retry-After` |
| 5xx | `SERVER_ERROR` | Unexpected error; no details leaked | Show generic error with `correlation_id` for support |
| other | `HTTP_<status>` | Fallback for an unmapped status | Show generic error |

### Authentication and account

| HTTP | `code` | Where | Client behaviour |
|---|---|---|---|
| 401 | `INVALID_CREDENTIALS` | `POST /login` (`login` = the account's mobile number; an e-mail never signs in) | "Phone number or password is incorrect"; keep the phone field |
| 403 | `USER_INACTIVE` | `POST /login` with correct password; **any** authenticated call by a deactivated user (the token is revoked at the same time) | Clear the token; show the "account deactivated" screen |
| 403 | `STORE_REQUIRED` | Any authenticated call by a user with no store | Show error; contact support |
| 403 | `GUEST_MODE` | A guest's sample store (`store.is_demo`) calling what only a real shop has: staff invitations and roles, customer statement links (the sample numbers may be real people's), `PATCH /me/phone`, `PATCH /me/password`, `POST /me/deletion`, ownership transfer, subscription orders, support tickets | The app hides these in guest mode; show `message` and offer «أنشئ متجري» |
| 503 | `GUEST_BUSY` | `POST /guest` when `hisbah.demo.max_active` sample stores already exist | Show `message`; offer creating a store instead |
| 403 | `SUBSCRIPTION_EXPIRED` | Any **business** route (everything except `POST /logout`, `GET /me`, `GET /subscription`) for a store whose 30-day trial has ended without a valid paid subscription, or whose paid subscription passed its expiry. Sign-in still works. While `HISBAH_FREE_NOTEBOOK` is on, the debt notebook stays open (customers, debts, payments, statement link, receiving-account list, sync bootstrap, and sync batches holding repayments only); `details.free_notebook` says so. `details`: `state` (`expired`/`inactive`), `has_access`, `trial_ends_at`, `subscription_expires_at`, `trial_days_left`, `support_whatsapp` (digits or null). No data is changed; access returns as soon as the platform admin activates the subscription. A suspended store gets `STORE_SUSPENDED` instead | Show the "subscription expired" screen with the WhatsApp contact (when `support_whatsapp` is set); keep the session; offer "check again" (`GET /subscription`) |
| 403 | `STORE_SUSPENDED` | `POST /login` or `POST /register/invitation` for a store the platform admin suspended; **any** store route called with an earlier token (the token is kept, so access returns on reactivation) | Show "store suspended, contact Hisbah"; do not retry |
| 409 | `STORE_HAS_PLATFORM_ADMIN` | `DELETE /admin/stores/{id}`: the store holds a platform admin account, so it cannot be deleted. Nothing is removed | Show `message`; remove admin rights first (console command) if the store really must go |


Login throttling: after 5 failed attempts per email + IP within 60 s, `POST /login` returns 429 `TOO_MANY_REQUESTS` with `Retry-After`. A successful login resets the counter. `POST /register` and `POST /register/invitation` allow 5 requests/min per IP.

### One-time SMS codes (sign-up, forgotten password, changed number)

`POST /auth/otp` sends a 6-digit code (10 minutes, 5 tries, one use). `GET /auth/options` says whether codes are on (`data.otp`). A wrong or expired code is `VALIDATION_FAILED` on `otp_code`; sending too often is `TOO_MANY_REQUESTS` with `Retry-After`.

| HTTP | `code` | Where | Client behaviour |
|---|---|---|---|
| 503 | `OTP_UNAVAILABLE` | `POST /auth/otp` while no SMS gateway is configured | Hide the code step; sign-up works without it |
| 503 | `OTP_DAILY_LIMIT` | `POST /auth/otp` after the day's SMS allowance (`SMS_DAILY_LIMIT`) | Say codes are paused until tomorrow; offer support |
| 503 | `OTP_SEND_FAILED` | `POST /auth/otp` when the gateway refused the message (nothing is saved) | Let the user try again in a minute |

### Financial writes (idempotency, US-0101)

Endpoints: `POST /payments`, `POST /customers/{id}/debts/pay-all`, `POST /debts`, `POST /sales`, `POST /sales/{id}/void` (alias `POST /invoices/{id}/void`), `POST /payments/{id}/reverse`, `POST /payment-groups/{id}/reverse`, `POST /stock-adjustments`. The legacy `POST /invoices` is removed (US-0501).

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 428 | `IDEMPOTENCY_KEY_REQUIRED` | No `Idempotency-Key` header | Developer error: always send one |
| 422 | `IDEMPOTENCY_KEY_INVALID` | Key is not a UUID | Developer error |
| 409 | `IDEMPOTENCY_KEY_REUSED` | Same key, different request body | Generate a new key only if the user changed the operation |

A repeated request with the same key and body returns the **original** status and body, with `Idempotent-Replay: true`. The client keeps the key until it receives a response (including across an app restart) and retries with the same key.

### Debts and payments

| HTTP | `code` | Meaning |
|---|---|---|
| 422 | `DEBT_ALREADY_PAID` | The debt has no remaining amount |
| 422 | `PAYMENT_EXCEEDS_REMAINING` | Amount is larger than the remaining debt (`errors.amount`). A pay-all accepts more than is owed (the extra becomes the customer's credit) unless the request caps it: an offline payment synced with more extra than its `credit` field is refused this way and held for review |
| 422 | `NOTHING_TO_PAY` | Pay-all on a customer with nothing outstanding |
| 422 | `PAYMENT_ALREADY_REVERSED` | The payment or payment group is already reversed |
| 422 | `CREDIT_PAYMENT_NOT_REVERSIBLE` | A payment of method `credit` (paid from the customer's credit) cannot be reversed by hand; voiding its sale gives the credit back |
| 422 | `CREDIT_ALREADY_USED` | Reversing a payment whose extra became the customer's credit, after a later debt used that credit. `details.credit_taken`, `details.credit_left` |
| 422 | `REVERSE_GROUP_REQUIRED` | `POST /payments/{id}/reverse` on a payment that belongs to a pay-all group (D-11, DEF-10). `details.payment_group_id` names the group; reverse it with `POST /payment-groups/{id}/reverse` |

### Products and stock

| HTTP | `code` | Meaning |
|---|---|---|
| 422 | `INSUFFICIENT_STOCK` | A stock adjustment or other non-sale movement would make the product's stock negative (`errors.quantity` gives the current stock). Nothing is written. |
| 422 | `INSUFFICIENT_UNRESERVED_STOCK` | An outgoing movement would consume stock reserved for pending transfer invoices. Nothing is written; finalize or release those reservations first. |
| 422 | `IMPORT_INVALID` | `POST /products/import` (US-0408): the CSV has errors, or a missing header / no rows / more than 2000 rows. Nothing is imported. `details.errors` lists `{row, column, message}` (first 200) |

### Sales (US-0501 – US-0503, [`sales.http`](sales.http))

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 422 | `CREDIT_LIMIT_EXCEEDED` | An **Employee**'s credit or partial sale would take the customer above the credit limit. Nothing is written. `details` = `{credit_limit, outstanding, new_debt, balance_after, can_override: false}` | Show the amounts; ask an Owner / Manager, or take more payment |
| 422 | `CREDIT_LIMIT_CONFIRMATION_REQUIRED` | An **Owner / Manager**'s sale would exceed the limit. Nothing is written. Same `details`, with `can_override: true` | Show the warning; if confirmed, resend the same sale with `confirm_over_limit: true` and a **new** `Idempotency-Key` (the body changed). The override is audited |
| 422 | `INVOICE_IMMUTABLE` | `PATCH /sales/{id}` tried to change a financial field (items, totals, customer, payment). Only `notes` are editable (D-06) | Offer void or return instead |
| 409 | `INVOICE_ALREADY_VOIDED` | The sale is already voided; nothing is reversed twice | Refresh the sale |
| 409 | `INVOICE_HAS_PAYMENTS` | The sale's debt has live (non-reversed) payments | Reverse the payments first, then void |
| 409 | `INVOICE_HAS_RETURNS` | Goods were returned against the sale | Voiding is not possible; use returns |
| 409 | `INVOICE_NOT_VOIDABLE` | The record is an opening debt, not a sale | Manage it from the debts screens |
| 422 | `INVOICE_VOIDED` | `POST /sales/{id}/returns` on a voided sale (US-0601 AC5). Nothing is written | Refresh the sale |
| 422 | `INVOICE_NOT_RETURNABLE` | `POST /sales/{id}/returns` on an opening debt, which has no goods | Manage it from the debts screens |

Field rules on `POST /sales` come back as `VALIDATION_FAILED` with these `errors` keys: `items.N.product_id` (unknown, other store's or inactive product), `items.N.quantity` (a fraction for a `piece` product, more than 3 decimals, or ≤ 0), `paid_amount` (above the total, more than 2 decimals), `payment_method` (missing while `paid_amount > 0`), `customer_id` (missing while something stays unpaid, D-07), `due_date` (in the past in the store timezone, or sent for a fully paid sale).

### Suspended transfer sales

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 409 | `SUSPENDED_INVOICE_NOT_PENDING` | Confirmation was attempted after the suspended invoice changed state | Reconcile server status; refresh the invoice |
| 409 | `RESERVATION_MISSING` | The active stock reservation no longer exists | Refresh inventory and do not retry stock blindly |
| 409 | `RESERVATION_MISMATCH` | The reserved line or base-unit quantity does not match the finalization request | Do not retry with a different quantity; reconcile the invoice and reservation |
| 409 | `RESERVATION_NOT_DEDUCTED` | Not all line reservations were consumed by finalization | The transaction rolls back; reconcile before retrying |
| 409 | `RESERVATION_PRODUCT_MISSING` | A reserved product no longer belongs to the store or is unavailable | Refresh the invoice and inventory |
| 409 | `SUSPENDED_INVOICE_CHANGED` | The invoice's customer changed while confirmation was waiting for locks | Refresh the invoice and retry with a new operation key |
| 409 | `SUSPENDED_INVOICE_NOT_OPEN` | Rejection/cancellation, or removing a line (`DELETE /suspended-invoices/{id}/items/{item}`), was attempted on a completed or already closed invoice | Refresh server status; a confirmed sale is corrected by a void or a return |
| 422 | `SUSPENDED_INVOICE_LAST_LINE` | Removing the only line left would leave an empty invoice | Cancel the held invoice instead |
| 422 | `SUSPENDED_INVOICE_DISCOUNT_TOO_HIGH` | After removing the line the discount would no longer be below the subtotal | Cancel the held invoice and hold it again |

### Safe cancel: returns, supplier invoices, supplier payments, products, adjustments

Every cancel is `POST …/void` (or `/reverse`) with a required `reason` and an `Idempotency-Key`, Owner / Manager only (403 otherwise; another store's record is 404). The document stays, marked `status: "voided"` with `voided_at`, `voided_by_name` and `void_reason`; its effects are reversed once, in one transaction. Nothing is written when a code below is returned.

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 409 | `RETURN_ALREADY_VOIDED` | `POST /returns/sales/{id}/void` or `/returns/purchases/{id}/void`: the return is already cancelled | Refresh the return |
| 409 | `RETURN_NOT_VOIDABLE` | The sale behind a customer return was voided, or its debt no longer exists | Show the message; nothing can be reversed |
| 409 | `RETURN_STOCK_CONSUMED` | The goods a customer return put back are no longer on the shelf (sold or adjusted since), so taking them back would make stock negative. `details.product_id` names the product | Show the message; correct the stock first |
| 409 | `PURCHASE_ALREADY_VOIDED` | `POST /purchases/{id}/void` on a voided supplier invoice | Refresh the invoice |
| 409 | `PURCHASE_HAS_RETURNS` | The supplier invoice still has returns that are not cancelled | Cancel those returns first |
| 409 | `PURCHASE_VOID_OVERPAID` | Later payments to the supplier cover this invoice; voiding it would leave the store having paid more than it owes | Void the extra payment first |
| 409 | `PURCHASE_STOCK_CONSUMED` | Goods from the invoice were sold or adjusted since, so removing them would make stock negative. `details.product_id` names the product | Correct the stock first |
| 409 | `PURCHASE_VOIDED` | `POST /purchases/{id}/returns` on a voided supplier invoice | Refresh the invoice |
| 409 | `PAYMENT_ALREADY_VOIDED` | `POST /suppliers/{id}/payments/{payment}/void` on a voided payment | Refresh the supplier |
| 409 | `SUPPLIER_IN_USE` | `DELETE /suppliers/{id}` on a supplier with any invoice, payment or return | Archive it instead (`POST /suppliers/{id}/archive`) |
| 409 | `PRODUCT_IN_USE` | `DELETE /products/{id}` on a product with any sale, purchase, return, held invoice, payment or stock movement other than its opening row | Archive it instead (deactivate) |
| 409 | `MOVEMENT_NOT_REVERSIBLE` | `POST /stock-movements/{id}/reverse` on a movement that is not a manual adjustment | Correct the document that made it |
| 409 | `MOVEMENT_ALREADY_REVERSED` | The adjustment was already taken back | Refresh the ledger |
| 409 | `MOVEMENT_STOCK_CONSUMED` | Taking back an addition would make stock negative | Correct the stock first |
| 409 | `MOVEMENT_FROM_STOCK_COUNT` | `POST /stock-movements/{id}/reverse` on a correction made by a full count | Count the product again |
| 409 | `STOCK_COUNT_OPEN` | `POST /stock-counts` while the store already has an open count (`details.stock_count_id`) | Continue or close that count |
| 409 | `STOCK_COUNT_CLOSED` | Counting, ticking the checklist or closing a count that is already closed | Start a new count |

#### Warning flags (successful responses)

A `201` from `POST /sales` carries `flags` (a list of codes) and `warnings` (one object per affected line). Flags never block the sale.

| Flag | Meaning | Client behaviour |
|---|---|---|
| `NEGATIVE_STOCK` | The sale took a product below zero (D-27). Each warning has `product_id`, `name` and `balance_after` | Show a non-blocking notice on the receipt; managers review negative stock later |
| `CREDIT_LIMIT_EXCEEDED` | **Offline sync only:** the sale took the customer above the limit and no override was confirmed on the phone. The warning carries the credit-limit `details` | Listed for review on the web (SCR-W-18) |
| `PRICE_CHANGED` | **Offline sync only:** the price changed after the phone's last refresh; the sale keeps the price charged. The warning has `charged` and `current` | Listed for review |
| `PRODUCT_INACTIVE` / `CUSTOMER_INACTIVE` | **Offline sync only:** the product or customer was deactivated after the phone's last refresh; the sale is recorded | Listed for review |

### Offline sync (R2, doc 16)

`POST /sync/batch` answers 200 with one result per item (`applied`, `duplicate`, `flagged`, `conflict`, `rejected_validation`). A held item's `error.code` is one of the codes of the matching online request, or:

| HTTP | `code` | Where | Client behaviour |
|---|---|---|---|
| 422 | `OCCURRED_AT_OUT_OF_RANGE` | A queued item's `occurred_at` is more than 30 days old or more than 10 minutes ahead (`errors.occurred_at`). Held for review | Show it in the held list; check the phone's clock |
| 409 | `SYNC_CONFLICT_RESOLVED` | `POST /sync/conflicts/{id}/resolve` on an item already resolved | Refresh the list |
| 422 | `SYNC_RESOLUTION_NOT_ALLOWED` | The resolution does not fit the item's kind (flagged → acknowledged; held payment → applied, refunded, voided; rejected → voided) | Offer the allowed actions only |

### Subscriptions, plans and payments

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 403 | `FEATURE_NOT_IN_PLAN` | The store's plan does not include this feature; `details.feature` names it | Say the plan does not include it (website: link to plans; app: no purchase link) |
| 403 | `PLAN_LIMIT_REACHED` | A plan limit is reached; `details.limit`, `details.max` | Show the limit |
| 409 | `PLAN_UNAVAILABLE` | The plan is inactive or has no price | Reload the plans |
| 409 | `TOO_MANY_OPEN_ORDERS` | The store already has 3 open subscription requests | Show the open requests |
| 409 | `INVALID_ORDER_TRANSITION` | Admin: the order cannot move to that status | Reload the order |
| 409 | `ORDER_NOT_OPEN` | The order is closed (rejected, cancelled, failed) | Reload the order |
| 409 | `ORDER_ALREADY_ACTIVATED` | The order was already paid and activated (duplicate confirmation) | Reload; nothing to do |
| 409 | `ORDER_STORE_DELETED` | The store of the order no longer exists | Do not activate |
| 409 | `ORDER_PROVIDER_MISMATCH` | A provider notification for another provider's order | Ignored |
| 409 | `PAYMENT_AMOUNT_MISMATCH` | Confirmed amount or currency differs from the order | Check the payment; nothing is activated |
| 503 | `PAYMENT_PROVIDER_UNAVAILABLE` | No online payment provider is enabled | Offer the WhatsApp request |

### Account deletion

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 403 | `STORE_CLOSING` | The owner asked to delete the store; only the owner may sign in, to cancel. `details.deletion_scheduled_for` | Sign out; owner: offer to cancel |
| 409 | `PLATFORM_ADMIN_ACCOUNT` | The platform admin's own account cannot be deleted here | Show `message` |
| 409 | `NO_SCHEDULED_DELETION` | Nothing to cancel | Reload |
| 409 | `REQUEST_NOT_PENDING` | Admin: the deletion request was already handled | Reload |

### Smart assistant and shop types (2.0)

| HTTP | `code` | Meaning | Client behaviour |
|---|---|---|---|
| 503 | `ASSISTANT_OFF` | The assistant has no Gemini key on this server | Hide the assistant |
| 429 | `ASSISTANT_DAILY_LIMIT` | The store used today's assistant messages | Show `message`; try tomorrow |
| 503 | `ASSISTANT_UNREACHABLE` | The server could not reach Gemini | Show `message`; retry later |
| 429 | `ASSISTANT_BUSY` | Gemini's free tier is busy (rate limited) | Show `message`; retry in a minute |
| 502 | `ASSISTANT_FAILED` | Gemini answered with an error | Show `message` |
| 409 | `VARIANTS_PIECES_ONLY` | Sizes and colours are for piece products only | Show `message` |
| 409 | `BARCODE_UNAVAILABLE` | No free in-store label barcode (prefixes 20–29 all taken for this product id) | Show `message` |

### Optional `details`

A few codes add a `details` object to the envelope with machine-readable facts (today only the two credit-limit codes). Clients that do not need it can ignore it.
