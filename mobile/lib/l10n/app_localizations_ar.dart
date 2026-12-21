// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حسبة';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get guideTitle => 'دليل الاستخدام';

  @override
  String get guideCardTitle => 'جديد على حسبة؟';

  @override
  String get guideCardBody =>
      'جرّب في دقيقتين: أضف صنفاً بالباركود، ثم بِعه في فاتورة.';

  @override
  String get guideStart => 'ابدأ الدليل';

  @override
  String get guideLater => 'لاحقاً';

  @override
  String guideStep(int n, int total) {
    return 'الخطوة $n من $total';
  }

  @override
  String get guideWelcomeTitle => 'أهلاً بك في حسبة';

  @override
  String get guideWelcomeBody =>
      'سنجرب معاً أهم شيئين في المحل: إضافة صنف بالباركود، وعمل فاتورة بالباركود. كل ما تفعله هنا حقيقي ويُحفظ في متجرك.';

  @override
  String get guideAddTitle => 'أضف صنفك الأول بالباركود';

  @override
  String get guideAdd1 =>
      'اضغط «امسح صنفاً الآن» ووجّه الكاميرا إلى باركود أي صنف في محلك.';

  @override
  String get guideAdd2 =>
      'إن كان الصنف معروفاً نملأ اسمه، وأنت تكتب السعر والكمية الموجودة.';

  @override
  String get guideAdd3 => 'اضغط «حفظ»، ثم ارجع لتكمل الدليل.';

  @override
  String get guideAddAction => 'امسح صنفاً الآن';

  @override
  String get guideAddDone => 'أضفت صنفك الأول. أحسنت!';

  @override
  String get guideSaleTitle => 'اعمل فاتورتك الأولى بالباركود';

  @override
  String get guideSale1 =>
      'اضغط «افتح شاشة البيع» ثم امسح الصنف؛ يدخل السلة فوراً.';

  @override
  String get guideSale2 =>
      'امسح الصنف مرة ثانية لزيادة الكمية، أو امسح أصناف أخرى.';

  @override
  String get guideSale3 =>
      'اضغط «إتمام البيع»، اختر نقداً أو ديناً على زبون، ثم احفظ الفاتورة.';

  @override
  String get guideSaleAction => 'افتح شاشة البيع';

  @override
  String get guideDoneTitle => 'جاهز للعمل!';

  @override
  String get guideDoneBody =>
      'الفواتير في «المبيعات»، والديون في «الزبائن»، والمخزون في «المخزن». الإعدادات والدعم الفني في «المزيد»، ومنها تفتح هذا الدليل متى شئت.';

  @override
  String get guideFinish => 'ابدأ العمل';

  @override
  String get guideNext => 'التالي';

  @override
  String get guideSkip => 'تخطَّ هذه الخطوة';

  @override
  String get moreGuideSub => 'جرّب إضافة صنف وعمل فاتورة خطوة بخطوة';

  @override
  String get moreSupport => 'الدعم الفني';

  @override
  String get moreSupportSub => 'أرسل شكوى أو اقتراحاً لفريق حسبة';

  @override
  String get supportType => 'نوع الدعم';

  @override
  String get supportTypeTechnical => 'مشكلة تقنية';

  @override
  String get supportTypeAccount => 'الحساب والاشتراك';

  @override
  String get supportTypeSuggestion => 'اقتراح';

  @override
  String get supportTypeOther => 'أخرى';

  @override
  String get supportSubject => 'موضوع المشكلة';

  @override
  String get phSupportSubject => 'بكلمات قليلة، مثل: الطابعة لا تطبع الإيصال';

  @override
  String get supportDetails => 'تفاصيل المشكلة';

  @override
  String get phSupportDetails =>
      'ماذا حدث، وأين، ومتى؟ كلما كتبت أكثر ساعدناك أسرع';

  @override
  String get supportSend => 'إرسال الشكوى';

  @override
  String get supportSent => 'وصلت شكواك إلى فريق حسبة، وسنرد عليك هنا.';

  @override
  String get supportTypeRequired => 'اختر نوع الدعم.';

  @override
  String get supportSubjectRequired => 'اكتب موضوع المشكلة.';

  @override
  String get supportDetailsRequired => 'اكتب تفاصيل المشكلة.';

  @override
  String get supportMine => 'شكاواي';

  @override
  String get supportNone => 'لم ترسل أي شكوى بعد.';

  @override
  String get supportStatusOpen => 'جديدة';

  @override
  String get supportStatusInProgress => 'قيد المعالجة';

  @override
  String get supportStatusClosed => 'مغلقة';

  @override
  String get supportReply => 'رد فريق حسبة';

  @override
  String get supportLoadError =>
      'تعذّر تحميل الشكاوى. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get phBarcode => 'الرقم تحت خطوط الباركود على العبوة';

  @override
  String get phOpeningStock => 'كم عندك منه على الرف الآن';

  @override
  String get phPackSize => 'كم قطعة في الكرتونة';

  @override
  String get phPackPrice => 'سعر الكرتونة كاملة للزبون';

  @override
  String get phAddQty => 'كم وصلك من هذه البضاعة';

  @override
  String get phReason => 'سبب تغيير المخزون، مثل: بضاعة واردة';

  @override
  String get phAdjustQty => 'الكمية حسب نوع التعديل المختار أعلاه';

  @override
  String get phStoreName => 'الاسم الذي يظهر أعلى الإيصال';

  @override
  String get phAddress => 'الشارع أو أقرب معلم، يظهر على الإيصال';

  @override
  String get phArea => 'المدينة أو المنطقة، مثل: نابلس';

  @override
  String get phCurrentPw => 'كلمة المرور التي تدخل بها الآن';

  @override
  String get phConfirmPw => 'اكتب كلمة المرور الجديدة مرة ثانية';

  @override
  String get phLoginPw => 'كلمة مرور حسابك';

  @override
  String get phRegStoreName => 'اسم المحل كما يعرفه الزبائن';

  @override
  String get phOwnerName => 'اسمك الكامل';

  @override
  String get phStreet => 'الشارع أو أقرب معلم';

  @override
  String get phPhone => 'رقم جوالك، مثل 0599123456';

  @override
  String get phCustomerName => 'اسم الزبون كما تناديه';

  @override
  String get phPaidNow => 'كم دفع الزبون الآن بالشيكل';

  @override
  String get phPayAmount => 'المبلغ الذي دفعه الزبون بالشيكل';

  @override
  String get phVoidReason => 'لماذا تُلغى هذه الفاتورة';

  @override
  String get splashTagline => 'دفتر متجرك، في جيبك';

  @override
  String get splashSubline => 'المبيعات والديون والمخزن في مكان واحد';

  @override
  String get splashChecking => 'جارٍ التحقق من الجلسة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginHelper => 'أدخل بيانات حسابك في المتجر';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار';

  @override
  String get hidePassword => 'إخفاء';

  @override
  String get showPasswordA11y => 'إظهار كلمة المرور';

  @override
  String get hidePasswordA11y => 'إخفاء كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginSubmitting => 'جارٍ تسجيل الدخول…';

  @override
  String get passwordRequired => 'أدخل كلمة المرور';

  @override
  String get invalidCredentials => 'رقم الجوال أو كلمة المرور غير صحيحة.';

  @override
  String get tooManyAttempts => 'محاولات كثيرة. يمكنك المحاولة بعد';

  @override
  String loginButtonWait(String time) {
    return 'انتظر $time';
  }

  @override
  String get networkError =>
      'تعذّر الاتصال بالخادم. تحقق من الإنترنت ثم أعد المحاولة.';

  @override
  String get serverError => 'حدث خطأ في الخادم. أعد المحاولة بعد قليل.';

  @override
  String serverReference(String reference) {
    return 'رمز المرجع: $reference';
  }

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get sessionExpired => 'انتهت الجلسة. سجّل الدخول للمتابعة.';

  @override
  String get accountInactive =>
      'هذا الحساب موقوف. تواصل مع مالك المتجر لإعادة تفعيله.';

  @override
  String get storeRequired =>
      'الحساب غير مرتبط بمتجر. تواصل مع الدعم لربط حسابك بمتجر.';

  @override
  String get platformAdminOnWeb =>
      'هذا حساب إدارة المنصة، وليس له متجر. افتح لوحة إدارة المنصة من موقع حسبة على الحاسوب.';

  @override
  String get forbidden => 'ليس لديك صلاحية لهذا الإجراء.';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabPos => 'بيع';

  @override
  String get tabCustomers => 'الزبائن';

  @override
  String get tabProducts => 'المخزن';

  @override
  String get tabMore => 'المزيد';

  @override
  String get sellA11y => 'بيع';

  @override
  String get sellCurrentA11y => 'بيع — أنت في شاشة البيع';

  @override
  String get online => 'متصل';

  @override
  String get offline => 'غير متصل';

  @override
  String get offlineBanner => 'لا يوجد اتصال — البيع يحتاج إلى الإنترنت';

  @override
  String get placeholderHome => 'لوحة اليوم — شاشة هبوط المالك والمدير';

  @override
  String get placeholderCustomers => 'قائمة الزبائن';

  @override
  String get placeholderProducts => 'المخزن والأصناف اللي قرّبت تخلص';

  @override
  String get placeholderPos => 'سلة البيع — شاشة هبوط الموظف';

  @override
  String get placeholderBody =>
      'محتوى هذه الشاشة يُصمَّم في S4 (US-1508). هنا يظهر فقط إطار التطبيق: الرأس، حالة الاتصال، وشريط التنقل.';

  @override
  String get placeholderPosBody =>
      'المسح والسلة والدفع تُبنى في مرحلة لاحقة (S5). هنا يظهر فقط إطار التطبيق.';

  @override
  String get roleOwner => 'مالك';

  @override
  String get roleManager => 'مدير';

  @override
  String get roleEmployee => 'موظف';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get logoutConfirmBody =>
      'ستحتاج إلى رقم الجوال وكلمة المرور للدخول مجدداً.';

  @override
  String get stay => 'البقاء';

  @override
  String homeGreeting(String name) {
    return 'أهلاً، $name';
  }

  @override
  String get homeTodaySales => 'مبيعات اليوم';

  @override
  String homeInvoicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة',
      few: '$count فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
      zero: 'لا فواتير بعد',
    );
    return '$_temp0';
  }

  @override
  String get homeCash => 'نقدي';

  @override
  String get homeCredit => 'آجل (دين)';

  @override
  String get homeCollectedToday => 'تحصيل اليوم';

  @override
  String get homeOutstandingDebts => 'ديون مستحقة';

  @override
  String homeCustomersWithDebt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زبون مدين',
      few: '$count زبائن مدينون',
      two: 'زبونان مدينان',
      one: 'زبون واحد مدين',
      zero: 'لا زبائن مدينون',
    );
    return '$_temp0';
  }

  @override
  String get homeShortcuts => 'اختصارات';

  @override
  String get homeNewSale => 'بيع جديد';

  @override
  String get homeRecentInvoices => 'آخر فواتير اليوم';

  @override
  String get homeNoInvoices => 'لا توجد فواتير اليوم بعد';

  @override
  String get homeNoInvoicesBody => 'ابدأ أول عملية بيع من زر «بيع» في الأسفل.';

  @override
  String get homeWalkIn => 'زبون نقدي';

  @override
  String get homeLoadError => 'تعذّر تحميل لوحة اليوم.';

  @override
  String get currencySymbol => '₪';

  @override
  String get scanEntryTitle => 'عرض بيانات صنف';

  @override
  String get scanEntryBody =>
      'الاسم والسعر والمخزون. للعرض فقط، لا يُضاف إلى بيع.';

  @override
  String get scanBarcode => 'مسح باركود';

  @override
  String get scanCloseA11y => 'إغلاق الماسح والرجوع إلى البيع';

  @override
  String get scanTorchOnA11y => 'تشغيل الإضاءة';

  @override
  String get scanTorchOffA11y => 'إطفاء الإضاءة';

  @override
  String get scanInstruction => 'وجّه الباركود داخل الإطار';

  @override
  String get scanRead => 'تمت القراءة';

  @override
  String get scanPaused => 'المسح متوقف';

  @override
  String get scanSearchingCode => 'جارٍ البحث عن باركود…';

  @override
  String get scanSearchingProduct => 'جارٍ البحث عن الصنف…';

  @override
  String get scanHintTitle => 'صعب القراءة؟';

  @override
  String get scanHintBody =>
      'قرّب الباركود ببطء، أمِل الصنف لتجنب اللمعان، وشغّل الإضاءة. أو أدخله يدويًا.';

  @override
  String get scanManual => 'إدخال الباركود يدويًا';

  @override
  String get scanFound => 'لقينا الصنف';

  @override
  String get scanPrice => 'سعر البيع';

  @override
  String get scanStock => 'الكمية الموجودة';

  @override
  String get scanBarcodeLabel => 'الباركود';

  @override
  String get scanAnother => 'امسح صنف ثاني';

  @override
  String get scanBackToSale => 'الرجوع إلى البيع';

  @override
  String get scanNotFoundTitle => 'ما في صنف بهذا الباركود';

  @override
  String get scanNotFoundBody => 'تأكد من الرقم أو امسحه مرة أخرى.';

  @override
  String get scanAgain => 'مسح مرة أخرى';

  @override
  String get scanDeniedTitle => 'لا يمكن المسح بدون الكاميرا';

  @override
  String get scanDeniedBody =>
      'تحتاج حِسبة إلى الكاميرا لقراءة الباركود فقط أثناء المسح. يمكنك السماح الآن أو إدخال الرقم يدويًا.';

  @override
  String get scanAllowCamera => 'السماح بالكاميرا';

  @override
  String get scanBlockedBody =>
      'إذن الكاميرا مرفوض. فعّله من إعدادات الهاتف لقراءة الباركود، أو أدخل الرقم يدويًا.';

  @override
  String get scanBlockedPath => 'الإعدادات ← التطبيقات ← حِسبة ← الأذونات ←';

  @override
  String get scanBlockedPathCamera => 'الكاميرا';

  @override
  String get scanBlockedPathAllow => '← السماح أثناء استخدام التطبيق';

  @override
  String get scanOpenSettings => 'فتح الإعدادات';

  @override
  String get manualLabel => 'رقم الباركود';

  @override
  String get manualHint => 'الأرقام كما تظهر تحت خطوط الباركود';

  @override
  String get manualHelper => 'اكتب الأرقام كما تظهر تحت خطوط الباركود.';

  @override
  String get manualEmpty => 'أدخل رقم الباركود';

  @override
  String get manualSubmit => 'عرض الصنف';

  @override
  String get manualCancelA11y => 'إلغاء الإدخال اليدوي';

  @override
  String get lookupFailedTitle => 'تعذّر عرض الصنف';

  @override
  String get lookupSavedForRetry => 'محفوظ لإعادة المحاولة.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get backWord => 'رجوع';

  @override
  String get searchByName => 'بحث بالاسم';

  @override
  String get scanShort => 'مسح';

  @override
  String get totalWord => 'الإجمالي';

  @override
  String get payButton => 'الدفع';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      many: '$count صنفاً',
      few: '$count أصناف',
      two: 'صنفان',
      one: 'صنف واحد',
      zero: 'لا أصناف',
    );
    return '$_temp0';
  }

  @override
  String get scanLookingUp => 'جارٍ البحث عن الصنف…';

  @override
  String get barcodeWord => 'الباركود';

  @override
  String get scanAdded => 'أُضيف إلى السلة';

  @override
  String scanIncremented(String name) {
    return '+1 · $name';
  }

  @override
  String scanQuantityNow(String quantity) {
    return 'الكمية الآن $quantity';
  }

  @override
  String get scanAddedWeighed => 'أُضيف بالوزن';

  @override
  String get scanDuplicate => 'قراءة مكررة — لم تُضف';

  @override
  String get scanDuplicateBody =>
      'الباركود نفسه خلال 1.5 ثانية. امسح مجدداً بعد لحظة لإضافة قطعة.';

  @override
  String get scanUnknown => 'باركود غير معروف';

  @override
  String get scanUnknownBody => 'لا يوجد صنف بهذا الرقم في متجرك:';

  @override
  String get scanLookupFailed => 'تعذّر البحث عن الصنف';

  @override
  String get scanLookupFailedBody => 'تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get cartEmptyTitle => 'امسح أول صنف لتبدأ';

  @override
  String get cartEmptyBody =>
      'أو ابحث عنه بالاسم. البضاعة بالوزن تفتح شاشة إدخال الوزن.';

  @override
  String get unitChipPiece => 'قطعة';

  @override
  String get unitChipWeighed => 'بالوزن';

  @override
  String get pieceWord => 'قطعة';

  @override
  String get piecesWord => 'قطع';

  @override
  String get kgShort => 'كغ';

  @override
  String get gramShort => 'غ';

  @override
  String get justNew => 'جديد';

  @override
  String get justIncremented => '+1 الآن';

  @override
  String get justAddedWeighed => 'أُضيف الآن';

  @override
  String editWeightOf(String name) {
    return 'تعديل وزن $name';
  }

  @override
  String removeItem(String name) {
    return 'حذف $name';
  }

  @override
  String decreaseItem(String name) {
    return 'إنقاص $name';
  }

  @override
  String increaseItem(String name) {
    return 'زيادة $name';
  }

  @override
  String lineStockNote(String stock) {
    return 'المخزون المسجّل $stock فقط — قلّل الكمية أو اجرده قبل الدفع';
  }

  @override
  String get stockWord => 'الكمية';

  @override
  String get weightTitle => 'أدخل الوزن';

  @override
  String get weightTitleEdit => 'تعديل الوزن';

  @override
  String get perKg => 'لكل كغ';

  @override
  String get unitKilogram => 'كيلوغرام';

  @override
  String get unitGram => 'غرام';

  @override
  String get priceWord => 'السعر';

  @override
  String gramsEquals(String kg) {
    return '= $kg كغ';
  }

  @override
  String get weightHintKg => 'حتى 3 منازل عشرية (1 غ). مثال: 0.750';

  @override
  String get weightHintGram => 'بالغرام، أرقام صحيحة فقط';

  @override
  String get weightErrorZero => 'أدخل وزناً أكبر من صفر';

  @override
  String get weightErrorTooBig => 'الوزن أكبر من المسموح';

  @override
  String get weightCtaEmpty => 'أدخل الوزن للإضافة';

  @override
  String weightCtaAdd(String kg) {
    return 'إضافة $kg كغ ·';
  }

  @override
  String weightCtaUpdate(String kg) {
    return 'تحديث · $kg كغ ·';
  }

  @override
  String get removeFromCart => 'حذف من السلة';

  @override
  String get keyBackspace => 'حذف آخر رقم';

  @override
  String get keyDecimal => 'فاصلة عشرية';

  @override
  String get productSearchTitle => 'بحث عن صنف';

  @override
  String get productSearchHint => 'ابحث باسم الصنف أو الباركود';

  @override
  String get productSearchEmpty => 'ما في صنف بهذا الاسم';

  @override
  String get productSearchEmptyBody =>
      'تحقق من الكتابة. البضاعة تُضاف من لوحة الإدارة على الويب.';

  @override
  String get productSearchError => 'تعذّر تحميل البضاعة';

  @override
  String get listErrorBody => 'تحقق من الاتصال. البيع الحالي محفوظ كما هو.';

  @override
  String get checkoutTitle => 'الدفع';

  @override
  String get checkoutNotCreatedYet => 'لم تُنشأ الفاتورة بعد';

  @override
  String get backToCart => 'العودة إلى السلة';

  @override
  String get showItems => 'عرض الأصناف';

  @override
  String get hideItems => 'إخفاء الأصناف';

  @override
  String get editCart => 'تعديل السلة';

  @override
  String get saleModeLabel => 'طريقة البيع';

  @override
  String get modeCash => 'مدفوع كامل';

  @override
  String get modePartial => 'جزئي';

  @override
  String get modeCredit => 'دين';

  @override
  String get paidNowLabel => 'المبلغ المدفوع الآن';

  @override
  String paidHint(String total) {
    return 'أكبر من صفر وأقل من الإجمالي $total';
  }

  @override
  String get paidErrorInvalid =>
      'أدخل مبلغاً أكبر من صفر، بخانتين عشريتين كحد أقصى.';

  @override
  String get paidErrorNotBelowTotal =>
      'المدفوع يساوي الإجمالي أو يزيد عليه. اختر «مدفوع كامل» بدلاً من «جزئي».';

  @override
  String get paymentMethodLabel => 'وسيلة الدفع';

  @override
  String get methodCash => 'نقداً';

  @override
  String get methodCredit => 'من رصيده';

  @override
  String get methodJawwalPay => 'جوال باي';

  @override
  String get methodPalPay => 'بال باي';

  @override
  String get methodBankOfPalestine => 'بنك فلسطين';

  @override
  String get methodNone => 'لا شيء';

  @override
  String get customerLabel => 'الزبون';

  @override
  String get optionalWord => 'اختياري';

  @override
  String get requiredWord => 'مطلوب';

  @override
  String get balanceWord => 'الرصيد';

  @override
  String get limitWord => 'السقف';

  @override
  String get noLimitLong => 'بلا سقف دين';

  @override
  String get noLimitShort => 'بلا سقف';

  @override
  String get changeWord => 'تغيير';

  @override
  String get pickCustomer => 'اختيار الزبون';

  @override
  String get addCustomerToInvoice => 'إضافة زبون إلى الفاتورة';

  @override
  String get customerRequiredPartial =>
      'اختر الزبون — البيع الجزئي يُسجَّل ديناً باسمه';

  @override
  String get customerRequiredCredit =>
      'اختر الزبون — البيع بالدين يُسجَّل باسمه';

  @override
  String get dueLabel => 'موعد السداد';

  @override
  String get optionalParen => '(اختياري)';

  @override
  String get dueNone => 'بدون موعد';

  @override
  String get dueWeek => 'بعد 7 أيام';

  @override
  String get dueMonth => 'بعد 30 يوماً';

  @override
  String get dueOn => 'الاستحقاق:';

  @override
  String get negativeStockTitle => 'الكمية أكثر من المخزون — عدّلها قبل الدفع';

  @override
  String negativeStockRow(String stock, String quantity) {
    return 'المسجّل $stock · المطلوب $quantity';
  }

  @override
  String get negativeStockBody =>
      'الكمية أكبر من المخزون المسجّل في النظام. سيتم البيع، وسيصبح المخزون سالباً ويظهر للمالك في قائمة مراجعة المخزون.';

  @override
  String get limitBlockedTitle => 'تجاوز سقف الدين — لا يمكنك إتمام البيع';

  @override
  String limitBalanceNowOf(String name) {
    return 'رصيد $name الآن';
  }

  @override
  String get limitThisSaleDebt => 'دين هذا البيع';

  @override
  String get limitCeiling => 'سقف الدين';

  @override
  String get limitOverBy => 'الزيادة على السقف';

  @override
  String limitServerBody(String name) {
    return 'رفض الخادم البيع: رصيد $name تغيّر منذ تحميل القائمة، والدين الجديد يتجاوز سقفه الآن. لم تُنشأ فاتورة.';
  }

  @override
  String get limitBlockedHelp =>
      'زِد المبلغ المدفوع حتى لا يتجاوز الدين السقف، أو اطلب من المالك أو المدير إتمام البيع من حسابه.';

  @override
  String limitWarnTitle(String name) {
    return 'سيتجاوز رصيد $name سقف الدين';
  }

  @override
  String limitWarnBody(String after, String limit, String over) {
    return 'الرصيد بعد البيع $after والسقف $limit (زيادة $over).';
  }

  @override
  String get limitWarnHelp =>
      'لديك صلاحية التجاوز. ستُطلب منك موافقة صريحة، ويُسجَّل التجاوز باسمك.';

  @override
  String get submitOfflineTitle => 'لا يوجد اتصال — لم يُرسَل البيع';

  @override
  String get submitOfflineBody =>
      'لم يصل الطلب إلى الخادم. تحقق من الإنترنت ثم أعد المحاولة. البيع لن يُسجَّل مرتين.';

  @override
  String get submitUncertainTitle =>
      'انقطع الاتصال أثناء الحفظ — النتيجة غير مؤكدة';

  @override
  String get submitUncertainBody =>
      'قد يكون البيع سُجّل أو لا. أعد المحاولة للتحقق: يُرسَل الطلب نفسه بالمفتاح نفسه، فلا يتكرر البيع. التعديل مقفل حتى يتأكد.';

  @override
  String get submitServerTitle => 'حدث خطأ في الخادم — لم يُسجَّل البيع';

  @override
  String get submitServerBody =>
      'أعد المحاولة بعد قليل. إن تكرر الخطأ، أعطِ رمز المرجع للدعم.';

  @override
  String get submitRejectedTitle => 'لم يُسجَّل البيع';

  @override
  String get paidWord => 'المدفوع';

  @override
  String get remainingWord => 'المتبقي';

  @override
  String get statusPaidFull => 'مدفوع بالكامل';

  @override
  String get statusPartialDebt => 'جزئي — يبقى ديناً';

  @override
  String get statusFullDebt => 'دين كامل';

  @override
  String get barLimitBlocked => 'لا يمكن المتابعة: الدين يتجاوز سقف الزبون';

  @override
  String get barPaidFull => 'مدفوع بالكامل — لا دين';

  @override
  String barDebtOn(String amount, String name) {
    return 'سيُسجَّل دين $amount على $name';
  }

  @override
  String barDebtNoCustomer(String amount) {
    return 'سيبقى $amount ديناً — اختر الزبون';
  }

  @override
  String get confirmSale => 'تأكيد البيع ·';

  @override
  String get savingSale => 'جارٍ حفظ البيع…';

  @override
  String get savingShort => 'جارٍ الحفظ…';

  @override
  String get verifyAndRetry => 'التحقق وإعادة المحاولة';

  @override
  String get continueOverLimit => 'متابعة رغم تجاوز السقف…';

  @override
  String get retrySale => 'إعادة المحاولة ·';

  @override
  String get overrideTitle => 'تأكيد تجاوز سقف الدين';

  @override
  String get overrideBalanceNow => 'الرصيد الحالي';

  @override
  String get overrideBalanceAfter => 'الرصيد بعد البيع';

  @override
  String overrideNote(String name, String role) {
    return 'بالموافقة يُنشأ البيع ويُسجَّل التجاوز في سجل التدقيق باسم $name ($role). إغلاق هذه النافذة لا يُتم البيع.';
  }

  @override
  String get overrideForbidden =>
      'رفض الخادم التجاوز: حسابك لا يملك هذه الصلاحية الآن. لم يُسجَّل البيع.';

  @override
  String get overrideBack => 'رجوع دون إتمام';

  @override
  String get overrideConfirm => 'أوافق على التجاوز وأؤكد البيع';

  @override
  String get pickerTitle => 'اختيار الزبون';

  @override
  String get pickerCancel => 'إلغاء الاختيار';

  @override
  String get pickerSearchHint => 'ابحث بالاسم أو رقم الهاتف';

  @override
  String get pickerNeedsCustomer =>
      'البيع الجزئي أو بالدين يحتاج زبوناً لتسجيل الدين باسمه.';

  @override
  String get pickerLoading => 'جارٍ تحميل الزبائن';

  @override
  String get pickerEmpty => 'لا يوجد زبون بهذا الاسم أو الرقم';

  @override
  String get pickerEmptyBody => 'تحقق من الكتابة، أو أضفه زبوناً جديداً.';

  @override
  String pickerAddNamed(String name) {
    return 'إضافة «$name» زبوناً جديداً';
  }

  @override
  String get pickerNewCustomer => 'زبون جديد';

  @override
  String get pickerError => 'تعذّر تحميل الزبائن';

  @override
  String get pickerErrorBody => 'تحقق من الاتصال. البيع الحالي محفوظ كما هو.';

  @override
  String get pickerSkip => 'متابعة بدون زبون';

  @override
  String get owesWord => 'عليه';

  @override
  String get noDebtWord => 'لا دين';

  @override
  String get newCustomerTitle => 'زبون جديد';

  @override
  String get newCustomerName => 'اسم الزبون';

  @override
  String get newCustomerPhone => 'رقم الهاتف';

  @override
  String get newCustomerPhoneHint => 'رقم جوال الزبون، 10 أرقام';

  @override
  String get newCustomerNameRequired => 'اكتب اسم الزبون';

  @override
  String get newCustomerPhoneInvalid => 'رقم الهاتف 10 أرقام ويبدأ بـ 0';

  @override
  String get newCustomerSave => 'حفظ واختيار الزبون';

  @override
  String get newCustomerBack => 'رجوع إلى البحث';

  @override
  String get receiptDoneTitle => 'تم البيع';

  @override
  String get receiptPaidWord => 'دُفع';

  @override
  String get receiptPaidTail => 'بالكامل';

  @override
  String get receiptDebtWord => 'سُجّل دين';

  @override
  String receiptDebtTail(String name) {
    return 'على $name';
  }

  @override
  String get receiptVoidedTitle => 'أُلغيت الفاتورة';

  @override
  String get receiptInvoiceWord => 'الفاتورة';

  @override
  String get receiptVoidedTail => 'محفوظة في السجل بحالة «ملغاة»';

  @override
  String get receiptNumber => 'رقم الفاتورة';

  @override
  String get receiptDate => 'التاريخ';

  @override
  String get receiptSeller => 'البائع';

  @override
  String get remainingAsDebt => 'المتبقي ديناً';

  @override
  String get voidedStamp => 'ملغاة';

  @override
  String receiptNegativeNote(String names) {
    return 'سُجّل «$names» بمخزون سالب، وأُضيف إلى قائمة مراجعة المخزون لدى المالك.';
  }

  @override
  String receiptOverrideNote(String customer, String user) {
    return 'تم تجاوز سقف دين $customer بموافقة $user. التجاوز مسجّل في سجل التدقيق.';
  }

  @override
  String get receiptReplayNote =>
      'تحققنا من الخادم: البيع مسجّل مرة واحدة فقط رغم انقطاع الاتصال.';

  @override
  String receiptVoidedBy(String name, String time) {
    return 'أُلغيت بواسطة $name · $time';
  }

  @override
  String receiptVoidReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get receiptVoidEffect =>
      'أُعيد المخزون وأُلغي الدين المرتبط. الفاتورة باقية في السجل بحالة «ملغاة».';

  @override
  String get newSale => 'بيع جديد';

  @override
  String get voidInvoiceEllipsis => 'إلغاء الفاتورة…';

  @override
  String voidTitle(int id) {
    return 'إلغاء الفاتورة #$id';
  }

  @override
  String get voidEffectsTitle => 'عند الإلغاء:';

  @override
  String get voidEffectStock => 'تُعاد كميات الأصناف إلى المخزون.';

  @override
  String voidEffectDebt(String amount, String name) {
    return 'يُلغى الدين المرتبط $amount على $name.';
  }

  @override
  String get voidEffectKept =>
      'تبقى الفاتورة في السجل بحالة «ملغاة» ولا تُحذف.';

  @override
  String get voidEffectFinal => 'لا يمكن التراجع عن الإلغاء.';

  @override
  String get voidReasonLabel => 'سبب الإلغاء (مطلوب)';

  @override
  String get voidReasonRequired => 'اكتب سبب الإلغاء — يُحفظ في سجل التدقيق';

  @override
  String get voidBlocked =>
      'لا يمكن إلغاء هذه الفاتورة: عليها دفعات لاحقة أو مرتجعات. استخدم «مرتجع» من إدارة المبيعات على الويب.';

  @override
  String get voidForbidden =>
      'ليست لديك صلاحية إلغاء الفواتير. الإلغاء للمالك أو المدير.';

  @override
  String get voidNetwork => 'تعذّر الاتصال — لم تُلغَ الفاتورة. أعد المحاولة.';

  @override
  String get voiding => 'جارٍ الإلغاء…';

  @override
  String get voidConfirm => 'إلغاء الفاتورة نهائياً';

  @override
  String get custSearchHint => 'بحث بالاسم أو الهاتف';

  @override
  String get custAdd => '+ زبون';

  @override
  String get custSearchMin => 'اكتب حرفين أو أكثر للبحث.';

  @override
  String get custEmptyTitle => 'ما في زبائن لسّا';

  @override
  String get custEmptyBody => 'أضف زبائن الدين. البيع النقدي لا يحتاج زبوناً.';

  @override
  String custNoResults(String query) {
    return 'لا زبون باسم «$query»';
  }

  @override
  String get custNoResultsBody => 'أضفه الآن بالاسم والهاتف.';

  @override
  String custAddNamed(String name) {
    return 'إضافة «$name»';
  }

  @override
  String get custLoadError =>
      'تعذّر تحميل الزبائن. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get custOverdue => 'متأخر';

  @override
  String get custInactive => 'موقوف';

  @override
  String get custRemaining => 'الباقي عليه';

  @override
  String custOverdueAmount(String amount) {
    return 'متأخر $amount';
  }

  @override
  String custLimit(String amount) {
    return 'حد الدين $amount';
  }

  @override
  String get custNoLimit => 'بلا حد للدين';

  @override
  String get custRecordPayment => 'قبض دفعة';

  @override
  String custCall(String phone) {
    return 'اتصال بـ $phone';
  }

  @override
  String get custOpenDebts => 'ديون مفتوحة';

  @override
  String get custNoOpenDebts => 'ما عليه ديون مفتوحة.';

  @override
  String get custRecentPayments => 'آخر الدفعات';

  @override
  String get custNoPayments => 'ما في دفعات لسّا.';

  @override
  String custDebtSale(int id) {
    return 'فاتورة #$id';
  }

  @override
  String get custDebtOpening => 'دين قديم';

  @override
  String custDue(String date) {
    return 'استحقاق $date';
  }

  @override
  String get custNoDue => 'بلا تاريخ استحقاق';

  @override
  String get custStatusOpen => 'مفتوح';

  @override
  String get custReversed => 'معكوسة';

  @override
  String get custDetailError => 'تعذّر تحميل ملف الزبون.';

  @override
  String get custInactiveNote =>
      'هذا الزبون موقوف: لا يظهر في البيع الجديد، ودفعاته مقبولة.';

  @override
  String get custStatementPreparing => 'جارٍ تجهيز الرابط…';

  @override
  String get custStatementError => 'تعذّر تجهيز رابط الكشف. حاول مرة أخرى.';

  @override
  String get custStatementMenu => 'رابط كشف الحساب';

  @override
  String get custStatementRenew => 'تجديد رابط الكشف';

  @override
  String get custStatementRenewBody =>
      'سيتوقف الرابط المرسل سابقاً فوراً، وتحتاج أن ترسل الرابط الجديد للزبون.';

  @override
  String get custStatementStop => 'إيقاف رابط الكشف';

  @override
  String get custStatementStopBody =>
      'لن يفتح الزبون كشفه من الرابط المرسل. يمكنك إرسال رابط جديد في أي وقت.';

  @override
  String get custStatementRenewed => 'جُدّد الرابط. أرسله للزبون من جديد.';

  @override
  String get custStatementStopped => 'أُوقف رابط الكشف.';

  @override
  String get custStatementSendSms => 'إرسال الكشف برسالة SMS';

  @override
  String custStatementSmsText(
    String customer,
    String store,
    String total,
    String link,
  ) {
    return 'مرحباً $customer، كشف حسابك من $store: المستحق $total شيكل. التفاصيل: $link';
  }

  @override
  String get custStatementSmsHint =>
      'يفتح تطبيق الرسائل والرسالة جاهزة، وأنت من يضغط «إرسال».';

  @override
  String get custStatementSmsNoPhone =>
      'رقم الزبون لا يصلح للرسائل، فاكتب الرقم في تطبيق الرسائل.';

  @override
  String get custStatementSmsFailed =>
      'تعذّر فتح تطبيق الرسائل على هذا الجوال.';

  @override
  String get notebookTitle => 'دفتر الديون مفتوح مجاناً';

  @override
  String get notebookBody =>
      'تستطيع إضافة الزبائن وتسجيل ديونهم وتسديدها وإرسال كشف الحساب لهم. البيع والمخزن والموردون والتقارير غير مفعّلة لمتجرك الآن.';

  @override
  String get notebookOpen => 'افتح دفتر الديون';

  @override
  String get notebookBanner =>
      'انتهت الفترة التجريبية، ودفتر الديون ما زال مفتوحاً لك مجاناً.';

  @override
  String trialDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'باقي $days يوماً من الفترة التجريبية',
      few: 'باقي $days أيام من الفترة التجريبية',
      two: 'باقي يومان من الفترة التجريبية',
      one: 'باقي يوم واحد من الفترة التجريبية',
    );
    return '$_temp0';
  }

  @override
  String trialEndsOn(String date) {
    return 'تنتهي في $date، وبعدها يبقى دفتر الديون مجانياً.';
  }

  @override
  String payTitle(String name) {
    return 'دفعة من $name';
  }

  @override
  String get payAmount => 'المبلغ';

  @override
  String get payFull => 'كل الباقي';

  @override
  String get payOther => 'مبلغ آخر';

  @override
  String payRemainingNote(String amount) {
    return 'المتبقي $amount';
  }

  @override
  String get payMethod => 'طريقة الدفع';

  @override
  String get payNow => 'الباقي هلّأ';

  @override
  String get payThis => 'الدفعة';

  @override
  String get payAfter => 'الباقي بعد الدفعة';

  @override
  String get payOldestFirst => 'تُوزَّع على الديون من الأقدم استحقاقاً.';

  @override
  String payConfirm(String amount) {
    return 'تأكيد استلام $amount';
  }

  @override
  String get paySaving => 'جارٍ تسجيل الدفعة…';

  @override
  String get payRetry => 'إعادة المحاولة';

  @override
  String get payUncertain =>
      'لم يصل رد الخادم، فلا نعرف إن سُجّلت الدفعة. اضغط «إعادة المحاولة»: تُرسل بنفس المفتاح فلن تُسجَّل مرتين.';

  @override
  String get payInvalid => 'أدخل مبلغاً صحيحاً بخانتين عشريتين على الأكثر.';

  @override
  String payCreditNote(String amount) {
    return 'الزائد $amount يبقى رصيداً للزبون عندك، ويُخصم من أول دين جديد عليه.';
  }

  @override
  String get payNoDebtNote => 'ما عليه دين: المبلغ كله يبقى رصيداً له عندك.';

  @override
  String get payCreditAfter => 'يصير رصيده عندك';

  @override
  String payDoneCredit(String name, String amount) {
    return 'رصيد $name عندك الآن $amount';
  }

  @override
  String get custCreditTitle => 'رصيده عندك';

  @override
  String custCreditChip(String amount) {
    return 'له رصيد $amount';
  }

  @override
  String get custCreditHint => 'يُخصم وحده من أول دين جديد عليه.';

  @override
  String get custListCredit => 'له رصيد';

  @override
  String get payNothing => 'لا يوجد على هذا الزبون مبلغ متبقٍّ.';

  @override
  String payDone(String amount) {
    return 'استُلمت $amount';
  }

  @override
  String payDoneRemaining(String name, String amount) {
    return 'المتبقي على $name الآن $amount';
  }

  @override
  String get payDoneButton => 'تم';

  @override
  String get prodSearchHint => 'بحث بالاسم أو الباركود';

  @override
  String get prodAdd => '+ بضاعة';

  @override
  String get prodFilterAll => 'الكل';

  @override
  String get prodFilterLow => 'منخفض';

  @override
  String get prodFilterNegative => 'سالب';

  @override
  String get prodEmptyTitle => 'ما في بضاعة لسّا';

  @override
  String get prodEmptyBody =>
      'امسح رمز الصنف أو الباركود لإضافته بسرعة، أو استورد قائمتك من الويب.';

  @override
  String get prodNoResults => 'ما في بضاعة بهذا الاسم.';

  @override
  String get prodLoadError => 'تعذّر تحميل البضاعة.';

  @override
  String get prodStockOk => 'متوفر';

  @override
  String get prodStockLow => 'منخفض';

  @override
  String get prodStockOut => 'نفد';

  @override
  String get prodStockNegative => 'سالب';

  @override
  String get prodPerPiece => 'قطعة';

  @override
  String get prodPerKg => 'كغ';

  @override
  String get addTitle => 'إضافة صنف';

  @override
  String get addScan => 'مسح رمز QR أو الباركود';

  @override
  String get addScanSub => 'نقرأ ما في الرمز ونعبّئ الحقول';

  @override
  String get addManual => 'إدخال يدوي';

  @override
  String get addManualSub => 'للأصناف بلا رمز، مثل الموزون';

  @override
  String get addChecking => 'جارٍ التحقق من الرمز…';

  @override
  String get addExistsTitle => 'الصنف موجود';

  @override
  String addExistsBody(String code) {
    return 'الباركود $code مسجّل في متجرك. لن نضيفه مرة ثانية.';
  }

  @override
  String get addScanAnother => 'مسح رمز آخر';

  @override
  String get addFromCode => 'من الرمز';

  @override
  String get addBarcodeOnly => 'الرمز يحتوي الباركود فقط. أكمل الاسم والسعر.';

  @override
  String addReadFields(String fields) {
    return 'قرأنا من الرمز: $fields. راجعها قبل الحفظ.';
  }

  @override
  String get addFieldName => 'الاسم';

  @override
  String get addFieldBarcode => 'الباركود';

  @override
  String get addFieldPrice => 'السعر';

  @override
  String get addFieldUnit => 'الوحدة';

  @override
  String get addUnreadable =>
      'هذا الرمز لا يحتوي بيانات صنف. أدخل الصنف يدوياً؛ لن نستخدم محتواه.';

  @override
  String get addManualNote => 'إدخال يدوي. الاسم وسعر البيع مطلوبان.';

  @override
  String get addLookupFailed =>
      'تعذّر التحقق من وجود الصنف الآن؛ سنتحقق عند الحفظ.';

  @override
  String get addFromCatalog =>
      'هذا الصنف معروف في حسبة، فملأنا اسمه ووحدته. أدخل سعر البيع والتكلفة والكمية لمتجرك.';

  @override
  String get formNewTitle => 'صنف جديد';

  @override
  String get formName => 'اسم الصنف';

  @override
  String get formNameHint => 'مثال: تمر مجهول 1 كغ';

  @override
  String get formBarcode => 'الباركود';

  @override
  String get formOptional => 'اختياري';

  @override
  String get formSoldBy => 'يُباع';

  @override
  String get formByPiece => 'بالقطعة';

  @override
  String get formByKg => 'بالوزن (كغ)';

  @override
  String get formPrice => 'السعر للزبون (سعر البيع)';

  @override
  String get formCost => 'تكلفة الصنف عليك (سعر الشراء)';

  @override
  String get formStock => 'الكمية الموجودة الآن';

  @override
  String get formMin => 'نبّهني لمّا توصل الكمية إلى';

  @override
  String get formNameRequired => 'اكتب اسم الصنف.';

  @override
  String get formPriceInvalid => 'أدخل سعراً صحيحاً.';

  @override
  String get formStockPiece => 'عدد صحيح للصنف بالقطعة.';

  @override
  String get formStockKg => 'حتى 3 خانات عشرية.';

  @override
  String get formSave => 'حفظ الصنف';

  @override
  String get formSaving => 'جارٍ الحفظ…';

  @override
  String get formNetwork =>
      'تعذّر الحفظ: لا اتصال بالخادم. بياناتك باقية في النموذج؛ أعد المحاولة.';

  @override
  String get formForbidden =>
      'إضافة البضاعة للمالك أو المدير. اطلب من المالك إضافته.';

  @override
  String get formFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String savedTitle(String name) {
    return 'أُضيف «$name»';
  }

  @override
  String get savedScanNext => 'امسح صنف ثاني';

  @override
  String get savedBack => 'الرجوع للمخزن';

  @override
  String get homeAttention => 'يحتاج انتباهك';

  @override
  String homeOverdueAlert(int count) {
    return 'ديون متأخرة: $count';
  }

  @override
  String homeDueTodayAlert(int count) {
    return 'مستحق اليوم: $count';
  }

  @override
  String homeLowStockAlert(int count) {
    return 'بضاعة تحت الحد: $count';
  }

  @override
  String homeNegativeAlert(int count) {
    return 'مخزون سالب للمراجعة: $count';
  }

  @override
  String get homeAllClear => 'لا شيء يحتاج انتباهك الآن.';

  @override
  String get homeCollections => 'التحصيلات';

  @override
  String homeCollectionsSplit(String atSale, String repayments) {
    return 'عند البيع $atSale · ديون $repayments';
  }

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginCreateStore => 'إنشاء متجر جديد';

  @override
  String get storeSuspended =>
      'حساب هذا المتجر موقوف. تواصل مع إدارة حسبة لإعادة تفعيله.';

  @override
  String get registerTitle => 'إنشاء متجر جديد';

  @override
  String get registerHelper =>
      'ثلاث خطوات، وتبدأ بفترة تجريبية مجانية 30 يوماً.';

  @override
  String registerStepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get registerStepStore => 'المتجر';

  @override
  String get registerStepStoreSub => 'لنبدأ باسم متجرك واسم صاحبه المسؤول عنه.';

  @override
  String get registerStepContact => 'الموقع والتواصل';

  @override
  String get registerStepContactSub =>
      'الهاتف والعنوان يظهران على إيصال الزبون.';

  @override
  String get registerStepAccount => 'بيانات الدخول';

  @override
  String get registerStepAccountSub =>
      'اختر كلمة المرور التي تدخل بها إلى حسبة مع رقم جوالك.';

  @override
  String get storeNameLabel => 'اسم المتجر';

  @override
  String get ownerNameLabel => 'اسم صاحب المتجر';

  @override
  String get storePhoneLabel => 'رقم الهاتف';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get cityHint => 'اختر المدينة';

  @override
  String get streetLabel => 'العنوان (الشارع والمنطقة)';

  @override
  String get passwordConfirmLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordMinHint => 'كلمة مرور للدخول، 8 أحرف على الأقل';

  @override
  String get storeNameRequired => 'يرجى إدخال اسم المتجر.';

  @override
  String get ownerNameRequired => 'يرجى إدخال اسم صاحب المتجر.';

  @override
  String get phoneRequired => 'اكتب رقم جوالك.';

  @override
  String get phoneInvalid => 'رقم الجوال 10 أرقام يبدأ بـ 05، مثل 0599123456.';

  @override
  String get cityRequired => 'يرجى اختيار المدينة.';

  @override
  String get streetRequired => 'يرجى إدخال عنوان المتجر.';

  @override
  String get passwordTooShort => 'كلمة المرور 8 أحرف على الأقل.';

  @override
  String get passwordMismatch => 'التأكيد لا يطابق كلمة المرور.';

  @override
  String get phoneTaken =>
      'هذا الرقم مسجّل مسبقاً. سجّل الدخول، أو استخدم رقماً آخر.';

  @override
  String get registerFailedTaken => 'لم يُنشأ المتجر: رقم الجوال مستخدم.';

  @override
  String get registerFailedValidation =>
      'لم يُنشأ المتجر. راجع الحقول المعلّمة.';

  @override
  String get registerNetworkError =>
      'تعذّر الاتصال بالخادم. بياناتك باقية في النموذج، أعد المحاولة.';

  @override
  String get registerServerError =>
      'حدث خطأ في الخادم ولم يُنشأ المتجر. أعد المحاولة بعد قليل.';

  @override
  String get registerNext => 'التالي';

  @override
  String get registerBack => 'رجوع';

  @override
  String get registerSubmit => 'إنشاء المتجر';

  @override
  String get registerSubmitting => 'جارٍ إنشاء المتجر…';

  @override
  String get registerHaveAccount => 'لديك حساب؟';

  @override
  String get registerSignIn => 'تسجيل الدخول';

  @override
  String get subscriptionTrialEndedTitle => 'انتهت الفترة التجريبية';

  @override
  String get subscriptionPaidEndedTitle => 'انتهى اشتراك متجرك';

  @override
  String subscriptionEndedOn(String store, String date) {
    return 'متجر «$store»، انتهت في $date';
  }

  @override
  String get subscriptionDataSafe =>
      'بياناتك محفوظة كما هي: الزبائن والديون والمبيعات والمخزن. يعود كل شيء فور تفعيل الاشتراك.';

  @override
  String get subscriptionContactSupport => 'تواصل مع الدعم';

  @override
  String subscriptionSupportMessage(String store, String phone) {
    return 'مرحباً، أحتاج مساعدة بخصوص متجر «$store» على حسبة.\nالجوال: $phone';
  }

  @override
  String subscriptionWhatsappFailed(String number) {
    return 'تعذّر فتح واتساب. رقم الدعم: $number';
  }

  @override
  String get subscriptionCheckAgain => 'تحقق من جديد';

  @override
  String get subscriptionChecking => 'جارٍ التحقق…';

  @override
  String get subscriptionStillInactive => 'لم يُفعَّل الاشتراك بعد.';

  @override
  String get saleScanTitle => 'مسح أصناف البيع';

  @override
  String get saleScanKeepGoing => 'الكاميرا شغّالة: امسح الصنف اللي بعده';

  @override
  String get saleScanCloseA11y => 'إغلاق الكاميرا والعودة إلى السلة';

  @override
  String get cartPanelTitle => 'السلة';

  @override
  String get saleScanEmptyBody =>
      'وجّه الكاميرا إلى باركود الصنف. تبقى الكاميرا مفتوحة لتضيف البضاعة واحداً تلو الآخر.';

  @override
  String get completeSale => 'إتمام البيع';

  @override
  String methodRecordOnly(String method) {
    return 'تأكد من وصول المبلغ إلى $method قبل التأكيد؛ حسبة تسجّل الدفع فقط ولا تتحقق منه.';
  }

  @override
  String get invTitle => 'إضافة بضاعة بالمسح';

  @override
  String get invInstruction =>
      'امسح باركود الصنف لإضافته إلى متجرك. لا يدخل سلة البيع.';

  @override
  String get invWaiting => 'أكمل النموذج أو أغلقه لمسح الصنف التالي';

  @override
  String get invCloseA11y => 'إغلاق الكاميرا والرجوع للمخزن';

  @override
  String get invBackToScanning => 'إغلاق والعودة إلى المسح';

  @override
  String invStockNow(String stock) {
    return 'الكمية الآن $stock';
  }

  @override
  String get invExistsNote =>
      'هذا الصنف في متجرك، فلن يُضاف مرة ثانية. لإدخال بضاعة جديدة منه اختر «إضافة كمية».';

  @override
  String get invAddStock => 'إضافة كمية';

  @override
  String invAddStockQty(String unit) {
    return 'الكمية المستلمة ($unit)';
  }

  @override
  String get invReason => 'السبب';

  @override
  String get invReasonDefault => 'بضاعة واردة';

  @override
  String get invReasonRequired => 'اكتب سبب إضافة الكمية.';

  @override
  String get invQtyPiece => 'أدخل عدداً صحيحاً أكبر من صفر.';

  @override
  String get invQtyKg => 'أدخل وزناً أكبر من صفر، حتى 3 خانات عشرية.';

  @override
  String get invAddStockSave => 'إضافة للكمية';

  @override
  String invStockAdded(String name, String stock) {
    return 'أُضيفت الكمية إلى «$name». الكمية الآن $stock';
  }

  @override
  String get invStockForbidden => 'تعديل المخزون للمالك أو المدير.';

  @override
  String invOpeningStock(String unit) {
    return 'الكمية الموجودة الآن ($unit)';
  }

  @override
  String get invNetworkUncertain =>
      'انقطع الاتصال قبل أن يصل رد الخادم، فقد يكون الحفظ تمّ. بياناتك باقية؛ اضغط «إعادة المحاولة» وسنتحقق دون تكرار الصنف.';

  @override
  String get invFromCatalog =>
      'معروف في حسبة: الاسم والوحدة جاهزان. أكمل أسعار متجرك والكمية.';

  @override
  String get packWord => 'كرتونة';

  @override
  String unitChipPack(int size) {
    return 'كرتونة ×$size';
  }

  @override
  String packPer(int size) {
    return 'كرتونة ($size قطعة)';
  }

  @override
  String packEquals(String pieces) {
    return '= $pieces قطعة';
  }

  @override
  String addPackLine(int size, String price) {
    return '+ كرتونة ($size قطعة) بـ $price';
  }

  @override
  String get packToggle => 'يُباع بالكرتونة أيضاً (جملة)';

  @override
  String get packToggleSub => 'المخزون يبقى بالقطعة؛ بيع كرتونة يخصم كل قطعها.';

  @override
  String get packSizeLabel => 'عدد القطع في الكرتونة';

  @override
  String get packPriceLabel => 'سعر الكرتونة كاملة';

  @override
  String get packSizeInvalid => 'عدد صحيح من 2 إلى 10000.';

  @override
  String get packPriceNotAbovePiece =>
      'سعر الكرتونة يجب أن يكون أعلى من سعر القطعة. هل أدخلت سعر القطعة هنا؟';

  @override
  String packPerPiece(String price) {
    return 'القطعة داخل الكرتونة بـ $price.';
  }

  @override
  String packPerPieceVs(String pack, String piece) {
    return 'القطعة داخل الكرتونة بـ $pack مقابل $piece بالمفرد.';
  }

  @override
  String get invQtyPack => 'أدخل عدداً صحيحاً من الكراتين أكبر من صفر.';

  @override
  String get formPriceHelpPiece => 'ما يدفعه الزبون مقابل قطعة واحدة.';

  @override
  String get formPriceHelpKg => 'ما يدفعه الزبون مقابل كيلو واحد.';

  @override
  String get formCostHelp => 'ما تدفعه للمورّد، لا يراه الزبون';

  @override
  String get formMinHelp => 'عند هذا العدد أو أقل يظهر في «منخفض»';

  @override
  String get formRequiredA11y => 'مطلوب';

  @override
  String get formFixErrors => 'راجع الحقول المعلَّمة باللون الأحمر.';

  @override
  String get subscriptionHowTo =>
      'يدير صاحب المتجر اشتراك المتجر. عند تفعيل الاشتراك اضغط «تحقق من جديد» لتعود إلى متجرك.';

  @override
  String get subscriptionDetails => 'اذكر هذه البيانات عند التواصل:';

  @override
  String subscriptionStoreLine(String store) {
    return 'المتجر: $store';
  }

  @override
  String subscriptionPhoneLine(String phone) {
    return 'الجوال: $phone';
  }

  @override
  String get subscriptionCopy => 'نسخ البيانات';

  @override
  String get subscriptionCopied => 'نُسخت البيانات.';

  @override
  String get discardTitle => 'تجاهل ما كتبته؟';

  @override
  String get discardBody =>
      'لم يُحفظ هذا الصنف بعد. إذا خرجت الآن ستضيع البيانات التي أدخلتها.';

  @override
  String get discardKeep => 'متابعة الإدخال';

  @override
  String get discardConfirm => 'تجاهل وخروج';

  @override
  String get saleDetailError =>
      'تعذّر تحميل الفاتورة. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String saleReturnedNote(String amount) {
    return 'أُرجعت بضاعة من هذه الفاتورة بقيمة $amount.';
  }

  @override
  String get moreSectionStore => 'المحل';

  @override
  String get moreStaff => 'الموظفون';

  @override
  String get moreStaffSub => 'دعوة موظف، تغيير الدور، الإيقاف';

  @override
  String get moreStoreInfo => 'بيانات المحل';

  @override
  String get moreStoreInfoSub => 'الاسم والهاتف والعنوان على الإيصال';

  @override
  String get moreSectionStock => 'المخزن والكميات';

  @override
  String get moreLowStock => 'بضاعة قرّبت تخلص';

  @override
  String get moreLowStockSub => 'عند الحد الأدنى أو أقل';

  @override
  String get moreNegative => 'مخزون سالب للمراجعة';

  @override
  String get moreNegativeSub => 'بيعت بأكثر من الكمية المسجّلة';

  @override
  String get moreSectionSales => 'المبيعات';

  @override
  String get moreSalesHistory => 'المبيعات';

  @override
  String get moreSalesHistorySub => 'كل الفواتير، وفتح أي فاتورة كاملة';

  @override
  String get moreSectionSettings => 'الإعدادات';

  @override
  String get morePassword => 'تغيير كلمة المرور';

  @override
  String get morePasswordSub => 'ويُسجَّل الخروج من الأجهزة الأخرى';

  @override
  String get moreSubscription => 'الاشتراك';

  @override
  String moreSubTrialUntil(String date) {
    return 'تجربة مجانية حتى $date';
  }

  @override
  String moreSubActiveUntil(String date) {
    return 'مفعّل حتى $date';
  }

  @override
  String get moreSubActive => 'مفعّل';

  @override
  String get moreSubContact => 'تواصل مع إدارة حسبة عبر واتساب';

  @override
  String moreSubWhatsappText(String store) {
    return 'مرحباً، بخصوص اشتراك متجر «$store» على حسبة.';
  }

  @override
  String get staffTitle => 'الموظفون';

  @override
  String get staffInvite => 'دعوة موظف';

  @override
  String get staffEmpty => 'لا موظفين بعد. ادعُ أول موظف برابط يفتحه من جواله.';

  @override
  String get staffYou => 'أنت';

  @override
  String get staffInactive => 'موقوف';

  @override
  String get staffMakeManager => 'جعله مديراً';

  @override
  String get staffMakeEmployee => 'جعله موظفاً';

  @override
  String get staffDeactivate => 'إيقاف الموظف';

  @override
  String staffDeactivateTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String get staffDeactivateBody =>
      'يُسجَّل خروجه من كل الأجهزة فوراً ولن يستطيع الدخول. فواتيره ودفعاته تبقى باسمه في السجل.';

  @override
  String get staffRolesNote =>
      'المدير: كل شيء عدا الموظفين وبيانات المحل. الموظف: البيع والزبائن وتسجيل الدفعات، بلا مرتجع أو إلغاء فاتورة أو تعديل مخزون أو تجاوز حد الدين.';

  @override
  String get staffLoadError =>
      'تعذّر تحميل الموظفين. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get staffActionError =>
      'تعذّر تنفيذ الإجراء. تحقق من الاتصال ثم حاول مرة أخرى.';

  @override
  String get staffOwnerOnly => 'إدارة الموظفين للمالك فقط.';

  @override
  String staffRoleChanged(String name, String role) {
    return 'أصبح $name $role.';
  }

  @override
  String staffDeactivated(String name) {
    return 'أُوقف $name.';
  }

  @override
  String get inviteRole => 'الدور';

  @override
  String get inviteValid => 'صلاحية الرابط';

  @override
  String get invite24h => '24 ساعة';

  @override
  String get invite3d => '3 أيام';

  @override
  String get invite7d => '7 أيام';

  @override
  String get inviteCreate => 'إنشاء رابط الدعوة';

  @override
  String get inviteCreating => 'جارٍ الإنشاء…';

  @override
  String get inviteReady =>
      'الدعوة جاهزة. أرسل الرابط إلى الموظف؛ يظهر هنا مرة واحدة فقط.';

  @override
  String inviteExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get inviteHowTo =>
      'يفتح الموظف الرابط، يكتب اسمه وبريده وكلمة مرور، ثم يدخل من تطبيق حسبة.';

  @override
  String get inviteCopy => 'نسخ الرابط';

  @override
  String get inviteCopied => 'نُسخ الرابط.';

  @override
  String get inviteWhatsapp => 'إرسال عبر واتساب';

  @override
  String inviteWhatsappText(String store, String role, String link) {
    return 'دعوة للانضمام إلى متجر «$store» على حسبة كـ$role. افتح الرابط وأنشئ حسابك:\n$link';
  }

  @override
  String get inviteWhatsappFailed =>
      'تعذّر فتح واتساب. انسخ الرابط وأرسله بأي طريقة.';

  @override
  String get inviteDone => 'تم';

  @override
  String get storeTitle => 'بيانات المحل';

  @override
  String get storeName => 'اسم المحل';

  @override
  String get storePhone => 'هاتف المحل';

  @override
  String get storePhoneHint => 'يظهر على الإيصال، مثل 0599123456';

  @override
  String get storeAddress => 'العنوان';

  @override
  String get storeArea => 'المنطقة أو المدينة';

  @override
  String get storeReceiptNote => 'تظهر هذه البيانات أعلى كل إيصال.';

  @override
  String get storeSave => 'حفظ التغييرات';

  @override
  String get storeSaved => 'حُفظت بيانات المحل.';

  @override
  String get storeOwnerOnly => 'تعديل بيانات المحل للمالك فقط.';

  @override
  String get storeLoadError =>
      'تعذّر تحميل بيانات المحل. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get pwTitle => 'تغيير كلمة المرور';

  @override
  String get pwCurrent => 'كلمة المرور الحالية';

  @override
  String get pwNew => 'كلمة المرور الجديدة';

  @override
  String get pwConfirm => 'تأكيد كلمة المرور الجديدة';

  @override
  String get pwHelp => '8 أحرف على الأقل، والأجهزة الأخرى تُسجَّل خارجاً';

  @override
  String get pwSave => 'تغيير كلمة المرور';

  @override
  String get pwDone => 'تم تغيير كلمة المرور، وسُجّل الخروج من الأجهزة الأخرى.';

  @override
  String get pwCurrentRequired => 'اكتب كلمة المرور الحالية.';

  @override
  String get pwShort => 'كلمة المرور 8 أحرف على الأقل.';

  @override
  String get pwMismatch => 'تأكيد كلمة المرور لا يطابقها.';

  @override
  String get salesTitle => 'المبيعات';

  @override
  String get salesToday => 'اليوم';

  @override
  String get sales7 => 'آخر 7 أيام';

  @override
  String get sales30 => 'آخر 30 يوماً';

  @override
  String get salesAll => 'الكل';

  @override
  String get salesEmpty => 'لا مبيعات في هذه الفترة.';

  @override
  String get salesLoadError =>
      'تعذّر تحميل المبيعات. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get salesMore => 'عرض المزيد';

  @override
  String get salesMoreError => 'تعذّر تحميل المزيد. اضغط للمحاولة مرة أخرى.';

  @override
  String get salesWalkIn => 'بلا زبون';

  @override
  String salesItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      many: '$count صنفاً',
      few: '$count أصناف',
      two: 'صنفان',
      one: 'صنف واحد',
    );
    return '$_temp0';
  }

  @override
  String get saleStatusPaid => 'مدفوعة';

  @override
  String get saleStatusCredit => 'دين';

  @override
  String get saleStatusPartial => 'دفع جزئي';

  @override
  String get prodDetailError =>
      'تعذّر تحميل الصنف. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get prodStockNowLabel => 'الكمية الموجودة الآن';

  @override
  String prodMinimumLabel(String qty) {
    return 'تنبيه عند $qty';
  }

  @override
  String prodCostLabel(String price) {
    return 'التكلفة $price';
  }

  @override
  String prodPackLabel(int size, String price) {
    return 'كرتونة $size قطعة بـ $price';
  }

  @override
  String get prodEdit => 'تعديل الصنف';

  @override
  String get prodAdjust => 'جرد أو تعديل الكمية';

  @override
  String get prodMovements => 'حركات البضاعة';

  @override
  String get prodNoMovements => 'لا حركات بعد.';

  @override
  String get prodDeactivate => 'إيقاف الصنف';

  @override
  String prodDeactivateTitle(String name) {
    return 'إيقاف «$name»؟';
  }

  @override
  String get prodDeactivateBody =>
      'لن يظهر في البيع ولا في قائمة المخزن. حركاته وفواتيره السابقة تبقى في السجل، وتستطيع إعادته متى شئت من «موقوفة».';

  @override
  String prodDeactivated(String name) {
    return 'أُوقف «$name».';
  }

  @override
  String get prodInactiveNote =>
      'هذا الصنف موقوف: لا يُباع ولا يظهر في القائمة.';

  @override
  String get prodFilterInactive => 'موقوفة';

  @override
  String get prodReactivate => 'إعادة تفعيل الصنف';

  @override
  String get prodReactivated => 'رجع الصنف إلى البيع والقائمة كما كان.';

  @override
  String get invOpenProduct => 'تعديل السعر والتفاصيل';

  @override
  String get prodSaved => 'حُفظت التعديلات.';

  @override
  String get prodViewOnly => 'تعديل البضاعة والكمية للمالك أو المدير.';

  @override
  String get moveOpening => 'رصيد افتتاحي';

  @override
  String get moveSale => 'بيع';

  @override
  String get moveVoid => 'إلغاء فاتورة';

  @override
  String get moveReturn => 'مرتجع';

  @override
  String get moveIn => 'تعديل: زيادة';

  @override
  String get moveOut => 'تعديل: خصم';

  @override
  String moveAfter(String qty) {
    return 'بعدها $qty';
  }

  @override
  String adjTitle(String name) {
    return 'تعديل كمية «$name»';
  }

  @override
  String get adjCount => 'جرد الرف';

  @override
  String get adjDelta => 'إضافة أو خصم';

  @override
  String get adjCartons => 'استلام كراتين';

  @override
  String adjCountLabel(String unit) {
    return 'كم يوجد الآن فعلياً؟ ($unit)';
  }

  @override
  String adjDeltaLabel(String unit) {
    return 'الكمية ($unit)، بإشارة سالبة للخصم';
  }

  @override
  String adjCartonsLabel(int size) {
    return 'عدد الكراتين المستلمة ($size قطعة لكل كرتونة)';
  }

  @override
  String get adjReason => 'السبب';

  @override
  String get adjReasonCount => 'جرد الرف';

  @override
  String get adjReasonDamaged => 'تالف أو منتهي الصلاحية';

  @override
  String get adjReasonReceived => 'استلام بضاعة';

  @override
  String get adjReasonFix => 'تصحيح خطأ إدخال';

  @override
  String adjPreview(String from, String to) {
    return 'المسجّل $from ← بعد التعديل $to';
  }

  @override
  String get adjNoChange => 'العدد مطابق للمسجّل؛ لا شيء لتعديله.';

  @override
  String get adjNegative => 'المخزون لا يصبح سالباً بالتعديل.';

  @override
  String get adjInvalidPiece => 'عدد صحيح للصنف بالقطعة.';

  @override
  String get adjInvalidKg => 'حتى 3 خانات عشرية.';

  @override
  String get adjSave => 'حفظ التعديل';

  @override
  String adjDone(String stock) {
    return 'تعدّلت الكمية. صارت $stock';
  }

  @override
  String get lowTitle => 'بضاعة قرّبت تخلص';

  @override
  String get lowEmpty => 'كل البضاعة فوق حد التنبيه.';

  @override
  String lowRow(String stock, String min) {
    return 'الكمية $stock · التنبيه عند $min';
  }

  @override
  String get negTitle => 'مخزون سالب للمراجعة';

  @override
  String get negEmpty => 'لا أصناف بمخزون سالب.';

  @override
  String get negHelp =>
      'بيعت هذه البضاعة بأكثر مما هو مسجّل. عُدّ الرف ثم صحّح المخزون من صفحة الصنف.';

  @override
  String negSale(int id, String qty) {
    return 'فاتورة #$id · $qty';
  }

  @override
  String get listLoadError => 'تعذّر التحميل. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get legacyAction => 'تسجيل دين قديم';

  @override
  String get custFilterAll => 'الكل';

  @override
  String get custFilterOwing => 'عليهم دين';

  @override
  String get custFilterOverdue => 'متأخرين';

  @override
  String get custFilterNone => 'لا أحد هنا الآن.';

  @override
  String get legacyActionSub =>
      'دين على زبون من قبل ما تستعمل حسبة، من دفترك القديم';

  @override
  String get legacyTitle => 'تسجيل دين قديم';

  @override
  String get legacyIntro =>
      'بيتسجّل كدين على الزبون بس: ما بينحسب بيع، وما بينقص من البضاعة، وما بيدخل الصندوق.';

  @override
  String get legacyCustomer => 'الزبون';

  @override
  String get legacyPickCustomer => 'اختر الزبون';

  @override
  String get legacyChange => 'تغيير';

  @override
  String get legacyAmount => 'المبلغ اللي عليه';

  @override
  String get legacyAmountHint => 'مثلاً 150';

  @override
  String get legacyAmountInvalid =>
      'اكتب مبلغ صحيح أكبر من صفر، وبحد أقصى رقمين بعد الفاصلة.';

  @override
  String get legacyAmountTooBig => 'المبلغ أكبر من المسموح.';

  @override
  String get legacyPartlyPaid =>
      'إذا الزبون دفع جزء منه قبل، اكتب الباقي عليه بس.';

  @override
  String get legacyOrigin => 'تاريخ الدين';

  @override
  String get legacyOriginNone => 'مش محدد';

  @override
  String get legacyDue => 'موعد السداد (اختياري)';

  @override
  String get legacyDueNone => 'بدون موعد';

  @override
  String get legacyNote => 'ملاحظة (اختياري)';

  @override
  String get legacyNoteHint => 'مثلاً: من دفتر الديون القديم';

  @override
  String get legacyClear => 'مسح';

  @override
  String get legacySave => 'تسجيل الدين';

  @override
  String get legacySaving => 'جارٍ التسجيل…';

  @override
  String get legacyRetry => 'أعد المحاولة';

  @override
  String get legacyUncertain =>
      'انقطع الاتصال قبل ما يوصل رد الخادم، ويمكن يكون الدين تسجّل. اضغط «أعد المحاولة» وما رح يتسجّل مرتين.';

  @override
  String get legacyConfirmTitle => 'تأكيد الدين القديم';

  @override
  String legacyConfirmBody(String name, String amount) {
    return 'رح يتسجّل على $name دين قديم بقيمة $amount. بتقدر تعدّله أو تحذفه لاحقاً من لوحة الويب.';
  }

  @override
  String get legacyConfirmOk => 'نعم، سجّل';

  @override
  String get legacyBack => 'رجوع';

  @override
  String get legacyDone => 'تسجّل الدين القديم';

  @override
  String legacyDoneBody(String name, String amount) {
    return 'صار على $name دين قديم بقيمة $amount.';
  }

  @override
  String get legacyDoneButton => 'تمام';

  @override
  String get legacyForbidden => 'تسجيل الديون القديمة للمالك أو المدير.';

  @override
  String legacySince(String date) {
    return 'من $date';
  }

  @override
  String get offlineSavedBanner =>
      'لا يوجد اتصال — البيع والدفعات تُحفظ على الهاتف وتُرسل عند عودة الإنترنت';

  @override
  String offlineSavedBannerCount(int count) {
    return 'لا يوجد اتصال — $count عملية محفوظة على الهاتف بانتظار الإرسال';
  }

  @override
  String get syncSynced => 'متزامن';

  @override
  String get syncSyncing => 'جارٍ المزامنة…';

  @override
  String syncPending(int count) {
    return 'بانتظار المزامنة ($count)';
  }

  @override
  String syncOfflinePending(int count) {
    return 'غير متصل · $count';
  }

  @override
  String syncNeedsReview(int count) {
    return 'يحتاج مراجعة ($count)';
  }

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncTitle => 'المزامنة';

  @override
  String syncOfflineTitle(int count) {
    return 'لا يوجد اتصال · $count عملية بانتظار الإرسال';
  }

  @override
  String get syncAllSent => 'كل العمليات وصلت إلى الخادم';

  @override
  String syncStuck(int count) {
    return '$count عملية تعذّر إرسالها عدة مرات. تواصل مع الدعم إن استمر ذلك.';
  }

  @override
  String syncHeldTitle(int count) {
    return 'أوقفها الخادم للمراجعة ($count)';
  }

  @override
  String get syncHeldHelp =>
      'لم تُحذف. يراجعها المالك أو المدير من موقع حسبة على الويب.';

  @override
  String get syncHeldPayment => 'الدفعة أكبر من رصيد العميل الآن على الخادم.';

  @override
  String get syncHeldClock =>
      'وقت العملية خارج المدة المسموحة. راجع ساعة الهاتف.';

  @override
  String get syncPendingTitle => 'بانتظار الإرسال';

  @override
  String get syncNothingPending => 'لا شيء بانتظار الإرسال.';

  @override
  String get syncItemSale => 'بيع';

  @override
  String get syncItemCreditSale => 'بيع بالدين';

  @override
  String get syncItemPayment => 'دفعة';

  @override
  String get syncItemPurchase => 'بضاعة من مورد';

  @override
  String syncItemStuck(int count) {
    return 'تعذّر الإرسال $count مرة';
  }

  @override
  String queueWarnBody(int count, int limit) {
    return '$count عملية بانتظار المزامنة من أصل $limit. اتصل بالإنترنت وزامن الآن.';
  }

  @override
  String get queueFullTitle =>
      'امتلأت قائمة الانتظار — لا يمكن حفظ بيع أو دفعة جديدة دون اتصال';

  @override
  String get queueFullBody =>
      'على الهاتف 1000 عملية لم تُرسل بعد. اتصل بالإنترنت لإرسالها، ثم تابع. البحث والعرض يعملان.';

  @override
  String get receiptPendingNote =>
      'محفوظ على الهاتف بانتظار الإرسال. يُرسل تلقائيًا عند عودة الإنترنت.';

  @override
  String get receiptLocalRef => 'رقم مؤقت';

  @override
  String payPendingNote(String ref) {
    return 'محفوظة على الهاتف ($ref) وتُرسل عند عودة الإنترنت.';
  }

  @override
  String logoutPendingTitle(int count) {
    return '$count عملية لم تُرسل بعد';
  }

  @override
  String get logoutPendingBody =>
      'لا يمكن تسجيل الخروج قبل إرسالها، حتى لا تضيع ولا تُنسب لحساب آخر.';

  @override
  String get formByCarton => 'بالكرتونة';

  @override
  String get cartonsLabel => 'عدد الكراتين عندك';

  @override
  String get cartonsHint => 'كم كرتونة على الرف';

  @override
  String get looseLabel => 'قطع زيادة';

  @override
  String get looseHint => 'من كرتونة مفتوحة';

  @override
  String get cartonPriceLabel => 'سعر الكرتونة (جملة)';

  @override
  String get piecePriceLabel => 'سعر القطعة الواحدة';

  @override
  String cartonTotal(int total) {
    return 'المجموع: $total قطعة';
  }

  @override
  String get cartonsInvalid => 'أدخل عدداً صحيحاً، 0 أو أكثر.';

  @override
  String looseTooMany(int size) {
    return 'القطع الزيادة أقل من $size؛ وإلا فهي كرتونة كاملة.';
  }

  @override
  String get prodColName => 'المنتج';

  @override
  String get prodColCartons => 'الكراتين';

  @override
  String get prodColPieces => 'عدد القطع';

  @override
  String get prodColPrice => 'سعر القطعة';

  @override
  String cartonsCell(int count) {
    return '$count كرتونة';
  }

  @override
  String cartonsCellLoose(int count, int pieces) {
    return '$count كرتونة + $pieces قطعة';
  }

  @override
  String get loginPhoneLabel => 'رقم الجوال';

  @override
  String get phLoginPhone => 'مثل 0599123456';

  @override
  String get loginForgot => 'نسيت كلمة المرور؟';

  @override
  String get ownerPhoneLabel => 'رقم جوالك (تسجّل الدخول به)';

  @override
  String get otpTitle => 'رمز التأكيد';

  @override
  String otpSentTo(String phone) {
    return 'أرسلنا رمزاً من 6 أرقام برسالة إلى $phone.';
  }

  @override
  String get otpCodeLabel => 'الرمز';

  @override
  String get phOtpCode => '6 أرقام';

  @override
  String get otpCodeInvalid => 'الرمز 6 أرقام.';

  @override
  String get otpResend => 'أرسل رمزاً جديداً';

  @override
  String otpResendIn(int seconds) {
    return 'رمز جديد بعد $seconds ث';
  }

  @override
  String get otpChangeNumber => 'تعديل الرقم';

  @override
  String get otpSend => 'أرسل الرمز';

  @override
  String get otpDailyLimit =>
      'توقّفت رسائل الرمز لليوم. حاول غداً أو تواصل مع الدعم.';

  @override
  String get otpSendFailed => 'تعذّر إرسال الرسالة الآن. حاول بعد قليل.';

  @override
  String get otpUnavailable => 'رسائل الرمز غير متاحة الآن.';

  @override
  String get registerConfirmCode => 'تأكيد الرمز وإنشاء المتجر';

  @override
  String get resetTitle => 'استعادة كلمة المرور';

  @override
  String get resetHelper =>
      'اكتب رقم جوالك، ونرسل لك رمزاً برسالة لتختار كلمة مرور جديدة.';

  @override
  String get resetSave => 'حفظ كلمة المرور الجديدة';

  @override
  String get resetDone =>
      'تم تغيير كلمة المرور. سجّل الدخول برقم جوالك وكلمة المرور الجديدة.';

  @override
  String get morePhone => 'رقم الجوال للدخول';

  @override
  String get morePhoneAdd => 'أضف رقم جوالك لتدخل به';

  @override
  String get phoneTitle => 'رقم الجوال للدخول';

  @override
  String get phoneHelper => 'تسجّل الدخول بهذا الرقم وكلمة مرورك.';

  @override
  String get phoneNewLabel => 'رقم الجوال';

  @override
  String get phoneSave => 'حفظ الرقم';

  @override
  String get phoneDone => 'تم حفظ الرقم. سجّل الدخول به من الآن.';

  @override
  String get goodsTitle => 'فاتورة مشتريات';

  @override
  String get goodsStepItems => 'البضاعة';

  @override
  String get goodsStepSupplier => 'المورد';

  @override
  String get goodsScan => 'امسح باركود';

  @override
  String get goodsManual => 'أضف يدوي';

  @override
  String get goodsEmpty => 'امسح أول صنف';

  @override
  String get goodsNextSupplier => 'التالي: المورد';

  @override
  String get goodsItemEdit => 'الصنف';

  @override
  String get goodsScanned => 'تم المسح';

  @override
  String get goodsKindCarton => 'كرتونة';

  @override
  String get goodsKindWeight => 'وزن';

  @override
  String get goodsName => 'الاسم';

  @override
  String get goodsByCase => 'بتيجي بالطرد';

  @override
  String get goodsByCaseSub => 'طرد فيه كراتين، وكل كرتونة فيها قطع';

  @override
  String get goodsCases => 'الطرود';

  @override
  String get goodsCaseSize => 'كراتين بالطرد';

  @override
  String get goodsCartonsOutside => 'كراتين برا الطرد';

  @override
  String get goodsCaseSizeRequired => 'اكتب كم كرتونة في الطرد';

  @override
  String get goodsBuyCase => 'سعر الطرد';

  @override
  String goodsCasesValue(String cases, String cartons, String pieces) {
    return '$cases طرد، $cartons كرتونة، $pieces قطعة';
  }

  @override
  String purchaseCases(String count) {
    return '$count طرد';
  }

  @override
  String get goodsCartons => 'الكراتين';

  @override
  String get goodsPackSize => 'قطع بالكرتونة';

  @override
  String get goodsQuantity => 'الكمية';

  @override
  String get goodsKilos => 'الكمية (كغ)';

  @override
  String get goodsSellPiece => 'سعر بيع القطعة';

  @override
  String get goodsSellKilo => 'سعر بيع الكيلو';

  @override
  String get goodsAddToList => 'أضف للقائمة';

  @override
  String get goodsSaveLine => 'حفظ';

  @override
  String get goodsNumberRequired => 'اكتب رقم صحيح';

  @override
  String get goodsRemove => 'حذف';

  @override
  String get goodsSupplierName => 'اسم المورد';

  @override
  String get goodsSupplierRequired => 'اكتب اسم المورد';

  @override
  String get goodsBuyCarton => 'سعر الشراء';

  @override
  String get goodsBuyKilo => 'شراء الكيلو';

  @override
  String get goodsBuyRequired => 'مطلوب';

  @override
  String get goodsLineTotal => 'المجموع';

  @override
  String get goodsTotal => 'الإجمالي';

  @override
  String get goodsSave => 'سجّل البضاعة';

  @override
  String get goodsFinish => 'تم';

  @override
  String get goodsQueued =>
      'محفوظة على الجوال بدون إنترنت. الأصناف الجديدة جاهزة للبيع الآن، والفاتورة بتنبعت لحالها لما يرجع النت.';

  @override
  String get suppliersTitle => 'الموردين';

  @override
  String get suppliersSub => 'الفواتير والدفعات';

  @override
  String get suppliersEmpty => 'لسا ما في موردين';

  @override
  String get supplierOwed => 'عليك للمورد';

  @override
  String get supplierPay => 'سجّل دفعة';

  @override
  String get supplierPayTitle => 'دفعة للمورد';

  @override
  String get supplierOwes => 'عليك';

  @override
  String get supplierAmount => 'المبلغ';

  @override
  String get supplierStillOwed => 'بيضل عليك';

  @override
  String get supplierPaySave => 'سجّل الدفعة';

  @override
  String get supplierPayTooMuch => 'أكبر من المبلغ اللي عليك';

  @override
  String get coachSkip => 'تخطي';

  @override
  String get coachWelcomeBody =>
      'جرّب معنا: سجّل بضاعة، وبعدها بيع أول فاتورة.';

  @override
  String get coachProductsTitle => 'اضغط «المخزن»';

  @override
  String get coachProductsBody => 'هون بتسجل اللي جبته من المورد.';

  @override
  String get coachAddTitle => 'اضغط «+ بضاعة»';

  @override
  String get coachAddBody => 'من هون بتبدأ تسجيل البضاعة.';

  @override
  String get coachScanTitle => 'امسح أي صنف عندك';

  @override
  String get coachScanBody => 'جرّب هلأ، على علبة قدامك.';

  @override
  String get coachNextTitle => 'كمّل للمورد';

  @override
  String get coachNextBody => 'بعدها بتكتب سعر الشراء وسعر البيع.';

  @override
  String get coachSellTitle => 'اضغط «بيع»';

  @override
  String get coachSellBody => 'هون بتعمل فاتورة الزبون.';

  @override
  String get otpNoSmsTitle => 'ما وصلتك الرسالة؟';

  @override
  String get otpNoSmsBody => 'احكي معنا على واتساب ومنعطيك الرمز.';

  @override
  String get otpNoSmsAction => 'اطلب الرمز على واتساب';

  @override
  String goodsPieces(String count) {
    return '$count قطعة';
  }

  @override
  String goodsKilosValue(String kilos) {
    return '$kilos كغ';
  }

  @override
  String goodsCartonsValue(String cartons, String pieces) {
    return '$cartons كرتونة، $pieces قطعة';
  }

  @override
  String goodsPieceCost(String price) {
    return 'القطعة $price';
  }

  @override
  String otpWhatsappText(String phone) {
    return 'بدي رمز تفعيل حسبة لرقم $phone';
  }

  @override
  String get goodsInvoiceTitle => 'فاتورة مشتريات';

  @override
  String get goodsBarcode => 'الباركود';

  @override
  String get goodsBarcodeRequired => 'اكتب رقم الباركود';

  @override
  String get goodsSellCarton => 'سعر بيع الكرتونة';

  @override
  String get goodsCartonPriceLow => 'أعلى من سعر القطعة';

  @override
  String get supplierProducts => 'الأصناف';

  @override
  String get supplierInvoices => 'فواتير المورد';

  @override
  String get supplierPayments => 'الدفعات';

  @override
  String get supplierNoPayments => 'لسا ما في دفعات';

  @override
  String get supplierTime => 'الوقت';

  @override
  String get supplierPieces => 'القطع';

  @override
  String get supplierBy => 'سجّلها';

  @override
  String get supplierFinalPrice => 'السعر النهائي';

  @override
  String get supplierPaymentDetail => 'تفاصيل الدفعة';

  @override
  String get supplierMethod => 'طريقة الدفع';

  @override
  String get moreWeb => 'لوحة التحكم على الويب';

  @override
  String get moreWebSub => 'افتحها في المتصفح';

  @override
  String supplierInvoiceNumber(String number) {
    return 'فاتورة رقم $number';
  }

  @override
  String get printAction => 'طباعة';

  @override
  String get printPrinter => 'الطابعة';

  @override
  String get printPaper => 'عرض الورق';

  @override
  String get printPaper58 => '58 ملم';

  @override
  String get printPaper80 => '80 ملم';

  @override
  String get printNeedsPermission =>
      'اسمح للتطبيق باستخدام البلوتوث عشان يوصل للطابعة.';

  @override
  String get printBluetoothOff =>
      'البلوتوث مطفي. شغّله من إعدادات الجوال، وبعدها اضغط «إعادة المحاولة».';

  @override
  String get printNoPrinters =>
      'ما في طابعة مقترنة. شغّل الطابعة واقرنها من إعدادات البلوتوث في الجوال، وبعدها اضغط «إعادة المحاولة».';

  @override
  String get printRetry => 'إعادة المحاولة';

  @override
  String get printNow => 'اطبع';

  @override
  String get printing => 'جارٍ الطباعة…';

  @override
  String get printDone => 'انبعتت للطابعة.';

  @override
  String get printFailed =>
      'ما قدرنا نطبع. تأكد إن الطابعة شغالة وقريبة من الجوال، وجرّب مرة ثانية.';

  @override
  String get printOther => 'طابعة ثانية أو ملف PDF';

  @override
  String get docSale => 'فاتورة مبيعات';

  @override
  String get docSaleReturn => 'مرتجع مبيعات';

  @override
  String get docPurchase => 'فاتورة مشتريات';

  @override
  String get docPurchaseReturn => 'مرتجع مشتريات';

  @override
  String get docThanks => 'شكراً لتعاملكم معنا';

  @override
  String get docSupplier => 'المورد';

  @override
  String get docForInvoice => 'عن الفاتورة';

  @override
  String get docReturned => 'المرتجعات';

  @override
  String get docToDebt => 'يُخصم من الدين';

  @override
  String get docToCredit => 'يرجع لرصيد الزبون';

  @override
  String get docToBalance => 'يُخصم من حساب المورد';

  @override
  String get docRefunded => 'يُعاد للزبون نقداً';

  @override
  String get docRefundFromSupplier => 'يردّه المورد نقداً';

  @override
  String get docDamaged => 'تالفة';

  @override
  String get docOffShelf => 'خارج المخزن';

  @override
  String get retHelp => 'اكتب الكمية المرتجعة من كل صنف.';

  @override
  String get retQuantity => 'الكمية المرتجعة';

  @override
  String get retDamaged => 'تالفة، ما بترجع للمخزن';

  @override
  String get retOffShelf => 'مش موجودة بالمخزن، رجعت تالفة من زبون';

  @override
  String get retReason => 'سبب الإرجاع';

  @override
  String get retReasonDamaged => 'بضاعة تالفة';

  @override
  String get retReasonExpired => 'منتهية الصلاحية';

  @override
  String get retReasonWrong => 'صنف غلط';

  @override
  String get retReasonDispute => 'خلاف على البضاعة';

  @override
  String get retReasonRequired => 'اكتب سبب الإرجاع.';

  @override
  String get retChooseLine => 'اكتب كمية لصنف واحد على الأقل.';

  @override
  String get retValue => 'قيمة المرتجع';

  @override
  String get retConfirm => 'سجّل المرتجع';

  @override
  String get retDoneTitle => 'تم تسجيل المرتجع';

  @override
  String get retClose => 'تم';

  @override
  String get retAction => 'مرتجع';

  @override
  String get retToSupplier => 'إرجاع للمورد';

  @override
  String get returnsTitle => 'المرتجعات';

  @override
  String get returnsSub => 'من الزبائن وللموردين';

  @override
  String get returnsSales => 'من الزبائن';

  @override
  String get returnsPurchases => 'للموردين';

  @override
  String get returnsEmpty => 'لا مرتجعات في هذه الفترة.';

  @override
  String get returnsEmptySalesHow =>
      'لإرجاع بضاعة من زبون: افتح فاتورته من «المبيعات» واضغط «مرتجع».';

  @override
  String get returnsEmptyPurchasesHow =>
      'لإرجاع بضاعة للمورد: افتح فاتورته من «المشتريات» واضغط «إرجاع للمورد».';

  @override
  String get purchasesTitle => 'المشتريات';

  @override
  String get purchasesSub => 'فواتير الموردين';

  @override
  String get purchasesEmpty => 'لا مشتريات في هذه الفترة.';

  @override
  String get purchasesAdd => '+ فاتورة';

  @override
  String get homePurchasesToday => 'مشتريات اليوم';

  @override
  String get homeReturnsToday => 'مرتجعات اليوم';

  @override
  String salesNetOfReturns(String returns, String gross) {
    return 'بعد خصم مرتجعات $returns من $gross';
  }

  @override
  String get collectionsAtSale => 'عند البيع';

  @override
  String get collectionsRepayments => 'سداد ديون';

  @override
  String get collectionsRefunded => 'مرتجع نقداً للزبائن';

  @override
  String get collectionsNet => 'الصافي في الصندوق';

  @override
  String get collectionsEmpty => 'ما في سداد ديون اليوم.';

  @override
  String get debtorsEmpty => 'ما في ديون مفتوحة.';

  @override
  String get movePurchase => 'مشتريات';

  @override
  String get movePurchaseReturn => 'مرتجع مشتريات';

  @override
  String get moreSectionPurchases => 'المشتريات والموردين';

  @override
  String printTitle(String title, String number) {
    return 'طباعة $title $number';
  }

  @override
  String docReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String retTitleSale(String id) {
    return 'مرتجع من الفاتورة #$id';
  }

  @override
  String retTitlePurchase(String id) {
    return 'إرجاع من الفاتورة #$id';
  }

  @override
  String retAvailable(String quantity) {
    return 'المتاح للإرجاع: $quantity';
  }

  @override
  String retTooMuch(String max) {
    return 'الحد الأقصى $max';
  }

  @override
  String purchaseReturned(String amount) {
    return 'مرتجع $amount';
  }

  @override
  String purchasePieces(String quantity) {
    return '$quantity قطعة';
  }

  @override
  String purchaseLineReturned(String quantity) {
    return 'أُرجع منها $quantity';
  }

  @override
  String homeOwedSuppliers(String amount) {
    return 'للموردين $amount';
  }

  @override
  String homeReturnsCount(int count) {
    return '$count مرتجع';
  }

  @override
  String debtorsOpen(int count) {
    return 'ديون مفتوحة: $count';
  }

  @override
  String get subtotalWord => 'المجموع';

  @override
  String get discountWord => 'الخصم';

  @override
  String get addDiscount => 'خصم على الفاتورة';

  @override
  String get removeDiscount => 'بدون خصم';

  @override
  String get discountLabel => 'مبلغ الخصم';

  @override
  String get phDiscount => 'مثلاً 1';

  @override
  String discountMakeIt(String amount) {
    return 'اجعلها $amount';
  }

  @override
  String discountHint(String subtotal, String total) {
    return 'المجموع $subtotal · بعد الخصم $total';
  }

  @override
  String get discountErrorInvalid => 'اكتب مبلغ الخصم بالأرقام، مثل 1 أو 0.50.';

  @override
  String get discountErrorTooBig => 'الخصم لازم يكون أقل من مجموع الفاتورة.';

  @override
  String get invItem => 'الصنف';

  @override
  String get invQty => 'الكمية';

  @override
  String get invPrice => 'السعر';

  @override
  String get invAmount => 'المبلغ';

  @override
  String get invPayment => 'طريقة الدفع';

  @override
  String invItemsCount(int count) {
    return 'عدد الأصناف: $count';
  }

  @override
  String get goodsLoose => 'قطع زيادة (كرتونة مفتوحة)';

  @override
  String get goodsLooseTooMany =>
      'هذا العدد كرتونة أو أكثر؛ زِد عدد الكراتين بدلاً منه.';

  @override
  String goodsCartonsLooseValue(String cartons, String loose, String pieces) {
    return '$cartons كرتونة + $loose قطعة، $pieces قطعة';
  }

  @override
  String purchaseCartonsLoose(String cartons, String loose) {
    return '$cartons كرتونة + $loose قطعة';
  }

  @override
  String get goodsLooseFact => 'قطع زيادة';

  @override
  String get priceOfPiece => 'سعر القطعة';

  @override
  String get priceOfPack => 'سعر الكرتونة';

  @override
  String get priceOfKg => 'سعر الكيلو';

  @override
  String priceDecrease(String name) {
    return 'رخّص سعر $name';
  }

  @override
  String priceIncrease(String name) {
    return 'غلّي سعر $name';
  }

  @override
  String priceType(String name) {
    return 'اكتب سعر $name';
  }

  @override
  String priceEditedNote(String price) {
    return 'سعر معدّل · الأصلي $price';
  }

  @override
  String get priceRestore => 'رجّع الأصلي';

  @override
  String priceBelowCost(String cost) {
    return 'أقل من سعر الشراء ($cost)';
  }

  @override
  String priceSheetTitle(String name) {
    return 'سعر $name';
  }

  @override
  String priceSheetOriginal(String price) {
    return 'السعر الأصلي $price';
  }

  @override
  String priceSheetCost(String cost) {
    return 'الشراء $cost';
  }

  @override
  String get priceSheetField => 'السعر لهذه البيعة';

  @override
  String priceSheetNote(String price) {
    return 'التعديل لهذه البيعة فقط. سعر المنتج في المخزن يبقى $price، والسعر الجديد يظهر على الفاتورة.';
  }

  @override
  String priceSheetConfirm(String price) {
    return 'اعتمد $price';
  }

  @override
  String get priceErrorZero => 'السعر يجب أن يكون أكبر من صفر.';

  @override
  String get stockValueTitle => 'قيمة البضاعة في المخزن';

  @override
  String get stockValueAtCost => 'بسعر الشراء';

  @override
  String get stockValueAtSelling => 'لو بيعت كلها بسعر البيع';

  @override
  String stockValueMissingCost(String count) {
    return 'أصناف بلا سعر شراء: $count — غير محسوبة';
  }

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get moreDeleteAccountSub => 'حذف حسابك أو إغلاق المتجر نهائياً';

  @override
  String get morePrivacy => 'سياسة الخصوصية';

  @override
  String get morePrivacySub => 'كيف تُجمع بياناتك وتُحفظ';

  @override
  String get deleteAccountStaffBody =>
      'يُحذف اسمك ورقم جوالك وكلمة مرورك ويُسجَّل خروجك من كل الأجهزة. تبقى عمليات المتجر التي سجّلتها (مبيعات، دفعات) لأنها من سجلات المتجر، باسم «حساب محذوف». لا يمكن التراجع.';

  @override
  String deleteAccountOwnerBody(String store, int days) {
    return 'حسابك هو حساب صاحب متجر «$store». حذفه يغلق المتجر: يُسجَّل خروج كل الموظفين فوراً، ثم يُحذف المتجر وكل بياناته (الأصناف، الزبائن، المبيعات، الديون، الموردون) بعد $days يوماً. يمكنك الإلغاء قبل ذلك من موقع حسبة.';
  }

  @override
  String deleteAccountStoreLabel(String store) {
    return 'اكتب اسم المتجر «$store» للتأكيد';
  }

  @override
  String get deleteAccountPasswordRequired => 'اكتب كلمة المرور لتأكيد الحذف.';

  @override
  String get deleteAccountStoreRequired => 'اكتب اسم المتجر لتأكيد الحذف.';

  @override
  String get deleteAccountPending =>
      'في الجوال مبيعات أو دفعات لم تُرسل بعد. أرسلها من «المزامنة» أولاً، ثم احذف الحساب.';

  @override
  String get deleteAccountStaffConfirm => 'حذف حسابي نهائياً';

  @override
  String get deleteAccountOwnerConfirm => 'إغلاق المتجر وحذفه';

  @override
  String get deleteAccountDoneTitle => 'تم استلام طلب الحذف';

  @override
  String get deleteAccountDone => 'حُذف حسابك وسُجّل خروجك.';

  @override
  String deleteAccountScheduled(String date) {
    return 'سيُحذف المتجر وكل بياناته في $date. سُجّل خروج الجميع، ويمكنك الإلغاء قبل ذلك من موقع حسبة.';
  }

  @override
  String get deleteAccountAlreadyScheduled =>
      'طلبت حذف هذا المتجر من قبل. يمكنك الإلغاء من موقع حسبة قبل الموعد.';

  @override
  String get deleteAccountOk => 'حسناً';

  @override
  String get cancelReturnAction => 'إلغاء المرتجع';

  @override
  String cancelReturnTitle(int id) {
    return 'إلغاء المرتجع على الفاتورة #$id';
  }

  @override
  String get cancelReturnEffectsTitle => 'ما الذي يحدث عند الإلغاء:';

  @override
  String get cancelSaleReturnStock =>
      'تخرج الأصناف المرتجعة من المخزون مرة أخرى.';

  @override
  String cancelSaleReturnDebt(String amount, String name) {
    return 'يعود $amount على دين $name.';
  }

  @override
  String cancelSaleReturnCredit(String amount, String name) {
    return 'يُسحب $amount من رصيد $name، وإن لم يكفِ عاد على دينه.';
  }

  @override
  String cancelSaleReturnRefund(String amount) {
    return 'رُدّ للزبون $amount نقداً: استرجعه منه.';
  }

  @override
  String get cancelPurchaseReturnStock => 'تعود الأصناف إلى المخزون.';

  @override
  String cancelPurchaseReturnBalance(String amount, String name) {
    return 'يعود $amount إلى رصيد $name.';
  }

  @override
  String cancelPurchaseReturnRefund(String amount) {
    return 'ردّ المورد $amount: أعده إليه.';
  }

  @override
  String get cancelReturnKept => 'يبقى المرتجع في السجل بحالة «ملغى» مع السبب.';

  @override
  String get cancelReasonLabel => 'سبب الإلغاء';

  @override
  String get cancelReasonRequired => 'اكتب سبب الإلغاء — يُحفظ في سجل التدقيق';

  @override
  String get cancelForbidden => 'الإلغاء للمالك أو المدير فقط.';

  @override
  String get cancelNetwork => 'تعذّر الاتصال — لم يُلغَ شيء. أعد المحاولة.';

  @override
  String get cancelDone => 'تم إلغاء المرتجع.';

  @override
  String get returnVoidedBadge => 'ملغى';

  @override
  String returnVoidedNote(String reason) {
    return 'أُلغي هذا المرتجع: $reason';
  }

  @override
  String get productDelete => 'حذف الصنف نهائياً';

  @override
  String productDeleteTitle(String name) {
    return 'حذف «$name» نهائياً؟';
  }

  @override
  String get productDeleteBody =>
      'هذا الصنف لم يُبع ولم يُشترَ ولم تُعدَّل كميته، فيُحذف كأنه لم يُضَف. لا يمكن التراجع عن الحذف. لإخفائه فقط استخدم «إيقاف».';

  @override
  String get productDeleted => 'حُذف الصنف.';

  @override
  String get moveReturnVoid => 'إلغاء مرتجع';

  @override
  String get movePurchaseVoid => 'إلغاء فاتورة مورد';

  @override
  String get movePurchaseReturnVoid => 'إلغاء مرتجع مشتريات';

  @override
  String get moveAdjustmentReversal => 'تراجع عن تعديل';

  @override
  String stockOutTitle(String name) {
    return 'نفد مخزون $name';
  }

  @override
  String stockOutLeft(String quantity) {
    return 'المتوفر $quantity فقط — لا يُباع أكثر من المخزون.';
  }

  @override
  String get stockOutEmpty =>
      'لا يُباع بالسالب. إذا عندك منه على الرف، اجرده الآن وكمّل البيع.';

  @override
  String get stockOutEmployee =>
      'لا يُباع بالسالب. اطلب من المالك أو المدير جرده.';

  @override
  String get stockCountAction => 'جرد';

  @override
  String get quickAddTitle => 'صنف جديد — أضِفه وبِعه';

  @override
  String get quickAddBody =>
      'هذا الباركود غير مسجَّل. اكتب اسمه وسعره وكم عندك منه على الرف: يُضاف للمخزون ولفاتورة الزبون مباشرة.';

  @override
  String get quickAddShelf => 'الموجود على الرف';

  @override
  String get quickAddShelfInvalid => 'اكتب كمية أكبر من صفر حتى تبيعه';

  @override
  String get quickAddSave => 'أضِف وبِع';

  @override
  String quickAddDone(String name) {
    return 'أُضيف $name للمخزون والفاتورة';
  }

  @override
  String get holdCart => 'علّق';

  @override
  String get holdTitle => 'تعليق فاتورة الزبون';

  @override
  String get holdBody =>
      'تبقى محفوظة على هذا الجوال حتى ترجع لها، حتى لو أُغلق التطبيق. لا يُسجَّل بيع ولا يُخصم مخزون قبل الدفع.';

  @override
  String get holdLabel => 'اسم الزبون أو علامة';

  @override
  String get holdLabelHint => 'مثلاً: أبو أحمد';

  @override
  String get holdConfirm => 'علّق وابدأ زبوناً جديداً';

  @override
  String holdDone(String label) {
    return 'عُلّقت فاتورة $label';
  }

  @override
  String get heldTitle => 'فواتير معلّقة';

  @override
  String heldUnnamed(int count) {
    return 'زبون $count';
  }

  @override
  String get heldSwapTitle => 'فاتورة الزبون الحالي مفتوحة';

  @override
  String heldSwapBody(String label) {
    return 'تُعلَّق الفاتورة المفتوحة الآن، وتُفتح فاتورة $label لتكمّلها.';
  }

  @override
  String get heldSwapConfirm => 'علّق الحالية وافتح';

  @override
  String heldOpened(String label) {
    return 'فُتحت فاتورة $label';
  }

  @override
  String get heldDiscard => 'حذف';

  @override
  String heldDiscardTitle(String label) {
    return 'حذف فاتورة $label المعلّقة؟';
  }

  @override
  String get heldDiscardBody => 'لم يُبَع منها شيء، فلا يتغير مخزون ولا دين.';

  @override
  String get heldStockChanged =>
      'تغيّر المخزون منذ التعليق — راجع الأسطر المعلَّمة قبل الدفع.';

  @override
  String transfersPending(int count) {
    return 'بانتظار حوالة · $count';
  }

  @override
  String get homeHideAmounts => 'إخفاء المبالغ';

  @override
  String get homeShowAmounts => 'إظهار المبالغ';

  @override
  String get salesThisWeek => 'هذا الأسبوع';

  @override
  String get salesThisMonth => 'هذا الشهر';

  @override
  String get salesTotalTitle => 'مجموع المبيعات';

  @override
  String get salesTotalCash => 'مجموع المبيعات النقدية';

  @override
  String get salesTotalCredit => 'مجموع المبيعات الآجلة';

  @override
  String get salesTotalAllTime => 'اختر فترة لترى مجموعها';

  @override
  String get salesTotalNote => 'بدون الفواتير الملغاة';

  @override
  String get rxLabel => 'حساب استقبال الحوالة';

  @override
  String get rxPick => 'اختر الحساب الذي وصلته الحوالة';

  @override
  String rxTitle(String provider) {
    return 'حساب $provider';
  }

  @override
  String get rxAdd => 'إضافة حساب جديد';

  @override
  String get rxName => 'اسم الحساب';

  @override
  String get rxNameHint => 'مثلاً: محفظة المحل';

  @override
  String get rxIdentifier => 'رقم الحساب أو الجوال';

  @override
  String get rxIdentifierHint => 'الرقم الذي يحوّل إليه الزبون';

  @override
  String get rxSave => 'احفظ واختره';

  @override
  String get rxRequired =>
      'اختر الحساب الذي حُوّل إليه المبلغ قبل إتمام البيع.';

  @override
  String rxEmpty(String provider) {
    return 'لا يوجد حساب $provider بعد. أضِفه هنا مرة واحدة ويبقى للمرات القادمة.';
  }

  @override
  String rxEmptyEmployee(String provider) {
    return 'لا يوجد حساب $provider بعد. اطلب من المالك أو المدير إضافته.';
  }

  @override
  String get rxManage => 'تعديل الحسابات وأرشفتها';

  @override
  String get rxLoadError =>
      'تعذّر تحميل الحسابات. تحقّق من الاتصال وأعد المحاولة.';

  @override
  String get rxSaveError => 'تعذّر حفظ الحساب. أعد المحاولة.';

  @override
  String get homeNetProfit => 'صافي ربح اليوم';

  @override
  String get homeNetProfitNote => 'بعد التكلفة والالتزامات';

  @override
  String get homeNetLossNote => 'خسارة بعد التكلفة والالتزامات';

  @override
  String get profitTitle => 'صافي ربح اليوم';

  @override
  String get profitIntro =>
      'ما ربحه المحل اليوم بعيدًا عن رأس مال البضاعة والمصاريف الثابتة.';

  @override
  String get profitSales => 'ربح المبيعات';

  @override
  String get profitSalesHint => 'سعر البيع ناقص سعر الشراء لكل صنف بيع';

  @override
  String get profitDiscounts => 'الخصومات';

  @override
  String get profitReturns => 'ربح المرتجعات';

  @override
  String get profitObligations => 'حصة اليوم من الالتزامات';

  @override
  String get profitNet => 'الصافي';

  @override
  String profitUncosted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنفًا بيع اليوم ليس لها سعر شراء، فلم تدخل في الحساب.',
      few: '$count أصناف بيعت اليوم ليس لها سعر شراء، فلم تدخل في الحساب.',
      two: 'صنفان بيعا اليوم ليس لهما سعر شراء، فلم يدخلا في الحساب.',
      one: 'صنف واحد بيع اليوم ليس له سعر شراء، فلم يدخل في الحساب.',
    );
    return '$_temp0';
  }

  @override
  String get profitUncostedHint =>
      'أضف سعر الشراء من صفحة المنتج ليدخل في الربح.';

  @override
  String get profitManageObligations => 'الالتزامات';

  @override
  String get profitNoObligations =>
      'لم تُضف التزامات بعد، مثل الإيجار والكهرباء والرواتب.';

  @override
  String get obTitle => 'الالتزامات';

  @override
  String get obMoreSub => 'الإيجار والكهرباء والرواتب وأي مصروف ثابت';

  @override
  String get obIntro => 'تُخصم حصة كل يوم منها من صافي الربح في الرئيسية.';

  @override
  String get obEmptyTitle => 'لا التزامات بعد';

  @override
  String get obEmptyBody =>
      'أضف مصاريف المحل الثابتة مثل الإيجار والكهرباء والرواتب.';

  @override
  String get obAdd => 'إضافة التزام';

  @override
  String get obEdit => 'تعديل الالتزام';

  @override
  String get obName => 'الاسم';

  @override
  String get obNameHint => 'مثل: إيجار المحل';

  @override
  String get obAmount => 'المبلغ';

  @override
  String get obFrequency => 'كل متى يُدفع';

  @override
  String get obDaily => 'يوميًا';

  @override
  String get obWeekly => 'أسبوعيًا';

  @override
  String get obMonthly => 'شهريًا';

  @override
  String get obYearly => 'سنويًا';

  @override
  String obPerDay(String amount) {
    return 'حصة اليوم $amount';
  }

  @override
  String get obDailyTotal => 'يُخصم من ربح كل يوم';

  @override
  String get obPaused => 'متوقف';

  @override
  String get obActive => 'يُخصم من الربح';

  @override
  String get obDelete => 'حذف الالتزام';

  @override
  String obDeleteBody(String name) {
    return 'حذف «$name»؟ لن يُخصم من الربح بعد الآن.';
  }

  @override
  String get obDeleteAction => 'حذف';

  @override
  String get obSave => 'حفظ الالتزام';

  @override
  String get obSaved => 'حُفظ الالتزام';

  @override
  String get obDeleted => 'حُذف الالتزام';

  @override
  String get obNameRequired => 'اكتب اسم الالتزام.';

  @override
  String get obAmountInvalid => 'اكتب مبلغًا أكبر من صفر.';

  @override
  String get obLoadError =>
      'تعذّر تحميل الالتزامات. تحقّق من الاتصال وأعد المحاولة.';

  @override
  String get obSaveError => 'تعذّر حفظ الالتزام. أعد المحاولة.';

  @override
  String get payAccount => 'الحساب الذي وصل عليه التحويل';

  @override
  String get payAccountPick => 'اختر الحساب (اختياري)';

  @override
  String get payAccountChange => 'تغيير';

  @override
  String get payAccountRequired => 'اختر الحساب (مطلوب)';

  @override
  String get payAccountMissing =>
      'اختر الحساب الذي وصل عليه التحويل قبل التأكيد.';

  @override
  String get homeByAccount => 'التحصيل حسب الحساب';

  @override
  String homeByAccountNote(String sales, String debts) {
    return 'مبيعات $sales · ديون $debts';
  }

  @override
  String get homeByAccountNone => 'لم يُحصَّل شيء اليوم بعد.';

  @override
  String get homeAccountUnknown => 'بدون حساب محدد';

  @override
  String get noticeChannelName => 'تنبيهات المتجر';

  @override
  String get noticeChannelDescription =>
      'ملخص الصباح والديون والموردين والمخزون';

  @override
  String get noticeMorningTitle => 'ملخص الصباح';

  @override
  String noticeMorningDebts(String total, int count) {
    return 'ديون الزبائن: $total · الزبائن: $count';
  }

  @override
  String noticeMorningDebtsChange(String change) {
    return 'تغيّر الديون أمس: $change';
  }

  @override
  String noticeMorningSales(String total, int count) {
    return 'مبيعات أمس: $total · الفواتير: $count';
  }

  @override
  String noticeMorningSuppliers(String amount) {
    return 'عليك للموردين: $amount';
  }

  @override
  String get noticeDebtsTitle => 'ديون مستحقة';

  @override
  String noticeDebtsDueToday(int count, String amount) {
    return 'مستحق اليوم: $count · $amount';
  }

  @override
  String noticeDebtsOverdue(int customers, String amount) {
    return 'زبائن متأخرون: $customers · $amount';
  }

  @override
  String get noticeSuppliersTitle => 'فواتير موردين لم تُسدَّد';

  @override
  String noticeSupplierLine(String name, String amount, int days) {
    return '$name: $amount · منذ $days يوم';
  }

  @override
  String noticeSuppliersMore(int count) {
    return 'وموردون آخرون: $count';
  }

  @override
  String get noticeLowStockTitle => 'بضاعة قاربت على النفاد';

  @override
  String noticeLowStockNew(int count) {
    return 'أصناف نزلت تحت الحد الأدنى: $count';
  }

  @override
  String noticeLowStockTotals(int low, int out) {
    return 'تحت الحد الآن: $low · نفد: $out';
  }

  @override
  String get noticeSubscriptionTitle => 'الاشتراك ينتهي قريبًا';

  @override
  String noticeSubscriptionBody(int days) {
    return 'الأيام الباقية في اشتراك المتجر: $days. جدّده ليبقى المتجر يعمل بلا توقف.';
  }

  @override
  String get noticeUnsyncedTitle => 'مبيعات لم تُرسل بعد';

  @override
  String noticeUnsyncedBody(int count, int hours) {
    return 'عمليات محفوظة على الهاتف: $count، أقدمها منذ $hours ساعة. افتح التطبيق وهو متصل بالإنترنت لإرسالها.';
  }

  @override
  String get noticeHeldTitle => 'سلات معلقة';

  @override
  String noticeHeldBody(int count) {
    return 'سلات ما زالت معلقة على الصندوق: $count. أكملها أو احذفها قبل الإغلاق.';
  }

  @override
  String get noticeEveningTitle => 'ملخص اليوم';

  @override
  String noticeEveningSales(String total, int count) {
    return 'مبيعات اليوم: $total · الفواتير: $count';
  }

  @override
  String noticeEveningProfit(String amount) {
    return 'صافي الربح: $amount';
  }

  @override
  String noticeEveningCollected(String amount) {
    return 'المحصَّل اليوم: $amount';
  }

  @override
  String get alertsTitle => 'التنبيهات';

  @override
  String get alertsDebtsTotal => 'ديون الزبائن';

  @override
  String get alertsOwedSuppliers => 'عليك للموردين';

  @override
  String get alertsSuppliersSection => 'موردون لم تُسدَّد فواتيرهم';

  @override
  String alertsSupplierSince(int days) {
    return 'أقدم فاتورة منذ $days يوم';
  }

  @override
  String get alertsNeedsAttention => 'يحتاج انتباهك';

  @override
  String alertsOutOfStock(int count) {
    return 'نفد من المخزون: $count';
  }

  @override
  String alertsSubscription(int days) {
    return 'الأيام الباقية في الاشتراك: $days';
  }

  @override
  String alertsUnsynced(int count) {
    return 'عمليات لم تُرسل: $count';
  }

  @override
  String alertsHeld(int count) {
    return 'سلات معلقة: $count';
  }

  @override
  String get alertsLoadError => 'تعذّر تحميل التنبيهات.';

  @override
  String get alertsPermissionOff =>
      'الإشعارات متوقفة على هذا الهاتف، فلن تصلك التنبيهات.';

  @override
  String get alertsPermissionAllow => 'السماح بالإشعارات';

  @override
  String get noticeSettingsTitle => 'إعدادات الإشعارات';

  @override
  String get noticeSettingsMorning => 'الصباح';

  @override
  String get noticeSettingsEvening => 'المساء';

  @override
  String get noticeSettingsAnytime => 'في أي وقت';

  @override
  String get noticeSettingsTime => 'وقت الإشعار';

  @override
  String get noticeSettingsNote =>
      'تصل الإشعارات حتى والتطبيق مغلق. قد يؤخّرها توفير البطارية قليلًا في بعض الهواتف، وتصل عند فتح التطبيق إن تأخرت.';

  @override
  String get noticeKindMorning => 'ملخص الصباح';

  @override
  String get noticeKindMorningSub =>
      'ديون الزبائن ومبيعات أمس وما عليك للموردين';

  @override
  String get noticeKindDebtsDue => 'ديون مستحقة ومتأخرة';

  @override
  String get noticeKindDebtsDueSub => 'الزبائن المستحق عليهم اليوم والمتأخرون';

  @override
  String get noticeKindSuppliers => 'فواتير الموردين';

  @override
  String get noticeKindSuppliersSub =>
      'كل مورد لم تُسدَّد فاتورته منذ أسبوع، مرة في الأسبوع';

  @override
  String get noticeKindLowStock => 'بضاعة قاربت على النفاد';

  @override
  String get noticeKindLowStockSub => 'عند نزول صنف تحت الحد الأدنى';

  @override
  String get noticeKindSubscription => 'انتهاء الاشتراك';

  @override
  String get noticeKindSubscriptionSub =>
      'في الأيام الأخيرة قبل انتهاء الاشتراك';

  @override
  String get noticeKindUnsynced => 'مبيعات لم تُرسل';

  @override
  String get noticeKindUnsyncedSub => 'إذا بقيت على الهاتف أكثر من 3 ساعات';

  @override
  String get noticeKindHeldCarts => 'سلات معلقة';

  @override
  String get noticeKindHeldCartsSub => 'إذا بقيت سلات معلقة في المساء';

  @override
  String get noticeKindEvening => 'ملخص آخر اليوم';

  @override
  String get noticeKindEveningSub => 'مبيعات اليوم وصافي الربح والمحصَّل';

  @override
  String get moreNotifications => 'الإشعارات';

  @override
  String get moreNotificationsSub => 'ملخص الصباح، الديون، الموردين، المخزون';

  @override
  String get guideHubIntro =>
      'اختار الفصل اللي بدك تتعلمه. كل فصل دقيقة أو اثنتين، والشاشة بتضوّي على الزر الحقيقي اللي بتضغطه.';

  @override
  String get guideChapterDone => 'خلصته';

  @override
  String guideChapterSteps(int count) {
    return '$count خطوات';
  }

  @override
  String guideNextChapter(String title) {
    return 'الفصل التالي: $title';
  }

  @override
  String get guideBackToHub => 'رجوع للدليل';

  @override
  String guideChapterDoneTitle(String title) {
    return 'خلصت «$title»';
  }

  @override
  String get guideAllDone =>
      'خلصت كل الفصول. بتقدر ترجعلها من «المزيد» ← «دليل الاستخدام».';

  @override
  String get guideEnd => 'إنهاء الدليل';

  @override
  String get guideNotHere => 'هالزر مش ظاهر هلأ على الشاشة. كمّل بـ«التالي».';

  @override
  String get guideCardTitleGuest => 'أهلاً بك في المحل التجريبي';

  @override
  String get guideCardBodyGuest =>
      'كل اللي هون تجريبي: أصناف وزباين وفواتير شهر كامل. افتح الدليل وتعرّف على التطبيق خطوة بخطوة.';

  @override
  String get moreGuideSubAll => 'فصول قصيرة على كل شيء في التطبيق';

  @override
  String get guideWelcomeBodyNew =>
      'خلينا نبدأ بأول شي بتعمله: تسجّل البضاعة اللي عندك، وبعدها بتبيع. كل اللي بتعمله هون حقيقي وبينحفظ في متجرك.';

  @override
  String get gHomeTitle => 'الرئيسية وأرقام اليوم';

  @override
  String get gHomeSub => 'المبيعات، صافي الربح، الديون، والفلوس اللي وصلت';

  @override
  String get gHomeDone =>
      'كل رقم على الرئيسية بينفتح لو ضغطت عليه، وبتشوف تفاصيله.';

  @override
  String get gSellTitle => 'البيع والفاتورة';

  @override
  String get gSellSub =>
      'امسح، ابحث، علّق الفاتورة، وادفع نقداً أو تحويل أو دين';

  @override
  String get gSellDone =>
      'الفاتورة بتنحفظ حتى لو النت مقطوع، وبتنبعت لحالها لما يرجع.';

  @override
  String get gCustTitle => 'الزبائن والديون';

  @override
  String get gCustSub => 'زبون جديد، كشف حساب، وتسديد الديون';

  @override
  String get gCustDone =>
      'الزبون اللي عليه دين متأخر بيطلعلك في الإشعارات كل صبح.';

  @override
  String get gGoodsTitle => 'البضاعة وفواتير الموردين';

  @override
  String get gGoodsSub => 'استلام بضاعة، فاتورة المورد، والدفع للموردين';

  @override
  String get gGoodsDone =>
      'كل استلام بيصير فاتورة مورد في «المشتريات»، ومنها بترجّع التالف أو بتلغي الغلط.';

  @override
  String get gStockTitle => 'المخزن والأسعار';

  @override
  String get gStockSub => 'قيمة البضاعة، الأسعار، وحركة كل صنف';

  @override
  String get gStockDone =>
      'الأصناف اللي قربت تخلص بتلاقيها في «المزيد» ← «قارب على النفاد»، وبتوصلك في الإشعارات.';

  @override
  String get gInvTitle => 'الفواتير والمرتجعات';

  @override
  String get gInvSub => 'سجل المبيعات، الطباعة، المرتجع والإلغاء';

  @override
  String get gInvDone =>
      'الإلغاء بيرجّع البضاعة للمخزن وبيشيل الدين، والفاتورة بتضل محفوظة ومكتوب عليها «ملغاة».';

  @override
  String get gSetTitle => 'المصاريف والإعدادات';

  @override
  String get gSetSub => 'الالتزامات، بيانات المحل، الموظفين والإشعارات';

  @override
  String get gSetDone =>
      'هيك صرت بتعرف كل التطبيق. أي سؤال؟ «المزيد» ← «الدعم الفني».';

  @override
  String get gHomeTabT => 'اضغط «الرئيسية»';

  @override
  String get gHomeTabB => 'هون ملخص محلك اليوم.';

  @override
  String get gHomeTodayT => 'مبيعات اليوم';

  @override
  String get gHomeTodayB =>
      'كل اللي بعته اليوم، نقدي وآجل. العين بتخبّي الأرقام لو حد جنبك.';

  @override
  String get gHomeProfitT => 'صافي ربح اليوم';

  @override
  String get gHomeProfitB =>
      'الربح بعد سعر الشراء، وناقص الخصومات والمرتجعات وحصة اليوم من الإيجار والكهرباء.';

  @override
  String get gHomeDebtT => 'ديون مستحقة';

  @override
  String get gHomeDebtB =>
      'مجموع اللي على الزباين. اضغطه بتشوف مين عليه وقديش.';

  @override
  String get gHomeMoneyT => 'الفلوس اللي وصلت';

  @override
  String get gHomeMoneyB =>
      'قديش دخل كاش، وقديش على كل حساب تحويل: جوال باي، بال باي، البنك.';

  @override
  String get gHomeBellT => 'الجرس';

  @override
  String get gHomeBellB =>
      'تنبيهات المحل: ديون متأخرة، موردين بدهم دفعة، وأصناف قربت تخلص.';

  @override
  String get gSellTabT => 'اضغط «بيع»';

  @override
  String get gSellTabB => 'هون بتعمل فاتورة الزبون.';

  @override
  String get gSellScanT => 'امسح الباركود';

  @override
  String get gSellScanB =>
      'الكاميرا بتفتح، وكل صنف بتمسحه بيدخل الفاتورة. امسحه مرة ثانية بتزيد الكمية.';

  @override
  String get gSellSearchT => 'أو ابحث بالاسم';

  @override
  String get gSellSearchB =>
      'للأصناف اللي ما عليها باركود، أو الوزن مثل الرز والسكر بالكيلو.';

  @override
  String get gSellPayT => 'الدفع';

  @override
  String get gSellPayB =>
      'بتختار نقداً، أو تحويل وبتحدد الحساب اللي وصله المبلغ، أو دين على زبون. وبتقدر تعمل خصم.';

  @override
  String get gSellHoldT => 'علّق الفاتورة';

  @override
  String get gSellHoldB =>
      'زبون نسي إشي؟ اضغط «علّق» وكمّل مع غيره، وبعدين بترجع لفاتورته من فوق.';

  @override
  String get gCustTabT => 'اضغط «الزبائن»';

  @override
  String get gCustTabB => 'هون زباينك وديونهم.';

  @override
  String get gCustAddT => 'زبون جديد';

  @override
  String get gCustAddB => 'الاسم ورقم الجوال، وإذا بدك سقف دين ما يتعداه.';

  @override
  String get gCustListT => 'ابحث عن زبون';

  @override
  String get gCustListB => 'جنب كل زبون قديش عليه. اضغط عليه بتشوف كشف حسابه.';

  @override
  String get gCustPayT => 'التسديد';

  @override
  String get gCustPayB =>
      'من صفحة الزبون اضغط «تسديد»: كاش أو تحويل على حسابك، وبينخصم من أقدم دين.';

  @override
  String get gGoodsMoreT => 'اضغط «المزيد»';

  @override
  String get gGoodsMoreB => 'هون الموردين والمشتريات.';

  @override
  String get gGoodsSuppliersT => 'الموردين';

  @override
  String get gGoodsSuppliersB =>
      'قديش عليك لكل مورد. اضغط المورد بتشوف فواتيره، ومن «دفعة» بتسدّدله.';

  @override
  String get gGoodsPurchasesT => 'المشتريات';

  @override
  String get gGoodsPurchasesB =>
      'كل فواتير الموردين. منها بترجّع بضاعة تالفة للمورد.';

  @override
  String get gGoodsTabT => 'اضغط «المخزن»';

  @override
  String get gGoodsTabB => 'من هون بتسجل البضاعة اللي وصلتك.';

  @override
  String get gGoodsAddT => 'اضغط «+ بضاعة»';

  @override
  String get gGoodsAddB => 'لما توصلك بضاعة من المورد بتبدأ من هون.';

  @override
  String get gGoodsScanT => 'امسح كل صنف';

  @override
  String get gGoodsScanB =>
      'إذا الصنف معروف بنعبّي اسمه لحاله. إنت بتكتب الكراتين والحبات وسعر الشراء والبيع.';

  @override
  String get gGoodsNextT => 'كمّل للمورد';

  @override
  String get gGoodsNextB =>
      'بتختار المورد وبتكتب قديش دفعتله، والباقي بينحسب عليك للمورد.';

  @override
  String get gStockTabT => 'اضغط «المخزن»';

  @override
  String get gStockTabB => 'هون كل أصنافك.';

  @override
  String get gStockValueT => 'قيمة البضاعة';

  @override
  String get gStockValueB =>
      'قديش بضاعتك بسعر الشراء، وقديش بتجيب لو بعتها كلها.';

  @override
  String get gStockListT => 'ابحث عن صنف';

  @override
  String get gStockListB =>
      'اضغط على أي صنف: بتغيّر سعره، وبتشوف كل حركة عليه (بيع، استلام، مرتجع).';

  @override
  String get gInvMoreT => 'اضغط «المزيد»';

  @override
  String get gInvMoreB => 'هون سجل المبيعات والمرتجعات.';

  @override
  String get gInvReturnsT => 'المرتجعات';

  @override
  String get gInvReturnsB => 'كل اللي رجّعه الزباين، وكل اللي رجّعته للموردين.';

  @override
  String get gInvSalesT => 'اضغط «المبيعات»';

  @override
  String get gInvSalesB => 'كل فواتيرك، يوم بيوم.';

  @override
  String get gInvDetailT => 'افتح أي فاتورة';

  @override
  String get gInvDetailB =>
      'منها بتطبعها، أو بتعمل مرتجع لصنف، أو بتلغيها لو انعملت غلط.';

  @override
  String get gSetMoreT => 'اضغط «المزيد»';

  @override
  String get gSetMoreB => 'هون إعدادات المحل.';

  @override
  String get gSetObT => 'الالتزامات';

  @override
  String get gSetObB =>
      'الإيجار والكهرباء والرواتب. حصة كل يوم بتنخصم من صافي الربح.';

  @override
  String get gSetStoreT => 'بيانات المحل';

  @override
  String get gSetStoreB =>
      'اسم المحل ورقمه وعنوانه، وبيطلعوا على الفاتورة المطبوعة.';

  @override
  String get gSetStaffT => 'الموظفين';

  @override
  String get gSetStaffB => 'ضيف موظف يبيع من جواله، وإنت بتشوف كل شي.';

  @override
  String get gSetNoticeT => 'الإشعارات';

  @override
  String get gSetNoticeB =>
      'ملخص الصبح وآخر اليوم، وتنبيهات الديون والموردين والمخزون.';

  @override
  String get gSetGuideT => 'دليل الاستخدام';

  @override
  String get gSetGuideB => 'بترجع لهالفصول من هون وقت ما بدك.';

  @override
  String get guestTry => 'جرّب التطبيق بمحل تجريبي';

  @override
  String get guestTryNote => 'أصناف وزباين وفواتير جاهزة، بدون تسجيل.';

  @override
  String get guestPreparing => 'بنجهّزلك المحل التجريبي…';

  @override
  String get guestOr => 'أو';

  @override
  String get guestBanner => 'محل تجريبي: الأرقام مش حقيقية';

  @override
  String get guestCreate => 'أنشئ متجري';

  @override
  String get guestLeaveTitle => 'جاهز لمحلك الحقيقي؟';

  @override
  String get guestLeaveBody =>
      'بنمسح المحل التجريبي وكل ما فيه، وبتسجّل متجرك من جديد فاضي ونظيف. لما تمسح باركود صنف، اسمه بيطلعلك لحاله.';

  @override
  String get guestLeaveConfirm => 'امسح التجربة وأنشئ متجري';

  @override
  String get guestLeaveStay => 'كمّل التجربة';

  @override
  String get guestExit => 'إنهاء التجربة';

  @override
  String get guestExitTitle => 'تطلع من التجربة؟';

  @override
  String get guestExitBody => 'المحل التجريبي بينمسح، وبترجع لشاشة الدخول.';

  @override
  String get guestProfile => 'ضيف · محل تجريبي';

  @override
  String get guestDaysLeft => 'المحل التجريبي بينمسح لحاله بعد 3 أيام.';

  @override
  String get cntMoreTitle => 'جرد المحل';

  @override
  String get cntMoreSub => 'بعد انقطاع أو كل فترة: عُدّ الرفوف وصحّح المخزون';

  @override
  String get cntTitle => 'الرجوع بعد انقطاع';

  @override
  String get cntIntroTitle => 'رجعت بعد انقطاع؟';

  @override
  String get cntIntroBody =>
      'إذا بعت فترة بدون التطبيق، المخزون فيه ما عاد يطابق الرفوف. رتّبه بأربع خطوات، والمحل بيضل يبيع وإنت بتجرد.';

  @override
  String cntIdle(int days, String date) {
    return 'آخر بيع سجّلته بالتطبيق كان قبل $days يوم ($date).';
  }

  @override
  String get cntStart => 'ابدأ';

  @override
  String get cntStartRoutine => 'جرد عادي بدون انقطاع';

  @override
  String get cntStep1 => 'البضاعة اللي وصلتك';

  @override
  String get cntStep1Body =>
      'سجّل فواتير الموردين الورقية اللي وصلت خلال الانقطاع. سجّلها قبل الجرد عشان ما تنحسب مرتين.';

  @override
  String get cntStep1Action => 'سجّل بضاعة وصلت';

  @override
  String get cntGoodsFirst =>
      'سجّلت البضاعة اللي وصلت خلال الانقطاع؟ إذا لا، سجّلها قبل ما تجرد، وإلا بتنحسب مرتين: مرة بالجرد ومرة بالفاتورة.';

  @override
  String get cntGoodsNone => 'ما وصلني شي، ابدأ الجرد';

  @override
  String get cntStep2 => 'جرد الرفوف';

  @override
  String get cntStep2Body =>
      'اكتب العدد اللي على الرف لكل منتج، والتطبيق بيحسب الفرق لحاله. المنتج اللي ما بتجرده بيضل زي ما هو.';

  @override
  String get cntStep2Start => 'ابدأ الجرد';

  @override
  String get cntStep2Action => 'كمّل الجرد';

  @override
  String get cntStep3 => 'الديون من الدفتر';

  @override
  String get cntStep3Body =>
      'زبون صار عليه دين خلال الانقطاع؟ زيده كدين سابق من صفحته. زبون دفع؟ سجّل الدفعة.';

  @override
  String get cntStep3Action => 'افتح الزباين';

  @override
  String get cntStep4 => 'سكّر الجرد';

  @override
  String get cntStep4Body =>
      'راجع النقص واختار: انباع خلال الانقطاع، أو خسارة.';

  @override
  String get cntStep4Action => 'راجع وسكّر';

  @override
  String get cntMarkDone => 'خلصت';

  @override
  String get cntStepDone => 'تمّت';

  @override
  String get cntUndo => 'رجّعها';

  @override
  String cntProgress(int counted, int total) {
    return 'جُرد $counted من $total';
  }

  @override
  String get cntShort => 'ناقص';

  @override
  String get cntOver => 'زايد';

  @override
  String get cntFilterPending => 'لسّا';

  @override
  String get cntFilterCounted => 'انجرد';

  @override
  String get cntFilterDiff => 'فيه فرق';

  @override
  String get cntSearch => 'ابحث بالاسم أو الباركود';

  @override
  String get cntScan => 'امسح باركود';

  @override
  String cntInApp(String stock) {
    return 'بالتطبيق: $stock';
  }

  @override
  String cntRowCounted(String counted, String before) {
    return 'عدّيت $counted · كان $before';
  }

  @override
  String cntRowShort(String quantity) {
    return 'ناقص $quantity';
  }

  @override
  String cntRowOver(String quantity) {
    return 'زايد $quantity';
  }

  @override
  String get cntRowSame => 'مطابق';

  @override
  String get cntEmptyPending => 'جردت كل المنتجات.';

  @override
  String get cntEmptyCounted => 'لسّا ما جردت ولا منتج.';

  @override
  String get cntEmptyDiff => 'ما في فرق لحد هلأ.';

  @override
  String get cntEmptySearch => 'ما في منتج بهالاسم أو الباركود.';

  @override
  String cntSheetSub(String stock) {
    return 'بالتطبيق هلأ: $stock';
  }

  @override
  String cntShelfLabel(String unit) {
    return 'الموجود على الرف ($unit)';
  }

  @override
  String get cntCartons => 'كراتين كاملة';

  @override
  String get cntLoose => 'حبات فرط';

  @override
  String cntCartonHint(int size) {
    return 'الكرتونة فيها $size حبة';
  }

  @override
  String cntPreviewShort(String quantity, String value) {
    return 'ناقص $quantity · $value';
  }

  @override
  String cntPreviewOver(String quantity, String value) {
    return 'زايد $quantity · $value';
  }

  @override
  String get cntPreviewSame => 'مطابق للتطبيق';

  @override
  String get cntSave => 'احفظ العدد';

  @override
  String cntSaved(String name) {
    return 'انحفظ عدد $name';
  }

  @override
  String get cntClosed => 'هذا الجرد انتهى.';

  @override
  String get cntShortValue => 'النقص بسعر البيع';

  @override
  String cntShortCost(String cost) {
    return 'تكلفته $cost';
  }

  @override
  String get cntOverValue => 'الزيادة بسعر البيع';

  @override
  String cntUncounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتج ما انجردوا، وبيضلوا زي ما هم.',
      few: '$count منتجات ما انجردوا، وبيضلوا زي ما هم.',
      two: 'منتجين ما انجردوا، وبيضلوا زي ما هم.',
      one: 'منتج واحد ما انجرد، وبيضل زي ما هو.',
    );
    return '$_temp0';
  }

  @override
  String get cntNoDiff => 'ما في نقص ولا زيادة: المخزون مطابق للرفوف.';

  @override
  String get cntHowTitle => 'النقص شو صار فيه؟';

  @override
  String get cntHowSales => 'انباع خلال الانقطاع';

  @override
  String get cntHowLoss => 'خسارة (تالف أو ضايع)';

  @override
  String cntHowSalesBody(String date) {
    return 'بتنسجل فاتورة كاش وحدة بتاريخ $date بسعر البيع الحالي، وبتدخل بالمبيعات والأرباح.';
  }

  @override
  String get cntHowLossBody => 'ما بتنسجل مبيعات. النقص بيضل تعديل مخزون بس.';

  @override
  String get cntLinesHint => 'اضغط على المنتج اللي كان تالف أو ضايع وما انباع.';

  @override
  String get cntLineSold => 'انباع';

  @override
  String get cntLineLost => 'خسارة';

  @override
  String cntToBook(String value) {
    return 'رح تنسجل فاتورة بـ $value';
  }

  @override
  String get cntCloseAction => 'سكّر الجرد';

  @override
  String get cntConfirmTitle => 'تسكّر الجرد؟';

  @override
  String get cntConfirmBody =>
      'بعد ما تسكّره ما بتقدر تعدّل عليه. إذا بدك تصحّح منتج بعدين، صحّحه من صفحة المنتج.';

  @override
  String get cntDoneTitle => 'انتهى الجرد';

  @override
  String cntDoneSales(int id, String value) {
    return 'انسجلت فاتورة #$id بـ $value لمبيعات فترة الانقطاع، والمخزون صار مطابق للرفوف.';
  }

  @override
  String get cntDoneLoss => 'المخزون صار مطابق للرفوف.';

  @override
  String get cntOpenInvoice => 'شوف الفاتورة';

  @override
  String get cntFinish => 'تمام';

  @override
  String get cntOverTitle => 'لقيت أكثر من المسجّل';

  @override
  String get cntOverHelp => 'غالبًا بضاعة وصلت وما انسجلت. بتنضاف للمخزون بس.';

  @override
  String get cntHomeOpen => 'عندك جرد مفتوح';

  @override
  String cntHomeIdle(int days) {
    return 'صار لك $days يوم ما سجّلت بيع';
  }

  @override
  String get cntHomeIdleSub =>
      'رجعت؟ رتّب المخزون والديون عن الفترة اللي فاتت.';

  @override
  String get accTitle => 'الحسابات';

  @override
  String get accAll => 'كل الحسابات';

  @override
  String get accBalance => 'الرصيد';

  @override
  String get accBalanceNow => 'الرصيد الآن';

  @override
  String get accIn => 'دخل';

  @override
  String get accOut => 'خرج';

  @override
  String get accToday => 'اليوم';

  @override
  String get accWeek => 'الأسبوع';

  @override
  String get accMonth => 'الشهر';

  @override
  String get accEmpty =>
      'لا توجد حسابات تحويل بعد. أضِفها من «المزيد ← حسابات الاستقبال».';

  @override
  String get accNoMovements => 'لا حركات على هذا الحساب في هذه الفترة.';

  @override
  String accSale(int id) {
    return 'بيع · فاتورة #$id';
  }

  @override
  String get accRepayment => 'تسديد دين';

  @override
  String get accSupplierPayment => 'دفعة للمورد';

  @override
  String accOpening(String amount) {
    return 'رصيد البداية $amount';
  }

  @override
  String get accHint =>
      'الرصيد = رصيد البداية + ما دخل من بيع وتسديد − ما دُفع للموردين.';

  @override
  String get accPickOut => 'اختر الحساب الذي خرجت منه الدفعة';

  @override
  String get payFromAccount => 'الحساب المدفوع منه';

  @override
  String get payFromAccountPick => 'اختر الحساب';

  @override
  String get payFromAccountMissing => 'اختر الحساب الذي خرجت منه الدفعة.';

  @override
  String get payAccountAfter => 'رصيد الحساب بعد الدفعة';

  @override
  String get payAccountShort =>
      'الدفعة أكبر من رصيد الحساب في التطبيق. تأكّد من الحساب.';

  @override
  String get supplierAccount => 'الحساب';

  @override
  String get flavourChoiceTitle => 'باركود جديد';

  @override
  String get flavourChoiceNew => 'صنف جديد';

  @override
  String get flavourChoiceNewBody => 'استلام بضاعة: الاسم والسعر والكمية';

  @override
  String get flavourChoiceAttach => 'طعم أو شكل تاني لصنف موجود';

  @override
  String get flavourChoiceAttachBody =>
      'بينطق بنفس الاسم والسعر ومن نفس المخزون';

  @override
  String get flavourPickTitle => 'هذا الباركود طعم من أي صنف؟';

  @override
  String flavourAttached(String name) {
    return 'صار هذا الباركود يُسجَّل «$name»';
  }

  @override
  String get flavourNeedsInternet =>
      'ربط الباركود بصنف بيحتاج إنترنت. جرّب لما يرجع النت.';

  @override
  String get flavourFailed => 'ما قدرنا نربط الباركود. حاول مرة تانية.';

  @override
  String get barcodesTitle => 'أطعم وأشكال بنفس الصنف';

  @override
  String get barcodesEmpty =>
      'إذا للصنف أكتر من طعم وكل طعم إله باركود، أضف باركوداتها هون: بتنطق كلها كهذا الصنف.';

  @override
  String get barcodesAdd => 'إضافة طعم بالكاميرا';

  @override
  String get barcodesRemove => 'حذف الباركود';

  @override
  String barcodesRemoveTitle(String code) {
    return 'حذف الباركود $code؟';
  }

  @override
  String get barcodesRemoveBody =>
      'بعدها ما رح ينطق هذا الباركود على الصنف. المبيعات والفواتير القديمة ما بتتغير.';

  @override
  String get goodsAttachFlavour => 'هذا طعم تاني لصنف موجود؟';

  @override
  String get welcomeSkip => 'تخطي';

  @override
  String get welcomeNext => 'التالي';

  @override
  String get welcomeStart => 'ابدأ';

  @override
  String welcomeProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get welcome1Title => 'بيع أسرع على الكاشير';

  @override
  String get welcome1Body =>
      'امسح الباركود بكاميرا الجوال، والفاتورة جاهزة بثوانٍ: نقداً أو تطبيقاً أو ديناً.';

  @override
  String get welcome2Title => 'دفتر الديون على جوالك';

  @override
  String get welcome2Body =>
      'كل زبون وحسابه، مين متأخر، وكشف الحساب بيوصله برسالة.';

  @override
  String get welcome3Title => 'المخزن تحت عينك';

  @override
  String get welcome3Body =>
      'البضاعة اللي وصلت، اللي قرّبت تخلص، وقيمة المخزن بسعر الشراء.';

  @override
  String get welcome4Title => 'يكمّل لو قطع النت';

  @override
  String get welcome4Body =>
      'بتضل تبيع وقت ما يقطع النت، وحسبة بتزامن كل شي لما يرجع.';

  @override
  String get guidePrevious => 'السابق';

  @override
  String get guideEndShort => 'إنهاء';

  @override
  String get bizTitle => 'نوع المحل';

  @override
  String get bizHint =>
      'بنجهّز التطبيق حسب شغلك، وبتقدر تغيّره بعدين من إعدادات المتجر.';

  @override
  String get bizGrocery => 'بقالة وسوبرماركت';

  @override
  String get bizPharmacy => 'صيدلية';

  @override
  String get bizClothing => 'ملابس وأحذية';

  @override
  String get bizCosmetics => 'عطور ومستحضرات تجميل';

  @override
  String get bizElectronics => 'جوالات وإلكترونيات';

  @override
  String get bizStationery => 'مكتبة وقرطاسية';

  @override
  String get bizProduce => 'خضار وفواكه';

  @override
  String get bizOther => 'غير ذلك';

  @override
  String get bizPharmacyNote => 'تواريخ انتهاء ومادة فعالة';

  @override
  String get bizClothingNote => 'مقاسات وألوان';

  @override
  String get bizCosmeticsNote => 'تواريخ انتهاء';

  @override
  String bizSaved(String type) {
    return 'صار نوع المحل: $type';
  }

  @override
  String get prodGenericName => 'المادة الفعالة';

  @override
  String get prodGenericHint => 'مثل: باراسيتامول';

  @override
  String get prodSize => 'المقاس';

  @override
  String get prodColor => 'اللون';

  @override
  String get varTitle => 'المقاسات والألوان';

  @override
  String get varAdd => 'أضف مقاسات وألوان';

  @override
  String get varSizes => 'المقاسات';

  @override
  String get varColors => 'الألوان';

  @override
  String get varCustomHint => 'مقاس أو لون غير موجود؟ اكتبه هون';

  @override
  String get varAddChip => 'إضافة';

  @override
  String varCreate(int count) {
    return 'جهّز الأصناف ($count)';
  }

  @override
  String get varEmpty => 'هذا الصنف ما إله مقاسات أو ألوان لسا.';

  @override
  String get varNote =>
      'كل مقاس ولون بيصير صنف إله باركود ومخزون. الجديدة بتبدأ بمخزون صفر وبنفس السعر.';

  @override
  String get varNeedOne => 'اختر مقاساً أو لوناً واحداً على الأقل';

  @override
  String get varDone => 'تم تجهيز المقاسات والألوان';

  @override
  String varPieces(String count) {
    return '$count قطعة';
  }

  @override
  String get expTitle => 'تواريخ الانتهاء';

  @override
  String get expAdd => 'أضف تاريخ انتهاء';

  @override
  String get expDate => 'تاريخ الانتهاء';

  @override
  String get expPickDate => 'اختر التاريخ';

  @override
  String get expQuantity => 'الكمية اللي بتنتهي بهذا التاريخ';

  @override
  String get expEmpty => 'ما في تواريخ انتهاء مسجلة لهذا الصنف.';

  @override
  String expLeft(String left, String total) {
    return 'باقي $left من $total';
  }

  @override
  String expDaysLeft(int days) {
    return 'بعد $days يوم';
  }

  @override
  String get expExpired => 'منتهي';

  @override
  String get expToday => 'ينتهي اليوم';

  @override
  String get expSaved => 'تم حفظ تاريخ الانتهاء';

  @override
  String get expRemoveTitle => 'حذف تاريخ الانتهاء؟';

  @override
  String get expListTitle => 'قرب تنتهي صلاحيتها';

  @override
  String expListEmpty(int days) {
    return 'ما في أصناف بتنتهي خلال $days يوم.';
  }

  @override
  String expWithin(int days) {
    return 'خلال $days يوم';
  }

  @override
  String get expNote => 'البيع بيحسب من الأقرب انتهاءً أول.';

  @override
  String get goodsExpiry => 'تاريخ الانتهاء (اختياري)';

  @override
  String get asTitle => 'المساعد الذكي';

  @override
  String get asHint => 'اكتب أو احكي طلبك…';

  @override
  String get asWelcome =>
      'أهلاً! أنا مساعد حسبة. اسألني عن المخزون والمبيعات والديون، أو اطلب مني: «بيع ٢ بيبسي»، «خلي سعر السكر ٥»، «سجل على أبو أحمد ٢٠ شيكل». أي تغيير بجهّزه وإنت بتأكده.';

  @override
  String get asSuggestLow => 'شو الناقص عندي؟';

  @override
  String get asSuggestToday => 'قديش بعنا اليوم؟';

  @override
  String get asSuggestDebts => 'مين عليه ديون؟';

  @override
  String get asSuggestExpiring => 'شو قرب ينتهي؟';

  @override
  String get asConfirm => 'تأكيد';

  @override
  String get asCancel => 'إلغاء';

  @override
  String get asDone => 'تم';

  @override
  String get asCancelled => 'ملغاة';

  @override
  String asFailed(String reason) {
    return 'ما زبطت: $reason';
  }

  @override
  String get asNewChat => 'محادثة جديدة';

  @override
  String get asListening => 'عم بسمع… احكي';

  @override
  String get asMic => 'احكي';

  @override
  String get asStopMic => 'وقّف';

  @override
  String get asSpeakOn => 'قراءة الردود بصوت: شغالة';

  @override
  String get asSpeakOff => 'قراءة الردود بصوت: متوقفة';

  @override
  String get asNoSpeech =>
      'التعرّف على الصوت مش متوفر بهذا الجهاز. اكتب طلبك أو استعمل مايك الكيبورد.';

  @override
  String get asMicDenied => 'لازم تسمح للتطبيق بالمايكروفون عشان تحكي معه.';

  @override
  String get asOff => 'المساعد غير مفعّل حالياً.';

  @override
  String asRemaining(int count) {
    return 'باقي $count رسالة اليوم';
  }

  @override
  String get asSaleInCart => 'دخلت الأصناف السلة. كمّل الدفع.';

  @override
  String get asThinking => 'عم يفكّر…';

  @override
  String get asEntry => 'المساعد الذكي';

  @override
  String get asSend => 'إرسال';

  @override
  String get asSendA11y => 'إرسال الرسالة';

  @override
  String get asMicA11y => 'احكي طلبك بالصوت';

  @override
  String asCustomerAtCheckout(String name) {
    return 'اختر الزبون $name في شاشة الدفع.';
  }

  @override
  String get goodsAddBarcodes =>
      'في أصناف ناقصها باركود. اضغط على الصنف واكتب الباركود أو امسحه.';

  @override
  String get goodsLineNoBarcode => 'ناقص الباركود';

  @override
  String get asGoodsSaved => 'انحفظت البضاعة على حساب المورد.';

  @override
  String get asSayConfirm => 'أو قول «أكّد» أو «إلغاء»';

  @override
  String get asHandsFree => 'محادثة بالصوت';

  @override
  String get asHandsFreeOn =>
      'محادثة بالصوت شغالة: احكي طلبك، وللبطاقة قول «أكّد» أو «إلغاء».';

  @override
  String get asHandsFreeStop => 'إيقاف';

  @override
  String get asHandsFreeEnded => 'وقفت المحادثة بالصوت.';

  @override
  String asVoiceDone(String detail) {
    return 'تم. $detail';
  }

  @override
  String get asVoiceCancelled => 'انلغت.';

  @override
  String asVoiceFailed(String reason) {
    return 'ما زبطت. $reason';
  }

  @override
  String get asNothingToConfirm => 'ما في بطاقة تستنى تأكيد.';

  @override
  String get haseebIdle => 'حسيب جاهز';

  @override
  String get haseebBored => 'حسيب بستنّاك';

  @override
  String get haseebThinking => 'حسيب عم يفكّر';

  @override
  String get haseebTalking => 'حسيب عم يحكي';

  @override
  String get cloPickSize => 'اختار المقاس واللون';

  @override
  String get cloOut => 'خلص';

  @override
  String cloPiecesInShop(int count) {
    return '$count قطعة بالمحل';
  }

  @override
  String get cloReceiveTitle => 'استلام موديل';

  @override
  String get cloNewModel => 'موديل جديد';

  @override
  String get cloExistingModel => 'موديل موجود';

  @override
  String get cloNeedsInternet => 'بدها إنترنت. جرّب كمان شوي.';

  @override
  String get cloNeedNamePrice => 'اكتب اسم الموديل وسعر البيع';

  @override
  String get cloPickModelFirst => 'اختار الموديل أول';

  @override
  String get cloNeedQuantity => 'اكتب كم قطعة إجت من مقاس واحد على الأقل';

  @override
  String cloAddToDelivery(int count) {
    return 'أضف $count قطعة للبضاعة';
  }

  @override
  String get cloModelName => 'اسم الموديل';

  @override
  String get cloModelNameHint => 'مثلاً: بنطلون جينز سليم';

  @override
  String get cloSellPrice => 'سعر البيع';

  @override
  String get cloCategory => 'القسم';

  @override
  String get cloSeason => 'الموسم';

  @override
  String get cloCostPerPiece => 'سعر الشراء للقطعة';

  @override
  String get cloChangeModel => 'غيّر الموديل';

  @override
  String get cloHowMany => 'كم قطعة إجت من كل مقاس؟';

  @override
  String get cloHowManyNote => 'اترك الخانة فاضية إذا ما إجا منه';

  @override
  String cloTotalPieces(int count) {
    return 'المجموع: $count قطعة';
  }

  @override
  String get cloReceiveButton => 'موديل بمقاسات';

  @override
  String get cloPrintLabelsForDelivery => 'اطبع ملصقات البضاعة';

  @override
  String get cloCatMen => 'رجالي';

  @override
  String get cloCatWomen => 'نسائي';

  @override
  String get cloCatKids => 'أطفال';

  @override
  String get cloCatShoes => 'أحذية';

  @override
  String get cloCatAccessories => 'إكسسوارات';

  @override
  String get cloSeasonSummer => 'صيفي';

  @override
  String get cloSeasonWinter => 'شتوي';

  @override
  String get cloSeasonAll => 'كل المواسم';

  @override
  String get cloLabelsHeader => 'ملصقات الأسعار';

  @override
  String get cloLabelsNote => 'كل قطعة ملصق. غيّر العدد إذا بدك.';

  @override
  String cloLabelsPrint(int count) {
    return 'اطبع $count ملصق';
  }

  @override
  String cloLabelsTitle(int count) {
    return 'طباعة $count ملصق';
  }

  @override
  String get cloLabelsJob => 'ملصقات';

  @override
  String get cloLess => 'أقل';

  @override
  String get cloMore => 'أكثر';

  @override
  String get cloNoBarcodes => 'ما في باركود لمقاسات هالموديل';

  @override
  String get cloModelSaved => 'انحفظ الموديل بكل مقاساته';

  @override
  String get cloPrintLabels => 'اطبع ملصقات';

  @override
  String get cloEditModel => 'عدّل الموديل';

  @override
  String get cloEditModelNote => 'التعديل بيمشي على كل المقاسات والألوان';

  @override
  String get cloOnSale => 'عليه تصفية';

  @override
  String get cloMarkdown => 'تصفية';

  @override
  String get cloSave => 'احفظ';

  @override
  String get cloPriceLockedOnSale => 'عليه تصفية. أوقفها أول لتغيّر السعر.';

  @override
  String get cloMarkdownTitle => 'تصفية';

  @override
  String get cloMarkdownNote =>
      'نزّل السعر بنسبة. السعر الأصلي بيضل محفوظ وبترجعه بكبسة.';

  @override
  String get cloMarkdownApply => 'طبّق التصفية';

  @override
  String get cloMarkdownEnd => 'أوقف التصفية ورجّع السعر';

  @override
  String get cloMarkdownOn => 'التصفية على';

  @override
  String get cloThisModel => 'هالموديل';

  @override
  String get cloPercent => 'نسبة الخصم %';

  @override
  String get cloPercentRange => 'النسبة من 1 لـ 90';

  @override
  String get cloNewPrice => 'السعر الجديد';

  @override
  String cloMarkdownDone(int count) {
    return 'نزل السعر على $count قطعة';
  }

  @override
  String cloMarkdownEnded(int count) {
    return 'رجع السعر على $count قطعة';
  }

  @override
  String get cloReportTitle => 'تقرير الملابس';

  @override
  String get cloReportSub => 'الراكد، المقاسات الخالصة، والأكثر مبيعاً';

  @override
  String get cloSlowTitle => 'بضاعة راكدة';

  @override
  String get cloSlowNote =>
      'موديلات بالمحل ما انباع منها شي من فترة. مرشحة للتصفية.';

  @override
  String cloDaysNoSale(int days) {
    return '$days يوم';
  }

  @override
  String cloSlowEmpty(int days) {
    return 'ما في موديل واقف أكثر من $days يوم';
  }

  @override
  String cloSlowTied(int count) {
    return '$count موديل راكد، بسعر الشراء';
  }

  @override
  String cloSlowRow(int pieces, int days) {
    return '$pieces قطعة · بلا بيع من $days يوم';
  }

  @override
  String get cloBrokenTitle => 'مقاسات خلصت';

  @override
  String get cloBrokenNote =>
      'موديلات بتنباع وخلص منها مقاس. اطلبها قبل ما يروح الزبون.';

  @override
  String get cloBrokenEmpty => 'ما في موديل بيتباع وناقصه مقاس';

  @override
  String cloOutLabel(String label) {
    return '$label خلص';
  }

  @override
  String cloSoldIn30(int count) {
    return 'انباع $count قطعة بآخر 30 يوم';
  }

  @override
  String get cloTopTitle => 'الأكثر مبيعاً (30 يوم)';

  @override
  String get cloTopEmpty => 'ما انباع شي بآخر 30 يوم';

  @override
  String get cloExchange => 'استبدال';

  @override
  String cloExchangeCredit(int id, String amount) {
    return 'استبدال من فاتورة $id: للزبون $amount';
  }

  @override
  String get cloExchangePick => 'ضيف القطعة الجديدة للفاتورة';

  @override
  String cloExchangeTake(String amount) {
    return 'الفرق: خذ من الزبون $amount';
  }

  @override
  String cloExchangeGiveBack(String amount) {
    return 'الفرق: رجّع للزبون $amount';
  }

  @override
  String get cloExchangeHow =>
      'بالتطبيق: المرتجع انسجل، وسجّل دفع الفاتورة الجديدة كاملة. بالإيد: خذ أو رجّع الفرق بس.';

  @override
  String get cloExchangeDone => 'خلص الاستبدال';

  @override
  String get haseebDockOpen => 'افتح حسيب';

  @override
  String get haseebDockHelp => 'بدك مساعدة بهالخطوة؟';

  @override
  String get haseebDockHide => 'إخفاء';

  @override
  String get cloAllSections => 'كل الأقسام';

  @override
  String get cloCodeNewBody => 'استلام موديل بمقاساته، وهالباركود لمقاس منه';

  @override
  String get cloCodeExisting => 'مقاس من موديل موجود';

  @override
  String get cloCodeExistingBody => 'اختار الموديل والمقاس، وبصير ينطق فيه';

  @override
  String get cloCodeWhichModel => 'هالباركود لأي موديل؟';

  @override
  String get cloCodeWhichSize => 'اختار مقاس ولون هالباركود';

  @override
  String get cloFactoryTitle => 'باركود المصنع';

  @override
  String get cloFactoryNote =>
      'القطع عليها باركود؟ امسحه لكل مقاس وبينطق فيه على الكاشير. اللي بلا باركود بنطبعله ملصق.';

  @override
  String get cloFactoryScan => 'امسح';

  @override
  String get cloFactoryPending => 'الباركود اللي مسحته لأي مقاس؟';

  @override
  String get cloFactoryThis => 'هاد';

  @override
  String get cloFactoryPickPending => 'اختار مقاس الباركود اللي مسحته';

  @override
  String cloFactoryTaken(String name) {
    return 'هالباركود لـ «$name» بالمحل';
  }

  @override
  String get cloFactoryTwice => 'هالباركود ممسوح لمقاس تاني';

  @override
  String get cloFactoryNeedQty => 'اكتب الكميات أول، وبعدين امسح الباركود';

  @override
  String get cloFactoryRemove => 'شيل الباركود';

  @override
  String cloFactoryFailed(String label, String reason) {
    return 'ما انحفظ باركود $label: $reason';
  }

  @override
  String get iosStoreInactiveTitle => 'أقسام المتجر غير مفعّلة الآن';

  @override
  String get iosDataSafe =>
      'بياناتك محفوظة كما هي: الزبائن والديون والمبيعات والمخزن.';

  @override
  String get iosHowTo => 'عندما يُفعَّل متجرك اضغط «تحقق من جديد» لتعود إليه.';

  @override
  String get iosStillInactive => 'لم يُفعَّل المتجر بعد.';

  @override
  String get iosNotebookBanner => 'دفتر الديون مفتوح لك مجاناً.';

  @override
  String get iosRegisterHelper => 'ثلاث خطوات، ويصبح متجرك جاهزاً.';

  @override
  String get iosSupportTypeAccount => 'الحساب';

  @override
  String get asConsentTitle => 'قبل أن تسأل المساعد';

  @override
  String get asConsentLead =>
      'المساعد يعمل بخدمة Gemini من Google. عندما تستخدمه، ترسل حسبة إلى Google:';

  @override
  String get asConsentText =>
      'ما تكتبه أو تقوله للمساعد (يُرسل نصاً، والصوت لا يُرسل).';

  @override
  String get asConsentShopData =>
      'بيانات متجرك التي يحتاجها الجواب: أسماء الأصناف وأسعارها وكمياتها، ملخص المبيعات، أسماء الزبائن وأرقام جوالاتهم وديونهم، وأرصدة المورّدين.';

  @override
  String get asConsentGoogle =>
      'تعالج Google هذه البيانات وفق شروط Gemini API، وقد تستخدمها لتحسين خدماتها. لا يُرسل شيء قبل موافقتك، ولا ينفّذ المساعد أي عملية إلا بعد تأكيدك، وبقية حسبة تعمل بدون المساعد.';

  @override
  String get asConsentPrivacy => 'سياسة الخصوصية';

  @override
  String get asConsentAgree => 'موافق، استخدم المساعد';

  @override
  String get asConsentDecline => 'لا، شكراً';

  @override
  String get asConsentWithdraw => 'سحب موافقتي على إرسال البيانات إلى Google';

  @override
  String get asConsentWithdrawn =>
      'سُحبت الموافقة، ولن يُرسل شيء إلى Google. سنسألك من جديد إن فتحت المساعد.';
}
