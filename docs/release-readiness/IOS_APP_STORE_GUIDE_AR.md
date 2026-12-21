# دليل نشر حسبة على App Store (آيفون) — ٢٠٢٦-١٢-٢١

هذا الدليل لصاحب حسبة. يشرح الخطوات بالترتيب، من فتح حساب مطوّر Apple إلى أول نسخة على
TestFlight ثم طلب النشر. الجزء التقني جاهز في المستودع:

| ما هو جاهز | أين |
|---|---|
| مشروع iOS (اسم التطبيق «حسبة»، المعرّف `com.hisbah.smartshop`، العربية لغة أساسية، آيفون فقط، iOS 15 فما فوق) | `mobile/ios/` |
| رسائل الأذونات بالعربية: الكاميرا، الميكروفون، التعرّف على الكلام، البلوتوث | `mobile/ios/Runner/Info.plist` |
| أيقونات آيفون من شعار حسبة (بدون شفافية، كما تطلب Apple) | `mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/` |
| إخفاء كل كلام الاشتراك والتجربة والتجديد والدعم عبر واتساب على الآيفون (القاعدة 3.1.1) | `mobile/lib/core/config/store_rules.dart` واختبار `app_store_ios_test.dart` |
| بناء سحابي على Codemagic (لا نحتاج جهاز Mac): نسخة كاملة عبر Shorebird ترفع إلى TestFlight، وتحديثات OTA للآيفون | `codemagic.yaml` في جذر المستودع |

> لا يمكن بناء نسخة آيفون على ويندوز. كل البناء يتم على أجهزة Mac عند Codemagic.

---

## ١. حساب مطوّر Apple (أنت فقط)

**التكلفة:** ٩٩ دولار في السنة. **النوع:** فرد (Individual)، لأن حساب الشركة يحتاج رقم D-U-N-S
وكياناً قانونياً مسجّلاً.

1. حساب Apple (Apple Account) باسمك الحقيقي كما في الهوية، مع **التحقق بخطوتين** مفعّل.
   الأفضل إنشاؤه وتفعيله من آيفون.
2. حمّل تطبيق **Apple Developer** على الآيفون أو الآيباد، وادخل بحسابك، ثم «Enroll Now».
   التسجيل من التطبيق أسهل لأنه يصوّر الهوية ويتحقق منها مباشرة.
3. التحقق من الهوية: صورة الهوية أو جواز السفر، والاسم يطابق حساب Apple حرفياً (بالإنجليزية
   كما في الجواز إن أمكن).
4. الدفع: ٩٩ دولار ببطاقة Visa أو Mastercard دولية تقبل الدفع أونلاين. إذا رُفضت البطاقة،
   يمكن أن يدفع شخص آخر عن الحساب (بطاقة باسم غيرك مقبولة عادةً)، لكن الحساب يبقى باسمك.
5. انتظر رسالة القبول (من يوم إلى أسبوعين). بعدها يظهر لك App Store Connect.

**إذا لم تقبل Apple التسجيل من فلسطين** (لا توجد قائمة رسمية واضحة، وبعض المطوّرين في المنطقة
تُرفض هويتهم بدون سبب):

- جرّب مرة ثانية بجواز السفر بدل الهوية، ومن تطبيق Apple Developer على آيفون.
- إذا رُفض مرة أخرى: **الخطة البديلة هي حساب الشريك المصري** الذي ينشر نسخة Google Play. يفتح
  هو حساب مطوّر فرد باسمه في مصر (٩٩ دولار)، ويضيفك إلى فريقه في App Store Connect بصلاحية
  **Admin**، فتنفّذ أنت كل الخطوات التالية بحسابك. اسم المطوّر الظاهر في المتجر يكون اسمه.
- لا تفتح حساباً باسم شخص آخر وتستخدمه كأنه لك: Apple تغلق الحسابات بهوية غير صحيحة.

## ٢. تسجيل التطبيق في Apple

### أ) المعرّف (App ID)

