<?php

/*
| Hisbah platform settings (subscriptions, trial, deletion). Values come from the environment;
| see .env.example and docs/release-readiness/SUBSCRIPTION_ARCHITECTURE.md.
*/

return [

    // /up answers 500 while a migration has not run (App\Support\MigrationHealth), so a deploy that
    // reaches production before its migrations never takes traffic. Off only for a deliberate rollback
    // of the code onto a newer schema.
    'health_requires_migrations' => filter_var(env('HEALTH_REQUIRES_MIGRATIONS', true), FILTER_VALIDATE_BOOL),

    // The commit this server was built from (Render sets RENDER_GIT_COMMIT), served by GET /version so
    // a deploy can be checked without a Render key.
    'commit' => env('RENDER_GIT_COMMIT') ?: null,

    // The public website: a customer's debt statement link opens its /s/{token} page.
    'web_url' => rtrim((string) env('HISBAH_WEB_URL', 'https://hisbah-web.vercel.app'), '/'),

    // Free trial a new store gets from its registration time, in days (once per owner number).
    'trial_days' => (int) env('HISBAH_TRIAL_DAYS', 30),

    // The debt notebook stays free after the trial (owner's decision, 2026-12-14): customers, their
    // debts and repayments, and the statement link keep working without a subscription; the till,
    // stock, suppliers, staff and reports still need one (routes under `subscribed:notebook`).
    'free_notebook' => filter_var(env('HISBAH_FREE_NOTEBOOK', true), FILTER_VALIDATE_BOOL),

    // A trial or paid period with this many days or fewer left is reported as `expiring`.
    'expiring_days' => (int) env('HISBAH_EXPIRING_DAYS', 3),

    // An owner's "close my store" request: days before the store and its data are deleted.
    'deletion_grace_days' => (int) env('HISBAH_DELETION_GRACE_DAYS', 14),

    // Guest mode (DemoStoreService): how long a visitor's sample store lives, and how many may exist
    // at once (a cap against someone creating stores in a loop).
    'demo' => [
        'hours' => (int) env('HISBAH_DEMO_HOURS', 72),
        'max_active' => (int) env('HISBAH_DEMO_MAX_ACTIVE', 300),
    ],

    // Support number (international digits). The website's "subscription expired" screen offers it for
    // renewal; the Android app shows it only as a neutral «تواصل مع الدعم» button, never as a way to
    // pay (Google Play payments policy).
    'support_whatsapp' => preg_replace('/\D+/', '', (string) env('SUPPORT_WHATSAPP', '')) ?: null,

    // WhatsApp Business number for manual subscription requests from the WEBSITE (international
    // digits, e.g. 970599000000). Empty: the request is still created, without a WhatsApp link.
    'whatsapp_business_number' => preg_replace('/\D+/', '', (string) env('WHATSAPP_BUSINESS_NUMBER', '')) ?: null,

    /*
    | Paid features a plan can grant (subscription_plans.features). A plan whose `features` is NULL
    | grants all of them; so do the trial and a subscription activated before plans existed.
    | Core selling, products, customers, debts, offline sync and the dashboard are not listed: every
    | store with access has them. Each feature here is enforced by `entitled:<code>` on its routes.
    */
    'features' => [
        'staff' => 'دعوة موظفين جدد',
        'suppliers' => 'تسجيل مشتريات ودفعات ومرتجعات الموردين',
        'csv_import' => 'استيراد الأصناف من ملف',
    ],

    // Limits a plan can set (subscription_plans.limits); missing or NULL = no limit.
    'limits' => [
        'max_employees' => 'أقصى عدد للموظفين (بدون المالك)',
        'max_products' => 'أقصى عدد للأصناف النشطة',
    ],

    /*
    | 2.0 in-app assistant (chat and voice). Google Gemini through its free API key; with no key the
    | assistant answers 503 ASSISTANT_OFF and the app hides it. The model is an env setting so a
    | renamed or retired model needs no release. daily_limit: messages per store per day.
    */
    'assistant' => [
        'gemini_key' => env('GEMINI_API_KEY'),
        'model' => env('GEMINI_MODEL', 'gemini-flash-lite-latest'),
        // Tried in order when the main model is overloaded or out of free quota (comma separated).
        'fallback_models' => array_values(array_filter(array_map('trim', explode(',', (string) env('GEMINI_FALLBACK_MODELS', 'gemini-3.5-flash-lite,gemini-3.1-flash-lite,gemini-flash-latest'))))),
        'base_url' => env('GEMINI_BASE_URL', 'https://generativelanguage.googleapis.com/v1beta'),
        'daily_limit' => (int) env('ASSISTANT_DAILY_LIMIT', 80),
        'timeout' => (int) env('ASSISTANT_TIMEOUT', 20),
    ],

];
