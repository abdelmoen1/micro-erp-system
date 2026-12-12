# نقل قاعدة البيانات من Aiven إلى TiDB Cloud (مجانًا)

**لماذا:** Aiven توقف خطة MySQL المجانية في **21 ديسمبر 2026**. TiDB Cloud Starter مجاني ومتوافق مع MySQL، فلا نحتاج تغيير الكود إلا سطرًا واحدًا (`sharedLock` → `lockForUpdate` في `ProductService`، لأن TiDB يرفض `LOCK IN SHARE MODE`).

**التطبيق لا يقع:** أثناء التحويل يتوقف السيرفر نحو 10 دقائق في الليل. التطبيق يكمل البيع دون إنترنت ويرسل الفواتير والدفعات وحده عندما يرجع السيرفر، ولا يتكرر أي بيع (مفاتيح idempotency). إضافة صنف أو تعديله تنتظر رجوع السيرفر.

**Aiven يبقى حتى 21 ديسمبر**، فإذا ظهرت مشكلة نرجع إليه بتغيير متغيرات Render فقط.

---

## 1. إنشاء قاعدة TiDB (المالك)

1. ادخل https://tidbcloud.com وسجّل بحساب Google. لا يُطلب دفع.
2. **Create Instance** → الخطة **Starter** (المجانية) → المزوّد **AWS** → المنطقة **Frankfurt (eu-central-1)**، نفس منطقة Render. **لا تضع حدًا للإنفاق (spending limit)**، فتبقى مجانية.
3. بعد الإنشاء: **Connect** → نوع الاتصال **Public** → **General**. اضغط **Generate Password** واحفظ كلمة المرور عندك.
4. في **SQL Editor** شغّل: `CREATE DATABASE hisbah;`

## 2. أسرار GitHub في المستودع الخاص `hisbah-db-backups` (المالك)

**Settings → Secrets and variables → Actions → New repository secret**، خمسة أسرار جديدة. لا تلمس أسرار `DB_*` الحالية:

| السر | القيمة |
|---|---|
| `NEW_DB_HOST` | الـHost من شاشة Connect (ينتهي بـ`tidbcloud.com`) |
| `NEW_DB_PORT` | `4000` |
| `NEW_DB_NAME` | `hisbah` |
| `NEW_DB_USER` | الـUser من شاشة Connect (مثل `xxxxxxxx.root`) |
| `NEW_DB_PASSWORD` | كلمة المرور من الخطوة 1.3 |

## 3. البروفة (لا تمس المحلات)

في `hisbah-db-backups` → **Actions** → **Move database to TiDB** → **Run workflow**:
1. `action = test`: يشغّل اختبارات البيع والديون والمشتريات والمزامنة على قاعدة منفصلة `hisbah_ci`. يجب أن تنجح.
2. `action = copy`، `confirm = COPY`: ينسخ نسخة كاملة إلى `hisbah` ويقارن عدد صفوف كل جدول. يجب أن تظهر ✓ لكل الجداول.

## 4. قبل ليلة التحويل

- دمج الإصلاح (`fix/tidb-compat`) في main، ثم **Render → Manual Deploy → Deploy latest commit**. الإصلاح يعمل على Aiven أيضًا.

## 5. ليلة التحويل (نحو 02:00 بتوقيت غزة، 10 دقائق)

1. **Render** → خدمة `hisbah-api` → **Settings** → **Suspend Web Service**. التطبيق يتحول إلى البيع دون إنترنت.
2. **GitHub** → Move database to TiDB → `action = copy`، `confirm = COPY`. انتظر ✓ لكل الجداول.
3. **Render** → **Environment**، عدّل ثم **Save only**:
   - `DB_HOST` و`DB_PORT` (4000) و`DB_DATABASE` (hisbah) و`DB_USERNAME` و`DB_PASSWORD`: قيم TiDB.
   - احذف `DB_SSL_CA_PEM` (شهادة Aiven).
   - أضف `MYSQL_ATTR_SSL_CA` = `/etc/ssl/certs/ca-certificates.crt`.
4. **Render** → **Resume Web Service**. انتظر حتى تعمل الخدمة.
5. التحقق: `https://<api>/up` يرد 200، والدخول من التطبيق يعمل، وبيع تجريبي يُرسل.
6. **GitHub** → `action = compare`: الأعداد متساوية على الطرفين، فلم يُكتب شيء على Aiven بعد النسخ.
7. **GitHub** → استبدل أسرار `DB_HOST` و`DB_PORT` و`DB_NAME` و`DB_USER` و`DB_PASSWORD` بقيم TiDB، حتى تعمل النسخ الاحتياطية الليلية والمهام المجدولة ونشر الـAPI على القاعدة الجديدة. `DB_CA` يبقى ولا يُستعمل.

## الرجوع إلى Aiven (حتى 21/12 فقط)

Render → Environment: أرجع قيم `DB_*` القديمة و`DB_SSL_CA_PEM`، واحذف `MYSQL_ATTR_SSL_CA`، ثم أعد التشغيل. ما كُتب على TiDB بعد التحويل يحتاج نقلًا يدويًا.

## حدود الخطة المجانية

5 جيجا بيانات و50 مليون وحدة طلب شهريًا لكل قاعدة (صفحة الأسعار الحالية تذكر أرقامًا أعلى على مستوى الحساب). عند تجاوزها تُبطَّأ القراءة والكتابة حتى بداية الشهر التالي، ولا تُحذف البيانات. استهلاكنا الحالي بعيد جدًا عن الحد. راقبه من لوحة TiDB.