1. [developer.apple.com/account](https://developer.apple.com/account) → Certificates, IDs & Profiles → Identifiers → «+».
2. App IDs → App → الوصف: `Hisbah`، Bundle ID **Explicit**: `com.hisbah.smartshop`.
3. لا تفعّل أي Capability إضافية (لا Push ولا Sign in with Apple). احفظ.

> حسبة تدخل برقم الجوال فقط، بدون Google أو Facebook، لذلك Apple **لا تطلب** «Sign in with Apple».

### ب) التطبيق في App Store Connect

1. [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → Apps → «+» → New App.
2. Platform: iOS. Name: **حسبة** (إذا كان الاسم محجوزاً: «حسبة - دفتر المحل»). Primary language:
   **Arabic**. Bundle ID: `com.hisbah.smartshop`. SKU: `hisbah-ios`. User Access: Full Access.
3. **Pricing and Availability:** السعر **Free**. الدول: اختر الدول التي فيها زبائنك (حسابات
   آيفون أهل غزة مسجّلة غالباً على متجر بلد آخر: الأردن، مصر، السعودية، الإمارات، تركيا،
   أمريكا…). الأسهل اختيار كل الدول **ما عدا دول الاتحاد الأوروبي** (انظر البند التالي).
4. **Trader status (الاتحاد الأوروبي):** إذا نشرت في دول الاتحاد الأوروبي تطلب Apple إعلان «تاجر»
   ونشر عنوانك ورقمك وبريدك علناً في صفحة التطبيق. استبعاد دول الاتحاد الأوروبي يتجنّب ذلك.

## ٣. مفتاح App Store Connect API (لـ Codemagic)

Codemagic يستخدم هذا المفتاح لصنع شهادة التوقيع وملف Provisioning ورفع النسخة إلى TestFlight.
لا أحد يحتاج كلمة سر حسابك.

1. App Store Connect → Users and Access → **Integrations** → App Store Connect API → Team Keys →
   «+» (أول مرة: Request Access ثم وافق).
2. Name: `Codemagic`، Access: **App Manager**. أنشئ.
3. سجّل **Issuer ID** و**Key ID**، وحمّل ملف `AuthKey_XXXX.p8`. **يُحمَّل مرة واحدة فقط**: احفظه في
   مكان آمن (ليس في المستودع ولا في واتساب).
4. مفتاح شهادة التوزيع (مرة واحدة، على جهازك):

   ```powershell
   ssh-keygen -t rsa -b 2048 -m PEM -f "$env:USERPROFILE\Desktop\ios_distribution_private_key" -q -N '""'
   ```

   الملف الناتج `ios_distribution_private_key` (بدون .pub) هو `CERTIFICATE_PRIVATE_KEY`. احفظه مع ملف .p8.

## ٤. Codemagic (أنت فقط)

الخطة المجانية فيها **٥٠٠ دقيقة macOS شهرياً** على جهاز Mac mini M2. النسخة الكاملة تأخذ تقريباً
٢٥–٣٥ دقيقة، والتحديث (patch) أقل. لا تفعّل الدفع (billing) إلا إذا قررت ذلك.

1. سجّل في [codemagic.io](https://codemagic.io) بحساب GitHub، وأضف المستودع `micro-erp-system`.
   اختر **codemagic.yaml** (وليس Workflow Editor).
2. Environment variables → أنشئ ثلاث مجموعات (Groups)، وفعّل **Secure** لكل قيمة سرية:

| المجموعة | المتغيّر | القيمة |
|---|---|---|
| `app_store` | `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID من البند ٣ |
| `app_store` | `APP_STORE_CONNECT_KEY_IDENTIFIER` | Key ID |
| `app_store` | `APP_STORE_CONNECT_PRIVATE_KEY` | نص ملف `.p8` كاملاً (من `-----BEGIN` إلى `END-----`) |
| `app_store` | `CERTIFICATE_PRIVATE_KEY` | نص ملف `ios_distribution_private_key` كاملاً |
| `shorebird` | `SHOREBIRD_TOKEN` | مفتاح جديد من Shorebird Console → Settings → Service accounts (دور Developer). **مفاتيح `shorebird login:ci` القديمة توقفت في ١ أكتوبر ٢٠٢٦** |
| `shorebird` | `SHOREBIRD_PATCH_PRIVATE_KEY` | نفس مفتاح توقيع التحديثات المستخدم لأندرويد (سر GitHub بنفس الاسم). للتحديثات فقط |
| `hisbah` | `API_BASE_URL` | نفس قيمة `MOBILE_API_BASE_URL` في GitHub (عنوان السيرفر على Render وينتهي بـ `/api/v1`) |

3. شغّل workflow **«iOS release (Shorebird) to TestFlight»** يدوياً من فرع `main` (بعد دمج هذا
   العمل). إذا نقص متغيّر، يتوقف البناء في أول دقيقة ويذكر اسمه.
4. بعد نجاح البناء تظهر النسخة في App Store Connect → TestFlight خلال ١٥–٣٠ دقيقة («Processing»).

**نسخة Xcode:** Apple تشترط منذ ٢٨ أبريل ٢٠٢٦ أن تُبنى كل نسخة بـ **Xcode 26 أو أحدث (iOS 26 SDK)**.
`codemagic.yaml` مثبّت على Xcode 26.6 وFlutter 3.47.7 (نفس نسخة أندرويد). لا تغيّرها إلا مع نسخة
كاملة جديدة، لأن تحديثات Shorebird يجب أن تُبنى بنفس نسخة Xcode التي بنت النسخة الأصلية.

## ٥. التجربة على آيفون حقيقي (TestFlight)

نحتاج **آيفون واحداً على الأقل** (iOS 15 أو أحدث) قبل إرسال التطبيق للمراجعة:

1. App Store Connect → TestFlight → Internal Testing → أضف نفسك (أو أي عضو في الفريق).
2. على الآيفون: حمّل تطبيق **TestFlight** من App Store، وافتح الدعوة.
3. جرّب: الدخول برقم الجوال، البيع، **مسح الباركود بالكاميرا**، الديون، **إرسال كشف الحساب
   برسالة SMS** (على آيفون قد لا يُكتب نص الرسالة تلقائياً: إن حصل ذلك أخبرني)، **طابعة
   البلوتوث** (على آيفون تعمل طابعات BLE فقط، والطابعات القديمة Classic Bluetooth قد لا تظهر)،
   الطباعة عبر AirPrint، الوضع بدون إنترنت، وضع الضيف، حذف الحساب، وأول فتح للمساعد (تظهر ورقة الموافقة).
4. التقط لقطات الشاشة من نفس الآيفون أو من آيفون أكبر (البند ٨).

## ٦. أسئلة الخصوصية في App Store Connect (App Privacy)

App Store Connect → التطبيق → **App Privacy**. رابط سياسة الخصوصية:
`https://hisbah-web.vercel.app/privacy`.

*Do you or your third-party partners collect data from this app?* **Yes**.

لكل نوع: **Linked to the user: Yes**، **Used for tracking: No**، والغرض **App Functionality**.

| Apple category → type | نجمع؟ | ملاحظة |
|---|---|---|
| Contact Info → Name | نعم | صاحب المتجر والموظفون، وأسماء زبائن المتجر ومورّديه |
| Contact Info → Phone Number | نعم | الدخول برقم الجوال، وأرقام الزبائن والمورّدين |
| Contact Info → Physical Address | نعم | عنوان المتجر (وعنوان الزبون إن كُتب) |
| Contact Info → Email Address | لا | الدخول برقم الجوال فقط |
| Financial Info → Other Financial Info | نعم | المبيعات والديون والدفعات التي يسجّلها المتجر |
| Financial Info → Payment Info / Credit Info | لا | التطبيق لا يأخذ أي دفع |
| User Content → Customer Support | نعم | تذاكر «الدعم الفني» |
| User Content → Other User Content | نعم | أسئلة المساعد الذكي المكتوبة أو المحوّلة من الصوت (انظر تحت) |
| User Content → Audio Data | لا | الصوت يحوّله نظام iOS إلى نص (خدمة Apple)، والتطبيق لا يحفظ الصوت ولا يرسله لسيرفر حسبة |
| User Content → Photos or Videos | لا | الكاميرا لمسح الباركود فقط، ولا تُحفظ الصور ولا تُرفع |
| Identifiers → User ID | نعم | رقم الحساب |
| Identifiers → Device ID | نعم | معرّف تثبيت عشوائي للمزامنة بدون إنترنت |
| Usage Data → Other Usage Data | نعم | سجل التعديلات (من غيّر ماذا) للأمان |
| Location / Contacts / Browsing / Search / Purchases / Diagnostics / Health | لا | لا يوجد في نسخة آيفون (لا يوجد ML Kit على آيفون؛ المسح عبر Apple Vision) |

**المساعد الذكي (Gemini):** عندما يستخدم صاحب المتجر المساعد، يرسل سيرفر حسبة نص السؤال وما يلزم
من بيانات المتجر (أسماء الزبائن وأرقامهم وديونهم، المخزون، المبيعات) إلى **Google Gemini** ليجهّز
الجواب، **بعد موافقة المستخدم في التطبيق فقط** (البند التالي). هذا مطابق لنموذج Data safety في Google Play
ولصفحة الخصوصية (PR #98). الأنواع أعلاه تغطيه (Name، Phone Number، Other Financial Info، Other User
Content)، فلا تحتاج نوعاً إضافياً. وإن سألك App Store Connect عن مشاركة بيانات مع طرف ثالث للذكاء الاصطناعي
فالجواب: Google Gemini، لتوليد ردود المساعد، بموافقة صريحة قبل أول استخدام، وقابلة للسحب.

> **القاعدة 5.1.2(i) — موافقة المساعد:** منذ نوفمبر ٢٠٢٥ تشترط Apple أن **يوضّح التطبيق نفسه** أن بيانات
> شخصية سترسل إلى ذكاء اصطناعي خارجي (Google)، وأن **يأخذ موافقة صريحة** قبل أول إرسال. حسبة تفعل ذلك
> الآن على آيفون وأندرويد: أول مرة يفتح المستخدم المساعد تظهر ورقة «قبل أن تسأل المساعد» تقول ما يُرسل
> (السؤال، وأسماء الأصناف والمبيعات، وأسماء الزبائن وأرقامهم وديونهم، وأرصدة المورّدين) وإلى من (Google
> Gemini)، وأن Google قد تستخدمها وفق شروط Gemini API، مع رابط سياسة الخصوصية وزرّين: «موافق، استخدم
> المساعد» و«لا، شكراً». بدون «موافق» لا تفتح المحادثة ولا تصل أي رسالة إلى المساعد (حتى من داخل شاشته).
> الموافقة تُحفظ لكل مستخدم (مستخدم آخر على نفس الجوال يُسأل من جديد)، ويمكن سحبها من قائمة ⋮ في شاشة
> المساعد: «سحب موافقتي على إرسال البيانات إلى Google»، فتُغلق المحادثة ويعود السؤال في المرة القادمة.
> المساعد مخفي أصلاً ما دام `GEMINI_API_KEY` غير مضبوط على السيرفر.

## ٧. ملاحظات المراجع (App Review Information)

App Store Connect → النسخة → App Review Information:

- **Sign-in required:** نعم. Username: `0599463691`، Password: كلمة سر متجر المراجع (اكتبها أنت
  هنا فقط، لا تضعها في المستودع ولا في الرسائل). **تأكد قبل الإرسال أن متجر المراجع مفعّل لمدة
  طويلة** وفيه أصناف وزبائن، حتى لا يرى المراجع شاشة «المتجر غير مفعّل».
- **Contact:** اسمك، رقمك بصيغة دولية، وبريدك.
- **Notes** (بالإنجليزية، انسخها كما هي):

```text
Hisbah is a point-of-sale and bookkeeping app for small shops in Gaza (Arabic UI, right-to-left).

Sign in: tap «تسجيل الدخول» (Sign in), enter the phone number and password above. There is no SMS code.
No sign-in needed: on the first screen tap «جرّب التطبيق بمحل تجريبي» (Try the app with a sample shop) to open a sample shop with
a month of sample products, customers and debts prepared by the server. Leaving the sample shop deletes it.

What to try: «بيع» (Sell) tab: add items by name or scan a barcode with the camera, then check out
as cash or customer debt. «الزبائن» (Customers): debts and repayments. «المزيد» (More) > «حذف الحساب»
deletes the account in the app.

Permissions are asked only when a feature is used: camera (barcode scanner), Bluetooth (receipt
printer), microphone and speech recognition (assistant voice button). Everything also works by typing.

The optional assistant (shown only when enabled for the shop) uses Google Gemini. Before its first use
the app explains what is sent to Google (the question and the shop data the reply needs, including
customer names, phone numbers and debts, plus a link to the privacy policy) and opens the chat only after
the user taps «موافق، استخدم المساعد» (Agree, use the assistant). «لا، شكراً» (No, thanks) sends nothing
and keeps the chat closed. Consent is stored per user and can be withdrawn from the assistant's ⋮ menu.

The app has no in-app purchases and does not sell anything. Shops use it under an agreement made
directly with Hisbah outside the app; the app contains no prices, payment links or purchase
instructions.

Over-the-air updates: the app uses Shorebird code push to deliver Dart-only bug fixes. Updates run in
Shorebird's interpreter, do not change the app's purpose and comply with guideline 3.3.1(b) / 2.5.2.
```

## ٨. صفحة المتجر

- **الوصف:** استعمل نص Google Play بعد حذف أي ذكر للتجربة المجانية أو الاشتراك أو الأسعار أو
  الدفع أو الموقع. على آيفون لا نذكر أن هناك شيئاً مدفوعاً.
- **Keywords** (١٠٠ حرف): مثلاً `نقطة بيع,دفتر ديون,محاسبة,مخزن,باركود,فواتير,بقالة,محل,كاشير`.
- **Support URL:** `https://hisbah-web.vercel.app` — **Privacy Policy URL:** `https://hisbah-web.vercel.app/privacy`.
- **Category:** Business (الثانوية: Finance أو Productivity).
- **Age rating:** أجب «لا» على كل أسئلة المحتوى ← الناتج المتوقع 4+.
- **لقطات الشاشة (آيفون فقط، لا نحتاج آيباد):**

| الحجم | المقاس بالبكسل (عمودي) | الأجهزة |
|---|---|---|
| **6.9 إنش** (مطلوب) | 1320 × 2868 أو 1290 × 2796 | iPhone 16/17 Pro Max، 15 Pro Max |
| **6.5 إنش** (مطلوب فقط إذا لم ترفع 6.9) | 1284 × 2778 أو 1242 × 2688 | iPhone 11 Pro Max، XS Max، 12/13/14 Plus |

  من ٣ إلى ١٠ لقطات، من التطبيق الحقيقي على آيفون (ليس لقطات أندرويد بشريط أندرويد). لا تظهر
  فيها أسعار اشتراك أو كلمة «تجربة».

## ٩. الإرسال للمراجعة

1. TestFlight تجربة ناجحة على آيفون حقيقي (البند ٥).
2. App Privacy (البند ٦). موافقة المساعد (5.1.2(i)) موجودة في التطبيق.
3. App Review Information (البند ٧) + لقطات ووصف (البند ٨).
4. Prepare for Submission → اختر النسخة من TestFlight → Add for Review → Submit.
5. المراجعة عادة ١–٣ أيام. إذا جاء رفض، انسخ نص الرفض كما هو وأرسله لي.

## ١٠. التحديثات بعد النشر (Shorebird OTA على آيفون)

- **مسموح:** Apple تسمح بتحديث كود Dart عبر Shorebird لأنه يعمل داخل مفسّر (interpreter) ولا يغيّر
  غرض التطبيق (القاعدتان 2.5.2 و3.3.1(b)). Shorebird يعمل على iOS بنفس `app_id` المستخدم لأندرويد.
- **التحديث (patch):** شغّل workflow «iOS OTA patch (Shorebird)» على Codemagic. يستهدف النسخة
  المكتوبة في `mobile/pubspec.yaml` (مثل 2.0.0+14)، وهي النسخة التي رفعها «iOS release».
- **يحتاج نسخة كاملة + مراجعة Apple:** أي تغيير في كود iOS الأصلي، إضافة/تحديث plugin، تغيير
  نسخة Flutter، تغيير `Info.plist` أو الأيقونة. ارفع رقم البناء (`+15`) في `pubspec.yaml` أولاً.
- **قاعدة 3.1.1 في كل تحديث:** على آيفون لا أسعار ولا «اشتراك» ولا «تجربة» ولا «جدّد» ولا رابط
  للموقع أو واتساب للدفع. الاختبار `app_store_ios_test.dart` يمنع ذلك تلقائياً في الشاشات الأساسية.
- **إشعارات الجوال** (ملخص الصباح، الديون…) تعمل على أندرويد فقط الآن. تفعيلها على آيفون يحتاج
  نسخة كاملة جديدة.

## ما لا يقدر عليه إلا صاحب حسبة

| # | الخطوة | التكلفة |
|---|---|---|
| ١ | حساب Apple Developer فرد (أو حساب الشريك المصري إن رُفضت الهوية) | ٩٩ دولار/سنة |
| ٢ | المعرّف `com.hisbah.smartshop` والتطبيق في App Store Connect | — |
| ٣ | مفتاح API (ملف .p8) ومفتاح شهادة التوزيع | — |
| ٤ | حساب Codemagic والمجموعات الثلاث، ومفتاح Shorebird جديد (service account) | مجاني (٥٠٠ دقيقة) |
| ٥ | آيفون واحد على الأقل لتجربة TestFlight ولقطات الشاشة | — |
| ٦ | تفعيل متجر المراجع 0599463691 لمدة طويلة، وكتابة كلمة سره في App Store Connect فقط | — |
| ٧ | أسئلة App Privacy، والوصف، والإرسال للمراجعة | — |

## المصادر

- متطلبات Xcode 26 / iOS 26 SDK منذ ٢٨ أبريل ٢٠٢٦: https://developer.apple.com/news/upcoming-requirements/
- إرشادات المراجعة (3.1.1، 3.3.1، 5.1.1(v)، 5.1.2(i)): https://developer.apple.com/app-store/review/guidelines/
- التسجيل والتحقق من الهوية: https://developer.apple.com/programs/enroll/ و https://developer.apple.com/support/identity-verification
- Shorebird على Codemagic: https://docs.shorebird.dev/code-push/ci/codemagic/
- نشر TestFlight من Codemagic: https://docs.codemagic.io/yaml-publishing/app-store-connect/
- مقاسات لقطات الشاشة: https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications
