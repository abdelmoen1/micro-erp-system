import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسبة'**
  String get appTitle;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get loading;

  /// No description provided for @guideTitle.
  ///
  /// In ar, this message translates to:
  /// **'دليل الاستخدام'**
  String get guideTitle;

  /// No description provided for @guideCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'جديد على حسبة؟'**
  String get guideCardTitle;

  /// No description provided for @guideCardBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب في دقيقتين: أضف صنفاً بالباركود، ثم بِعه في فاتورة.'**
  String get guideCardBody;

  /// No description provided for @guideStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدليل'**
  String get guideStart;

  /// No description provided for @guideLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get guideLater;

  /// No description provided for @guideStep.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {n} من {total}'**
  String guideStep(int n, int total);

  /// No description provided for @guideWelcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في حسبة'**
  String get guideWelcomeTitle;

  /// No description provided for @guideWelcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'سنجرب معاً أهم شيئين في المحل: إضافة صنف بالباركود، وعمل فاتورة بالباركود. كل ما تفعله هنا حقيقي ويُحفظ في متجرك.'**
  String get guideWelcomeBody;

  /// No description provided for @guideAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف صنفك الأول بالباركود'**
  String get guideAddTitle;

  /// No description provided for @guideAdd1.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «امسح صنفاً الآن» ووجّه الكاميرا إلى باركود أي صنف في محلك.'**
  String get guideAdd1;

  /// No description provided for @guideAdd2.
  ///
  /// In ar, this message translates to:
  /// **'إن كان الصنف معروفاً نملأ اسمه، وأنت تكتب السعر والكمية الموجودة.'**
  String get guideAdd2;

  /// No description provided for @guideAdd3.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «حفظ»، ثم ارجع لتكمل الدليل.'**
  String get guideAdd3;

  /// No description provided for @guideAddAction.
  ///
  /// In ar, this message translates to:
  /// **'امسح صنفاً الآن'**
  String get guideAddAction;

  /// No description provided for @guideAddDone.
  ///
  /// In ar, this message translates to:
  /// **'أضفت صنفك الأول. أحسنت!'**
  String get guideAddDone;

  /// No description provided for @guideSaleTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعمل فاتورتك الأولى بالباركود'**
  String get guideSaleTitle;

  /// No description provided for @guideSale1.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «افتح شاشة البيع» ثم امسح الصنف؛ يدخل السلة فوراً.'**
  String get guideSale1;

  /// No description provided for @guideSale2.
  ///
  /// In ar, this message translates to:
  /// **'امسح الصنف مرة ثانية لزيادة الكمية، أو امسح أصناف أخرى.'**
  String get guideSale2;

  /// No description provided for @guideSale3.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «إتمام البيع»، اختر نقداً أو ديناً على زبون، ثم احفظ الفاتورة.'**
  String get guideSale3;

  /// No description provided for @guideSaleAction.
  ///
  /// In ar, this message translates to:
  /// **'افتح شاشة البيع'**
  String get guideSaleAction;

  /// No description provided for @guideDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للعمل!'**
  String get guideDoneTitle;

  /// No description provided for @guideDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير في «المبيعات»، والديون في «الزبائن»، والمخزون في «المخزن». الإعدادات والدعم الفني في «المزيد»، ومنها تفتح هذا الدليل متى شئت.'**
  String get guideDoneBody;

  /// No description provided for @guideFinish.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ العمل'**
  String get guideFinish;

  /// No description provided for @guideNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get guideNext;

  /// No description provided for @guideSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ هذه الخطوة'**
  String get guideSkip;

  /// No description provided for @moreGuideSub.
  ///
  /// In ar, this message translates to:
  /// **'جرّب إضافة صنف وعمل فاتورة خطوة بخطوة'**
  String get moreGuideSub;

  /// No description provided for @moreSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم الفني'**
  String get moreSupport;

  /// No description provided for @moreSupportSub.
  ///
  /// In ar, this message translates to:
  /// **'أرسل شكوى أو اقتراحاً لفريق حسبة'**
  String get moreSupportSub;

  /// No description provided for @supportType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الدعم'**
  String get supportType;

  /// No description provided for @supportTypeTechnical.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة تقنية'**
  String get supportTypeTechnical;

  /// No description provided for @supportTypeAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والاشتراك'**
  String get supportTypeAccount;

  /// No description provided for @supportTypeSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get supportTypeSuggestion;

  /// No description provided for @supportTypeOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get supportTypeOther;

  /// No description provided for @supportSubject.
  ///
  /// In ar, this message translates to:
  /// **'موضوع المشكلة'**
  String get supportSubject;

  /// No description provided for @phSupportSubject.
  ///
  /// In ar, this message translates to:
  /// **'بكلمات قليلة، مثل: الطابعة لا تطبع الإيصال'**
  String get phSupportSubject;

  /// No description provided for @supportDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المشكلة'**
  String get supportDetails;

  /// No description provided for @phSupportDetails.
  ///
  /// In ar, this message translates to:
  /// **'ماذا حدث، وأين، ومتى؟ كلما كتبت أكثر ساعدناك أسرع'**
  String get phSupportDetails;

  /// No description provided for @supportSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الشكوى'**
  String get supportSend;

  /// No description provided for @supportSent.
  ///
  /// In ar, this message translates to:
  /// **'وصلت شكواك إلى فريق حسبة، وسنرد عليك هنا.'**
  String get supportSent;

  /// No description provided for @supportTypeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع الدعم.'**
  String get supportTypeRequired;

  /// No description provided for @supportSubjectRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب موضوع المشكلة.'**
  String get supportSubjectRequired;

  /// No description provided for @supportDetailsRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تفاصيل المشكلة.'**
  String get supportDetailsRequired;

  /// No description provided for @supportMine.
  ///
  /// In ar, this message translates to:
  /// **'شكاواي'**
  String get supportMine;

  /// No description provided for @supportNone.
  ///
  /// In ar, this message translates to:
  /// **'لم ترسل أي شكوى بعد.'**
  String get supportNone;

  /// No description provided for @supportStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'جديدة'**
  String get supportStatusOpen;

  /// No description provided for @supportStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get supportStatusInProgress;

  /// No description provided for @supportStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get supportStatusClosed;

  /// No description provided for @supportReply.
  ///
  /// In ar, this message translates to:
  /// **'رد فريق حسبة'**
  String get supportReply;

  /// No description provided for @supportLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الشكاوى. تحقق من الاتصال ثم أعد المحاولة.'**
  String get supportLoadError;

  /// No description provided for @phBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الرقم تحت خطوط الباركود على العبوة'**
  String get phBarcode;

  /// No description provided for @phOpeningStock.
  ///
  /// In ar, this message translates to:
  /// **'كم عندك منه على الرف الآن'**
  String get phOpeningStock;

  /// No description provided for @phPackSize.
  ///
  /// In ar, this message translates to:
  /// **'كم قطعة في الكرتونة'**
  String get phPackSize;

  /// No description provided for @phPackPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكرتونة كاملة للزبون'**
  String get phPackPrice;

  /// No description provided for @phAddQty.
  ///
  /// In ar, this message translates to:
  /// **'كم وصلك من هذه البضاعة'**
  String get phAddQty;

  /// No description provided for @phReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب تغيير المخزون، مثل: بضاعة واردة'**
  String get phReason;

  /// No description provided for @phAdjustQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية حسب نوع التعديل المختار أعلاه'**
  String get phAdjustQty;

  /// No description provided for @phStoreName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الذي يظهر أعلى الإيصال'**
  String get phStoreName;

  /// No description provided for @phAddress.
  ///
  /// In ar, this message translates to:
  /// **'الشارع أو أقرب معلم، يظهر على الإيصال'**
  String get phAddress;

  /// No description provided for @phArea.
  ///
  /// In ar, this message translates to:
  /// **'المدينة أو المنطقة، مثل: نابلس'**
  String get phArea;

  /// No description provided for @phCurrentPw.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور التي تدخل بها الآن'**
  String get phCurrentPw;

  /// No description provided for @phConfirmPw.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور الجديدة مرة ثانية'**
  String get phConfirmPw;

  /// No description provided for @phLoginPw.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور حسابك'**
  String get phLoginPw;

  /// No description provided for @phRegStoreName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المحل كما يعرفه الزبائن'**
  String get phRegStoreName;

  /// No description provided for @phOwnerName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك الكامل'**
  String get phOwnerName;

  /// No description provided for @phStreet.
  ///
  /// In ar, this message translates to:
  /// **'الشارع أو أقرب معلم'**
  String get phStreet;

  /// No description provided for @phPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم جوالك، مثل 0599123456'**
  String get phPhone;

  /// No description provided for @phCustomerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الزبون كما تناديه'**
  String get phCustomerName;

  /// No description provided for @phPaidNow.
  ///
  /// In ar, this message translates to:
  /// **'كم دفع الزبون الآن بالشيكل'**
  String get phPaidNow;

  /// No description provided for @phPayAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الذي دفعه الزبون بالشيكل'**
  String get phPayAmount;

  /// No description provided for @phVoidReason.
  ///
  /// In ar, this message translates to:
  /// **'لماذا تُلغى هذه الفاتورة'**
  String get phVoidReason;

  /// No description provided for @splashTagline.
  ///
  /// In ar, this message translates to:
  /// **'دفتر متجرك، في جيبك'**
  String get splashTagline;

  /// No description provided for @splashSubline.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات والديون والمخزن في مكان واحد'**
  String get splashSubline;

  /// No description provided for @splashChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الجلسة'**
  String get splashChecking;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginHelper.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بيانات حسابك في المتجر'**
  String get loginHelper;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get hidePassword;

  /// No description provided for @showPasswordA11y.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPasswordA11y;

  /// No description provided for @hidePasswordA11y.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePasswordA11y;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// No description provided for @loginSubmitting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الدخول…'**
  String get loginSubmitting;

  /// No description provided for @passwordRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get passwordRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال أو كلمة المرور غير صحيحة.'**
  String get invalidCredentials;

  /// No description provided for @tooManyAttempts.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. يمكنك المحاولة بعد'**
  String get tooManyAttempts;

  /// No description provided for @loginButtonWait.
  ///
  /// In ar, this message translates to:
  /// **'انتظر {time}'**
  String loginButtonWait(String time);

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تحقق من الإنترنت ثم أعد المحاولة.'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في الخادم. أعد المحاولة بعد قليل.'**
  String get serverError;

  /// No description provided for @serverReference.
  ///
  /// In ar, this message translates to:
  /// **'رمز المرجع: {reference}'**
  String serverReference(String reference);

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل الدخول للمتابعة.'**
  String get sessionExpired;

  /// No description provided for @accountInactive.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب موقوف. تواصل مع مالك المتجر لإعادة تفعيله.'**
  String get accountInactive;

  /// No description provided for @storeRequired.
  ///
  /// In ar, this message translates to:
  /// **'الحساب غير مرتبط بمتجر. تواصل مع الدعم لربط حسابك بمتجر.'**
  String get storeRequired;

  /// No description provided for @platformAdminOnWeb.
  ///
  /// In ar, this message translates to:
  /// **'هذا حساب إدارة المنصة، وليس له متجر. افتح لوحة إدارة المنصة من موقع حسبة على الحاسوب.'**
  String get platformAdminOnWeb;

  /// No description provided for @forbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك صلاحية لهذا الإجراء.'**
  String get forbidden;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabPos.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get tabPos;

  /// No description provided for @tabCustomers.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get tabCustomers;

  /// No description provided for @tabProducts.
  ///
  /// In ar, this message translates to:
  /// **'المخزن'**
  String get tabProducts;

  /// No description provided for @tabMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get tabMore;

  /// No description provided for @sellA11y.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get sellA11y;

  /// No description provided for @sellCurrentA11y.
  ///
  /// In ar, this message translates to:
  /// **'بيع — أنت في شاشة البيع'**
  String get sellCurrentA11y;

  /// No description provided for @online.
  ///
  /// In ar, this message translates to:
  /// **'متصل'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In ar, this message translates to:
  /// **'غير متصل'**
  String get offline;

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — البيع يحتاج إلى الإنترنت'**
  String get offlineBanner;

  /// No description provided for @placeholderHome.
  ///
  /// In ar, this message translates to:
  /// **'لوحة اليوم — شاشة هبوط المالك والمدير'**
  String get placeholderHome;

  /// No description provided for @placeholderCustomers.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الزبائن'**
  String get placeholderCustomers;

  /// No description provided for @placeholderProducts.
  ///
  /// In ar, this message translates to:
  /// **'المخزن والأصناف اللي قرّبت تخلص'**
  String get placeholderProducts;

  /// No description provided for @placeholderPos.
  ///
  /// In ar, this message translates to:
  /// **'سلة البيع — شاشة هبوط الموظف'**
  String get placeholderPos;

  /// No description provided for @placeholderBody.
  ///
  /// In ar, this message translates to:
  /// **'محتوى هذه الشاشة يُصمَّم في S4 (US-1508). هنا يظهر فقط إطار التطبيق: الرأس، حالة الاتصال، وشريط التنقل.'**
  String get placeholderBody;

  /// No description provided for @placeholderPosBody.
  ///
  /// In ar, this message translates to:
  /// **'المسح والسلة والدفع تُبنى في مرحلة لاحقة (S5). هنا يظهر فقط إطار التطبيق.'**
  String get placeholderPosBody;

  /// No description provided for @roleOwner.
  ///
  /// In ar, this message translates to:
  /// **'مالك'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In ar, this message translates to:
  /// **'مدير'**
  String get roleManager;

  /// No description provided for @roleEmployee.
  ///
  /// In ar, this message translates to:
  /// **'موظف'**
  String get roleEmployee;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'ستحتاج إلى رقم الجوال وكلمة المرور للدخول مجدداً.'**
  String get logoutConfirmBody;

  /// No description provided for @stay.
  ///
  /// In ar, this message translates to:
  /// **'البقاء'**
  String get stay;

  /// No description provided for @homeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTodaySales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم'**
  String get homeTodaySales;

  /// No description provided for @homeInvoicesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا فواتير بعد} =1{فاتورة واحدة} =2{فاتورتان} few{{count} فواتير} other{{count} فاتورة}}'**
  String homeInvoicesCount(int count);

  /// No description provided for @homeCash.
  ///
  /// In ar, this message translates to:
  /// **'نقدي'**
  String get homeCash;

  /// No description provided for @homeCredit.
  ///
  /// In ar, this message translates to:
  /// **'آجل (دين)'**
  String get homeCredit;

  /// No description provided for @homeCollectedToday.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل اليوم'**
  String get homeCollectedToday;

  /// No description provided for @homeOutstandingDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون مستحقة'**
  String get homeOutstandingDebts;

  /// No description provided for @homeCustomersWithDebt.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا زبائن مدينون} =1{زبون واحد مدين} =2{زبونان مدينان} few{{count} زبائن مدينون} other{{count} زبون مدين}}'**
  String homeCustomersWithDebt(int count);

  /// No description provided for @homeShortcuts.
  ///
  /// In ar, this message translates to:
  /// **'اختصارات'**
  String get homeShortcuts;

  /// No description provided for @homeNewSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع جديد'**
  String get homeNewSale;

  /// No description provided for @homeRecentInvoices.
  ///
  /// In ar, this message translates to:
  /// **'آخر فواتير اليوم'**
  String get homeRecentInvoices;

  /// No description provided for @homeNoInvoices.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير اليوم بعد'**
  String get homeNoInvoices;

  /// No description provided for @homeNoInvoicesBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول عملية بيع من زر «بيع» في الأسفل.'**
  String get homeNoInvoicesBody;

  /// No description provided for @homeWalkIn.
  ///
  /// In ar, this message translates to:
  /// **'زبون نقدي'**
  String get homeWalkIn;

  /// No description provided for @homeLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل لوحة اليوم.'**
  String get homeLoadError;

  /// No description provided for @currencySymbol.
  ///
  /// In ar, this message translates to:
  /// **'₪'**
  String get currencySymbol;

  /// No description provided for @scanEntryTitle.
  ///
  /// In ar, this message translates to:
  /// **'عرض بيانات صنف'**
  String get scanEntryTitle;

  /// No description provided for @scanEntryBody.
  ///
  /// In ar, this message translates to:
  /// **'الاسم والسعر والمخزون. للعرض فقط، لا يُضاف إلى بيع.'**
  String get scanEntryBody;

  /// No description provided for @scanBarcode.
  ///
  /// In ar, this message translates to:
  /// **'مسح باركود'**
  String get scanBarcode;

  /// No description provided for @scanCloseA11y.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الماسح والرجوع إلى البيع'**
  String get scanCloseA11y;

  /// No description provided for @scanTorchOnA11y.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الإضاءة'**
  String get scanTorchOnA11y;

  /// No description provided for @scanTorchOffA11y.
  ///
  /// In ar, this message translates to:
  /// **'إطفاء الإضاءة'**
  String get scanTorchOffA11y;

  /// No description provided for @scanInstruction.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الباركود داخل الإطار'**
  String get scanInstruction;

  /// No description provided for @scanRead.
  ///
  /// In ar, this message translates to:
  /// **'تمت القراءة'**
  String get scanRead;

  /// No description provided for @scanPaused.
  ///
  /// In ar, this message translates to:
  /// **'المسح متوقف'**
  String get scanPaused;

  /// No description provided for @scanSearchingCode.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث عن باركود…'**
  String get scanSearchingCode;

  /// No description provided for @scanSearchingProduct.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث عن الصنف…'**
  String get scanSearchingProduct;

  /// No description provided for @scanHintTitle.
  ///
  /// In ar, this message translates to:
  /// **'صعب القراءة؟'**
  String get scanHintTitle;

  /// No description provided for @scanHintBody.
  ///
  /// In ar, this message translates to:
  /// **'قرّب الباركود ببطء، أمِل الصنف لتجنب اللمعان، وشغّل الإضاءة. أو أدخله يدويًا.'**
  String get scanHintBody;

  /// No description provided for @scanManual.
  ///
  /// In ar, this message translates to:
  /// **'إدخال الباركود يدويًا'**
  String get scanManual;

  /// No description provided for @scanFound.
  ///
  /// In ar, this message translates to:
  /// **'لقينا الصنف'**
  String get scanFound;

  /// No description provided for @scanPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر البيع'**
  String get scanPrice;

  /// No description provided for @scanStock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الموجودة'**
  String get scanStock;

  /// No description provided for @scanBarcodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get scanBarcodeLabel;

  /// No description provided for @scanAnother.
  ///
  /// In ar, this message translates to:
  /// **'امسح صنف ثاني'**
  String get scanAnother;

  /// No description provided for @scanBackToSale.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع إلى البيع'**
  String get scanBackToSale;

  /// No description provided for @scanNotFoundTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما في صنف بهذا الباركود'**
  String get scanNotFoundTitle;

  /// No description provided for @scanNotFoundBody.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من الرقم أو امسحه مرة أخرى.'**
  String get scanNotFoundBody;

  /// No description provided for @scanAgain.
  ///
  /// In ar, this message translates to:
  /// **'مسح مرة أخرى'**
  String get scanAgain;

  /// No description provided for @scanDeniedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن المسح بدون الكاميرا'**
  String get scanDeniedTitle;

  /// No description provided for @scanDeniedBody.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج حِسبة إلى الكاميرا لقراءة الباركود فقط أثناء المسح. يمكنك السماح الآن أو إدخال الرقم يدويًا.'**
  String get scanDeniedBody;

  /// No description provided for @scanAllowCamera.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالكاميرا'**
  String get scanAllowCamera;

  /// No description provided for @scanBlockedBody.
  ///
  /// In ar, this message translates to:
  /// **'إذن الكاميرا مرفوض. فعّله من إعدادات الهاتف لقراءة الباركود، أو أدخل الرقم يدويًا.'**
  String get scanBlockedBody;

  /// No description provided for @scanBlockedPath.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات ← التطبيقات ← حِسبة ← الأذونات ←'**
  String get scanBlockedPath;

  /// No description provided for @scanBlockedPathCamera.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا'**
  String get scanBlockedPathCamera;

  /// No description provided for @scanBlockedPathAllow.
  ///
  /// In ar, this message translates to:
  /// **'← السماح أثناء استخدام التطبيق'**
  String get scanBlockedPathAllow;

  /// No description provided for @scanOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get scanOpenSettings;

  /// No description provided for @manualLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الباركود'**
  String get manualLabel;

  /// No description provided for @manualHint.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام كما تظهر تحت خطوط الباركود'**
  String get manualHint;

  /// No description provided for @manualHelper.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الأرقام كما تظهر تحت خطوط الباركود.'**
  String get manualHelper;

  /// No description provided for @manualEmpty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الباركود'**
  String get manualEmpty;

  /// No description provided for @manualSubmit.
  ///
  /// In ar, this message translates to:
  /// **'عرض الصنف'**
  String get manualSubmit;

  /// No description provided for @manualCancelA11y.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الإدخال اليدوي'**
  String get manualCancelA11y;

  /// No description provided for @lookupFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض الصنف'**
  String get lookupFailedTitle;

  /// No description provided for @lookupSavedForRetry.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ لإعادة المحاولة.'**
  String get lookupSavedForRetry;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @backWord.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get backWord;

  /// No description provided for @searchByName.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم'**
  String get searchByName;

  /// No description provided for @scanShort.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get scanShort;

  /// No description provided for @totalWord.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get totalWord;

  /// No description provided for @payButton.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get payButton;

  /// No description provided for @linesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا أصناف} =1{صنف واحد} =2{صنفان} few{{count} أصناف} many{{count} صنفاً} other{{count} صنف}}'**
  String linesCount(int count);

  /// No description provided for @scanLookingUp.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث عن الصنف…'**
  String get scanLookingUp;

  /// No description provided for @barcodeWord.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get barcodeWord;

  /// No description provided for @scanAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف إلى السلة'**
  String get scanAdded;

  /// No description provided for @scanIncremented.
  ///
  /// In ar, this message translates to:
  /// **'+1 · {name}'**
  String scanIncremented(String name);

  /// No description provided for @scanQuantityNow.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الآن {quantity}'**
  String scanQuantityNow(String quantity);

  /// No description provided for @scanAddedWeighed.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف بالوزن'**
  String get scanAddedWeighed;

  /// No description provided for @scanDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'قراءة مكررة — لم تُضف'**
  String get scanDuplicate;

  /// No description provided for @scanDuplicateBody.
  ///
  /// In ar, this message translates to:
  /// **'الباركود نفسه خلال 1.5 ثانية. امسح مجدداً بعد لحظة لإضافة قطعة.'**
  String get scanDuplicateBody;

  /// No description provided for @scanUnknown.
  ///
  /// In ar, this message translates to:
  /// **'باركود غير معروف'**
  String get scanUnknown;

  /// No description provided for @scanUnknownBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد صنف بهذا الرقم في متجرك:'**
  String get scanUnknownBody;

  /// No description provided for @scanLookupFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر البحث عن الصنف'**
  String get scanLookupFailed;

  /// No description provided for @scanLookupFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال ثم أعد المحاولة.'**
  String get scanLookupFailedBody;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'امسح أول صنف لتبدأ'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أو ابحث عنه بالاسم. البضاعة بالوزن تفتح شاشة إدخال الوزن.'**
  String get cartEmptyBody;

  /// No description provided for @unitChipPiece.
  ///
  /// In ar, this message translates to:
  /// **'قطعة'**
  String get unitChipPiece;

  /// No description provided for @unitChipWeighed.
  ///
  /// In ar, this message translates to:
  /// **'بالوزن'**
  String get unitChipWeighed;

  /// No description provided for @pieceWord.
  ///
  /// In ar, this message translates to:
  /// **'قطعة'**
  String get pieceWord;

  /// No description provided for @piecesWord.
  ///
  /// In ar, this message translates to:
  /// **'قطع'**
  String get piecesWord;

  /// No description provided for @kgShort.
  ///
  /// In ar, this message translates to:
  /// **'كغ'**
  String get kgShort;

  /// No description provided for @gramShort.
  ///
  /// In ar, this message translates to:
  /// **'غ'**
  String get gramShort;

  /// No description provided for @justNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get justNew;

  /// No description provided for @justIncremented.
  ///
  /// In ar, this message translates to:
  /// **'+1 الآن'**
  String get justIncremented;

  /// No description provided for @justAddedWeighed.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف الآن'**
  String get justAddedWeighed;

  /// No description provided for @editWeightOf.
  ///
  /// In ar, this message translates to:
  /// **'تعديل وزن {name}'**
  String editWeightOf(String name);

  /// No description provided for @removeItem.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name}'**
  String removeItem(String name);

  /// No description provided for @decreaseItem.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص {name}'**
  String decreaseItem(String name);

  /// No description provided for @increaseItem.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {name}'**
  String increaseItem(String name);

  /// No description provided for @lineStockNote.
  ///
  /// In ar, this message translates to:
  /// **'المخزون المسجّل {stock} فقط — قلّل الكمية أو اجرده قبل الدفع'**
  String lineStockNote(String stock);

  /// No description provided for @stockWord.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get stockWord;

  /// No description provided for @weightTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الوزن'**
  String get weightTitle;

  /// No description provided for @weightTitleEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوزن'**
  String get weightTitleEdit;

  /// No description provided for @perKg.
  ///
  /// In ar, this message translates to:
  /// **'لكل كغ'**
  String get perKg;

  /// No description provided for @unitKilogram.
  ///
  /// In ar, this message translates to:
  /// **'كيلوغرام'**
  String get unitKilogram;

  /// No description provided for @unitGram.
  ///
  /// In ar, this message translates to:
  /// **'غرام'**
  String get unitGram;

  /// No description provided for @priceWord.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get priceWord;

  /// No description provided for @gramsEquals.
  ///
  /// In ar, this message translates to:
  /// **'= {kg} كغ'**
  String gramsEquals(String kg);

  /// No description provided for @weightHintKg.
  ///
  /// In ar, this message translates to:
  /// **'حتى 3 منازل عشرية (1 غ). مثال: 0.750'**
  String get weightHintKg;

  /// No description provided for @weightHintGram.
  ///
  /// In ar, this message translates to:
  /// **'بالغرام، أرقام صحيحة فقط'**
  String get weightHintGram;

  /// No description provided for @weightErrorZero.
  ///
  /// In ar, this message translates to:
  /// **'أدخل وزناً أكبر من صفر'**
  String get weightErrorZero;

  /// No description provided for @weightErrorTooBig.
  ///
  /// In ar, this message translates to:
  /// **'الوزن أكبر من المسموح'**
  String get weightErrorTooBig;

  /// No description provided for @weightCtaEmpty.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الوزن للإضافة'**
  String get weightCtaEmpty;

  /// No description provided for @weightCtaAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة {kg} كغ ·'**
  String weightCtaAdd(String kg);

  /// No description provided for @weightCtaUpdate.
  ///
  /// In ar, this message translates to:
  /// **'تحديث · {kg} كغ ·'**
  String weightCtaUpdate(String kg);

  /// No description provided for @removeFromCart.
  ///
  /// In ar, this message translates to:
  /// **'حذف من السلة'**
  String get removeFromCart;

  /// No description provided for @keyBackspace.
  ///
  /// In ar, this message translates to:
  /// **'حذف آخر رقم'**
  String get keyBackspace;

  /// No description provided for @keyDecimal.
  ///
  /// In ar, this message translates to:
  /// **'فاصلة عشرية'**
  String get keyDecimal;

  /// No description provided for @productSearchTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث عن صنف'**
  String get productSearchTitle;

  /// No description provided for @productSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الصنف أو الباركود'**
  String get productSearchHint;

  /// No description provided for @productSearchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في صنف بهذا الاسم'**
  String get productSearchEmpty;

  /// No description provided for @productSearchEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الكتابة. البضاعة تُضاف من لوحة الإدارة على الويب.'**
  String get productSearchEmptyBody;

  /// No description provided for @productSearchError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل البضاعة'**
  String get productSearchError;

  /// No description provided for @listErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال. البيع الحالي محفوظ كما هو.'**
  String get listErrorBody;

  /// No description provided for @checkoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get checkoutTitle;

  /// No description provided for @checkoutNotCreatedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُنشأ الفاتورة بعد'**
  String get checkoutNotCreatedYet;

  /// No description provided for @backToCart.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى السلة'**
  String get backToCart;

  /// No description provided for @showItems.
  ///
  /// In ar, this message translates to:
  /// **'عرض الأصناف'**
  String get showItems;

  /// No description provided for @hideItems.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الأصناف'**
  String get hideItems;

  /// No description provided for @editCart.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السلة'**
  String get editCart;

  /// No description provided for @saleModeLabel.
  ///
  /// In ar, this message translates to:
  /// **'طريقة البيع'**
  String get saleModeLabel;

  /// No description provided for @modeCash.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع كامل'**
  String get modeCash;

  /// No description provided for @modePartial.
  ///
  /// In ar, this message translates to:
  /// **'جزئي'**
  String get modePartial;

  /// No description provided for @modeCredit.
  ///
  /// In ar, this message translates to:
  /// **'دين'**
  String get modeCredit;

  /// No description provided for @paidNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المدفوع الآن'**
  String get paidNowLabel;

  /// No description provided for @paidHint.
  ///
  /// In ar, this message translates to:
  /// **'أكبر من صفر وأقل من الإجمالي {total}'**
  String paidHint(String total);

  /// No description provided for @paidErrorInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر، بخانتين عشريتين كحد أقصى.'**
  String get paidErrorInvalid;

  /// No description provided for @paidErrorNotBelowTotal.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع يساوي الإجمالي أو يزيد عليه. اختر «مدفوع كامل» بدلاً من «جزئي».'**
  String get paidErrorNotBelowTotal;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In ar, this message translates to:
  /// **'وسيلة الدفع'**
  String get paymentMethodLabel;

  /// No description provided for @methodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get methodCash;

  /// No description provided for @methodCredit.
  ///
  /// In ar, this message translates to:
  /// **'من رصيده'**
  String get methodCredit;

  /// No description provided for @methodJawwalPay.
  ///
  /// In ar, this message translates to:
  /// **'جوال باي'**
  String get methodJawwalPay;

  /// No description provided for @methodPalPay.
  ///
  /// In ar, this message translates to:
  /// **'بال باي'**
  String get methodPalPay;

  /// No description provided for @methodBankOfPalestine.
  ///
  /// In ar, this message translates to:
  /// **'بنك فلسطين'**
  String get methodBankOfPalestine;

  /// No description provided for @methodNone.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء'**
  String get methodNone;

  /// No description provided for @customerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الزبون'**
  String get customerLabel;

  /// No description provided for @optionalWord.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get optionalWord;

  /// No description provided for @requiredWord.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get requiredWord;

  /// No description provided for @balanceWord.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get balanceWord;

  /// No description provided for @limitWord.
  ///
  /// In ar, this message translates to:
  /// **'السقف'**
  String get limitWord;

  /// No description provided for @noLimitLong.
  ///
  /// In ar, this message translates to:
  /// **'بلا سقف دين'**
  String get noLimitLong;

  /// No description provided for @noLimitShort.
  ///
  /// In ar, this message translates to:
  /// **'بلا سقف'**
  String get noLimitShort;

  /// No description provided for @changeWord.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get changeWord;

  /// No description provided for @pickCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الزبون'**
  String get pickCustomer;

  /// No description provided for @addCustomerToInvoice.
  ///
  /// In ar, this message translates to:
  /// **'إضافة زبون إلى الفاتورة'**
  String get addCustomerToInvoice;

  /// No description provided for @customerRequiredPartial.
  ///
  /// In ar, this message translates to:
  /// **'اختر الزبون — البيع الجزئي يُسجَّل ديناً باسمه'**
  String get customerRequiredPartial;

  /// No description provided for @customerRequiredCredit.
  ///
  /// In ar, this message translates to:
  /// **'اختر الزبون — البيع بالدين يُسجَّل باسمه'**
  String get customerRequiredCredit;

  /// No description provided for @dueLabel.
  ///
  /// In ar, this message translates to:
  /// **'موعد السداد'**
  String get dueLabel;

  /// No description provided for @optionalParen.
  ///
  /// In ar, this message translates to:
  /// **'(اختياري)'**
  String get optionalParen;

  /// No description provided for @dueNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون موعد'**
  String get dueNone;

  /// No description provided for @dueWeek.
  ///
  /// In ar, this message translates to:
  /// **'بعد 7 أيام'**
  String get dueWeek;

  /// No description provided for @dueMonth.
  ///
  /// In ar, this message translates to:
  /// **'بعد 30 يوماً'**
  String get dueMonth;

  /// No description provided for @dueOn.
  ///
  /// In ar, this message translates to:
  /// **'الاستحقاق:'**
  String get dueOn;

  /// No description provided for @negativeStockTitle.
  ///
  /// In ar, this message translates to:
  /// **'الكمية أكثر من المخزون — عدّلها قبل الدفع'**
  String get negativeStockTitle;

  /// No description provided for @negativeStockRow.
  ///
  /// In ar, this message translates to:
  /// **'المسجّل {stock} · المطلوب {quantity}'**
  String negativeStockRow(String stock, String quantity);

  /// No description provided for @negativeStockBody.
  ///
  /// In ar, this message translates to:
  /// **'الكمية أكبر من المخزون المسجّل في النظام. سيتم البيع، وسيصبح المخزون سالباً ويظهر للمالك في قائمة مراجعة المخزون.'**
  String get negativeStockBody;

  /// No description provided for @limitBlockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاوز سقف الدين — لا يمكنك إتمام البيع'**
  String get limitBlockedTitle;

  /// No description provided for @limitBalanceNowOf.
  ///
  /// In ar, this message translates to:
  /// **'رصيد {name} الآن'**
  String limitBalanceNowOf(String name);

  /// No description provided for @limitThisSaleDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين هذا البيع'**
  String get limitThisSaleDebt;

  /// No description provided for @limitCeiling.
  ///
  /// In ar, this message translates to:
  /// **'سقف الدين'**
  String get limitCeiling;

  /// No description provided for @limitOverBy.
  ///
  /// In ar, this message translates to:
  /// **'الزيادة على السقف'**
  String get limitOverBy;

  /// No description provided for @limitServerBody.
  ///
  /// In ar, this message translates to:
  /// **'رفض الخادم البيع: رصيد {name} تغيّر منذ تحميل القائمة، والدين الجديد يتجاوز سقفه الآن. لم تُنشأ فاتورة.'**
  String limitServerBody(String name);

  /// No description provided for @limitBlockedHelp.
  ///
  /// In ar, this message translates to:
  /// **'زِد المبلغ المدفوع حتى لا يتجاوز الدين السقف، أو اطلب من المالك أو المدير إتمام البيع من حسابه.'**
  String get limitBlockedHelp;

  /// No description provided for @limitWarnTitle.
  ///
  /// In ar, this message translates to:
  /// **'سيتجاوز رصيد {name} سقف الدين'**
  String limitWarnTitle(String name);

  /// No description provided for @limitWarnBody.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد البيع {after} والسقف {limit} (زيادة {over}).'**
  String limitWarnBody(String after, String limit, String over);

  /// No description provided for @limitWarnHelp.
  ///
  /// In ar, this message translates to:
  /// **'لديك صلاحية التجاوز. ستُطلب منك موافقة صريحة، ويُسجَّل التجاوز باسمك.'**
  String get limitWarnHelp;

  /// No description provided for @submitOfflineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — لم يُرسَل البيع'**
  String get submitOfflineTitle;

  /// No description provided for @submitOfflineBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يصل الطلب إلى الخادم. تحقق من الإنترنت ثم أعد المحاولة. البيع لن يُسجَّل مرتين.'**
  String get submitOfflineBody;

  /// No description provided for @submitUncertainTitle.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الاتصال أثناء الحفظ — النتيجة غير مؤكدة'**
  String get submitUncertainTitle;

  /// No description provided for @submitUncertainBody.
  ///
  /// In ar, this message translates to:
  /// **'قد يكون البيع سُجّل أو لا. أعد المحاولة للتحقق: يُرسَل الطلب نفسه بالمفتاح نفسه، فلا يتكرر البيع. التعديل مقفل حتى يتأكد.'**
  String get submitUncertainBody;

  /// No description provided for @submitServerTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في الخادم — لم يُسجَّل البيع'**
  String get submitServerTitle;

  /// No description provided for @submitServerBody.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة بعد قليل. إن تكرر الخطأ، أعطِ رمز المرجع للدعم.'**
  String get submitServerBody;

  /// No description provided for @submitRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل البيع'**
  String get submitRejectedTitle;

  /// No description provided for @paidWord.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get paidWord;

  /// No description provided for @remainingWord.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get remainingWord;

  /// No description provided for @statusPaidFull.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع بالكامل'**
  String get statusPaidFull;

  /// No description provided for @statusPartialDebt.
  ///
  /// In ar, this message translates to:
  /// **'جزئي — يبقى ديناً'**
  String get statusPartialDebt;

  /// No description provided for @statusFullDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين كامل'**
  String get statusFullDebt;

  /// No description provided for @barLimitBlocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن المتابعة: الدين يتجاوز سقف الزبون'**
  String get barLimitBlocked;

  /// No description provided for @barPaidFull.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع بالكامل — لا دين'**
  String get barPaidFull;

  /// No description provided for @barDebtOn.
  ///
  /// In ar, this message translates to:
  /// **'سيُسجَّل دين {amount} على {name}'**
  String barDebtOn(String amount, String name);

  /// No description provided for @barDebtNoCustomer.
  ///
  /// In ar, this message translates to:
  /// **'سيبقى {amount} ديناً — اختر الزبون'**
  String barDebtNoCustomer(String amount);

  /// No description provided for @confirmSale.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البيع ·'**
  String get confirmSale;

  /// No description provided for @savingSale.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ حفظ البيع…'**
  String get savingSale;

  /// No description provided for @savingShort.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get savingShort;

  /// No description provided for @verifyAndRetry.
  ///
  /// In ar, this message translates to:
  /// **'التحقق وإعادة المحاولة'**
  String get verifyAndRetry;

  /// No description provided for @continueOverLimit.
  ///
  /// In ar, this message translates to:
  /// **'متابعة رغم تجاوز السقف…'**
  String get continueOverLimit;

  /// No description provided for @retrySale.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة ·'**
  String get retrySale;

  /// No description provided for @overrideTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد تجاوز سقف الدين'**
  String get overrideTitle;

  /// No description provided for @overrideBalanceNow.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get overrideBalanceNow;

  /// No description provided for @overrideBalanceAfter.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بعد البيع'**
  String get overrideBalanceAfter;

  /// No description provided for @overrideNote.
  ///
  /// In ar, this message translates to:
  /// **'بالموافقة يُنشأ البيع ويُسجَّل التجاوز في سجل التدقيق باسم {name} ({role}). إغلاق هذه النافذة لا يُتم البيع.'**
  String overrideNote(String name, String role);

  /// No description provided for @overrideForbidden.
  ///
  /// In ar, this message translates to:
  /// **'رفض الخادم التجاوز: حسابك لا يملك هذه الصلاحية الآن. لم يُسجَّل البيع.'**
  String get overrideForbidden;

  /// No description provided for @overrideBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع دون إتمام'**
  String get overrideBack;

  /// No description provided for @overrideConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على التجاوز وأؤكد البيع'**
  String get overrideConfirm;

  /// No description provided for @pickerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الزبون'**
  String get pickerTitle;

  /// No description provided for @pickerCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الاختيار'**
  String get pickerCancel;

  /// No description provided for @pickerSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو رقم الهاتف'**
  String get pickerSearchHint;

  /// No description provided for @pickerNeedsCustomer.
  ///
  /// In ar, this message translates to:
  /// **'البيع الجزئي أو بالدين يحتاج زبوناً لتسجيل الدين باسمه.'**
  String get pickerNeedsCustomer;

  /// No description provided for @pickerLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل الزبائن'**
  String get pickerLoading;

  /// No description provided for @pickerEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد زبون بهذا الاسم أو الرقم'**
  String get pickerEmpty;

  /// No description provided for @pickerEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الكتابة، أو أضفه زبوناً جديداً.'**
  String get pickerEmptyBody;

  /// No description provided for @pickerAddNamed.
  ///
  /// In ar, this message translates to:
  /// **'إضافة «{name}» زبوناً جديداً'**
  String pickerAddNamed(String name);

  /// No description provided for @pickerNewCustomer.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد'**
  String get pickerNewCustomer;

  /// No description provided for @pickerError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الزبائن'**
  String get pickerError;

  /// No description provided for @pickerErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال. البيع الحالي محفوظ كما هو.'**
  String get pickerErrorBody;

  /// No description provided for @pickerSkip.
  ///
  /// In ar, this message translates to:
  /// **'متابعة بدون زبون'**
  String get pickerSkip;

  /// No description provided for @owesWord.
  ///
  /// In ar, this message translates to:
  /// **'عليه'**
  String get owesWord;

  /// No description provided for @noDebtWord.
  ///
  /// In ar, this message translates to:
  /// **'لا دين'**
  String get noDebtWord;

  /// No description provided for @newCustomerTitle.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد'**
  String get newCustomerTitle;

  /// No description provided for @newCustomerName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الزبون'**
  String get newCustomerName;

  /// No description provided for @newCustomerPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get newCustomerPhone;

  /// No description provided for @newCustomerPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم جوال الزبون، 10 أرقام'**
  String get newCustomerPhoneHint;

  /// No description provided for @newCustomerNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الزبون'**
  String get newCustomerNameRequired;

  /// No description provided for @newCustomerPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف 10 أرقام ويبدأ بـ 0'**
  String get newCustomerPhoneInvalid;

  /// No description provided for @newCustomerSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ واختيار الزبون'**
  String get newCustomerSave;

  /// No description provided for @newCustomerBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع إلى البحث'**
  String get newCustomerBack;

  /// No description provided for @receiptDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم البيع'**
  String get receiptDoneTitle;

  /// No description provided for @receiptPaidWord.
  ///
  /// In ar, this message translates to:
  /// **'دُفع'**
  String get receiptPaidWord;

  /// No description provided for @receiptPaidTail.
  ///
  /// In ar, this message translates to:
  /// **'بالكامل'**
  String get receiptPaidTail;

  /// No description provided for @receiptDebtWord.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل دين'**
  String get receiptDebtWord;

  /// No description provided for @receiptDebtTail.
  ///
  /// In ar, this message translates to:
  /// **'على {name}'**
  String receiptDebtTail(String name);

  /// No description provided for @receiptVoidedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت الفاتورة'**
  String get receiptVoidedTitle;

  /// No description provided for @receiptInvoiceWord.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة'**
  String get receiptInvoiceWord;

  /// No description provided for @receiptVoidedTail.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة في السجل بحالة «ملغاة»'**
  String get receiptVoidedTail;

  /// No description provided for @receiptNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الفاتورة'**
  String get receiptNumber;

  /// No description provided for @receiptDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get receiptDate;

  /// No description provided for @receiptSeller.
  ///
  /// In ar, this message translates to:
  /// **'البائع'**
  String get receiptSeller;

  /// No description provided for @remainingAsDebt.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي ديناً'**
  String get remainingAsDebt;

  /// No description provided for @voidedStamp.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get voidedStamp;

  /// No description provided for @receiptNegativeNote.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل «{names}» بمخزون سالب، وأُضيف إلى قائمة مراجعة المخزون لدى المالك.'**
  String receiptNegativeNote(String names);

  /// No description provided for @receiptOverrideNote.
  ///
  /// In ar, this message translates to:
  /// **'تم تجاوز سقف دين {customer} بموافقة {user}. التجاوز مسجّل في سجل التدقيق.'**
  String receiptOverrideNote(String customer, String user);

  /// No description provided for @receiptReplayNote.
  ///
  /// In ar, this message translates to:
  /// **'تحققنا من الخادم: البيع مسجّل مرة واحدة فقط رغم انقطاع الاتصال.'**
  String get receiptReplayNote;

  /// No description provided for @receiptVoidedBy.
  ///
  /// In ar, this message translates to:
  /// **'أُلغيت بواسطة {name} · {time}'**
  String receiptVoidedBy(String name, String time);

  /// No description provided for @receiptVoidReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String receiptVoidReason(String reason);

  /// No description provided for @receiptVoidEffect.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد المخزون وأُلغي الدين المرتبط. الفاتورة باقية في السجل بحالة «ملغاة».'**
  String get receiptVoidEffect;

  /// No description provided for @newSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع جديد'**
  String get newSale;

  /// No description provided for @voidInvoiceEllipsis.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفاتورة…'**
  String get voidInvoiceEllipsis;

  /// No description provided for @voidTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفاتورة #{id}'**
  String voidTitle(int id);

  /// No description provided for @voidEffectsTitle.
  ///
  /// In ar, this message translates to:
  /// **'عند الإلغاء:'**
  String get voidEffectsTitle;

  /// No description provided for @voidEffectStock.
  ///
  /// In ar, this message translates to:
  /// **'تُعاد كميات الأصناف إلى المخزون.'**
  String get voidEffectStock;

  /// No description provided for @voidEffectDebt.
  ///
  /// In ar, this message translates to:
  /// **'يُلغى الدين المرتبط {amount} على {name}.'**
  String voidEffectDebt(String amount, String name);

  /// No description provided for @voidEffectKept.
  ///
  /// In ar, this message translates to:
  /// **'تبقى الفاتورة في السجل بحالة «ملغاة» ولا تُحذف.'**
  String get voidEffectKept;

  /// No description provided for @voidEffectFinal.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن الإلغاء.'**
  String get voidEffectFinal;

  /// No description provided for @voidReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء (مطلوب)'**
  String get voidReasonLabel;

  /// No description provided for @voidReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الإلغاء — يُحفظ في سجل التدقيق'**
  String get voidReasonRequired;

  /// No description provided for @voidBlocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إلغاء هذه الفاتورة: عليها دفعات لاحقة أو مرتجعات. استخدم «مرتجع» من إدارة المبيعات على الويب.'**
  String get voidBlocked;

  /// No description provided for @voidForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليست لديك صلاحية إلغاء الفواتير. الإلغاء للمالك أو المدير.'**
  String get voidForbidden;

  /// No description provided for @voidNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال — لم تُلغَ الفاتورة. أعد المحاولة.'**
  String get voidNetwork;

  /// No description provided for @voiding.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الإلغاء…'**
  String get voiding;

  /// No description provided for @voidConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الفاتورة نهائياً'**
  String get voidConfirm;

  /// No description provided for @custSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم أو الهاتف'**
  String get custSearchHint;

  /// No description provided for @custAdd.
  ///
  /// In ar, this message translates to:
  /// **'+ زبون'**
  String get custAdd;

  /// No description provided for @custSearchMin.
  ///
  /// In ar, this message translates to:
  /// **'اكتب حرفين أو أكثر للبحث.'**
  String get custSearchMin;

  /// No description provided for @custEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما في زبائن لسّا'**
  String get custEmptyTitle;

  /// No description provided for @custEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف زبائن الدين. البيع النقدي لا يحتاج زبوناً.'**
  String get custEmptyBody;

  /// No description provided for @custNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا زبون باسم «{query}»'**
  String custNoResults(String query);

  /// No description provided for @custNoResultsBody.
  ///
  /// In ar, this message translates to:
  /// **'أضفه الآن بالاسم والهاتف.'**
  String get custNoResultsBody;

  /// No description provided for @custAddNamed.
  ///
  /// In ar, this message translates to:
  /// **'إضافة «{name}»'**
  String custAddNamed(String name);

  /// No description provided for @custLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الزبائن. تحقق من الاتصال ثم أعد المحاولة.'**
  String get custLoadError;

  /// No description provided for @custOverdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get custOverdue;

  /// No description provided for @custInactive.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get custInactive;

  /// No description provided for @custRemaining.
  ///
  /// In ar, this message translates to:
  /// **'الباقي عليه'**
  String get custRemaining;

  /// No description provided for @custOverdueAmount.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {amount}'**
  String custOverdueAmount(String amount);

  /// No description provided for @custLimit.
  ///
  /// In ar, this message translates to:
  /// **'حد الدين {amount}'**
  String custLimit(String amount);

  /// No description provided for @custNoLimit.
  ///
  /// In ar, this message translates to:
  /// **'بلا حد للدين'**
  String get custNoLimit;

  /// No description provided for @custRecordPayment.
  ///
  /// In ar, this message translates to:
  /// **'قبض دفعة'**
  String get custRecordPayment;

  /// No description provided for @custCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصال بـ {phone}'**
  String custCall(String phone);

  /// No description provided for @custOpenDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون مفتوحة'**
  String get custOpenDebts;

  /// No description provided for @custNoOpenDebts.
  ///
  /// In ar, this message translates to:
  /// **'ما عليه ديون مفتوحة.'**
  String get custNoOpenDebts;

  /// No description provided for @custRecentPayments.
  ///
  /// In ar, this message translates to:
  /// **'آخر الدفعات'**
  String get custRecentPayments;

  /// No description provided for @custNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'ما في دفعات لسّا.'**
  String get custNoPayments;

  /// No description provided for @custDebtSale.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة #{id}'**
  String custDebtSale(int id);

  /// No description provided for @custDebtOpening.
  ///
  /// In ar, this message translates to:
  /// **'دين قديم'**
  String get custDebtOpening;

  /// No description provided for @custDue.
  ///
  /// In ar, this message translates to:
  /// **'استحقاق {date}'**
  String custDue(String date);

  /// No description provided for @custNoDue.
  ///
  /// In ar, this message translates to:
  /// **'بلا تاريخ استحقاق'**
  String get custNoDue;

  /// No description provided for @custStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get custStatusOpen;

  /// No description provided for @custReversed.
  ///
  /// In ar, this message translates to:
  /// **'معكوسة'**
  String get custReversed;

  /// No description provided for @custDetailError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل ملف الزبون.'**
  String get custDetailError;

  /// No description provided for @custInactiveNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الزبون موقوف: لا يظهر في البيع الجديد، ودفعاته مقبولة.'**
  String get custInactiveNote;

  /// No description provided for @custStatementPreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز الرابط…'**
  String get custStatementPreparing;

  /// No description provided for @custStatementError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تجهيز رابط الكشف. حاول مرة أخرى.'**
  String get custStatementError;

  /// No description provided for @custStatementMenu.
  ///
  /// In ar, this message translates to:
  /// **'رابط كشف الحساب'**
  String get custStatementMenu;

  /// No description provided for @custStatementRenew.
  ///
  /// In ar, this message translates to:
  /// **'تجديد رابط الكشف'**
  String get custStatementRenew;

  /// No description provided for @custStatementRenewBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتوقف الرابط المرسل سابقاً فوراً، وتحتاج أن ترسل الرابط الجديد للزبون.'**
  String get custStatementRenewBody;

  /// No description provided for @custStatementStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف رابط الكشف'**
  String get custStatementStop;

  /// No description provided for @custStatementStopBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يفتح الزبون كشفه من الرابط المرسل. يمكنك إرسال رابط جديد في أي وقت.'**
  String get custStatementStopBody;

  /// No description provided for @custStatementRenewed.
  ///
  /// In ar, this message translates to:
  /// **'جُدّد الرابط. أرسله للزبون من جديد.'**
  String get custStatementRenewed;

  /// No description provided for @custStatementStopped.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف رابط الكشف.'**
  String get custStatementStopped;

  /// No description provided for @custStatementSendSms.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الكشف برسالة SMS'**
  String get custStatementSendSms;

  /// No description provided for @custStatementSmsText.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {customer}، كشف حسابك من {store}: المستحق {total} شيكل. التفاصيل: {link}'**
  String custStatementSmsText(
    String customer,
    String store,
    String total,
    String link,
  );

  /// No description provided for @custStatementSmsHint.
  ///
  /// In ar, this message translates to:
  /// **'يفتح تطبيق الرسائل والرسالة جاهزة، وأنت من يضغط «إرسال».'**
  String get custStatementSmsHint;

  /// No description provided for @custStatementSmsNoPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الزبون لا يصلح للرسائل، فاكتب الرقم في تطبيق الرسائل.'**
  String get custStatementSmsNoPhone;

  /// No description provided for @custStatementSmsFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح تطبيق الرسائل على هذا الجوال.'**
  String get custStatementSmsFailed;

  /// No description provided for @notebookTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفتر الديون مفتوح مجاناً'**
  String get notebookTitle;

  /// No description provided for @notebookBody.
  ///
  /// In ar, this message translates to:
  /// **'تستطيع إضافة الزبائن وتسجيل ديونهم وتسديدها وإرسال كشف الحساب لهم. البيع والمخزن والموردون والتقارير غير مفعّلة لمتجرك الآن.'**
  String get notebookBody;

  /// No description provided for @notebookOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح دفتر الديون'**
  String get notebookOpen;

  /// No description provided for @notebookBanner.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الفترة التجريبية، ودفتر الديون ما زال مفتوحاً لك مجاناً.'**
  String get notebookBanner;

  /// No description provided for @trialDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{باقي يوم واحد من الفترة التجريبية} =2{باقي يومان من الفترة التجريبية} few{باقي {days} أيام من الفترة التجريبية} other{باقي {days} يوماً من الفترة التجريبية}}'**
  String trialDaysLeft(int days);

  /// No description provided for @trialEndsOn.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في {date}، وبعدها يبقى دفتر الديون مجانياً.'**
  String trialEndsOn(String date);

  /// No description provided for @payTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفعة من {name}'**
  String payTitle(String name);

  /// No description provided for @payAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get payAmount;

  /// No description provided for @payFull.
  ///
  /// In ar, this message translates to:
  /// **'كل الباقي'**
  String get payFull;

  /// No description provided for @payOther.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ آخر'**
  String get payOther;

  /// No description provided for @payRemainingNote.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي {amount}'**
  String payRemainingNote(String amount);

  /// No description provided for @payMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get payMethod;

  /// No description provided for @payNow.
  ///
  /// In ar, this message translates to:
  /// **'الباقي هلّأ'**
  String get payNow;

  /// No description provided for @payThis.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة'**
  String get payThis;

  /// No description provided for @payAfter.
  ///
  /// In ar, this message translates to:
  /// **'الباقي بعد الدفعة'**
  String get payAfter;

  /// No description provided for @payOldestFirst.
  ///
  /// In ar, this message translates to:
  /// **'تُوزَّع على الديون من الأقدم استحقاقاً.'**
  String get payOldestFirst;

  /// No description provided for @payConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد استلام {amount}'**
  String payConfirm(String amount);

  /// No description provided for @paySaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الدفعة…'**
  String get paySaving;

  /// No description provided for @payRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get payRetry;

  /// No description provided for @payUncertain.
  ///
  /// In ar, this message translates to:
  /// **'لم يصل رد الخادم، فلا نعرف إن سُجّلت الدفعة. اضغط «إعادة المحاولة»: تُرسل بنفس المفتاح فلن تُسجَّل مرتين.'**
  String get payUncertain;

  /// No description provided for @payInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً بخانتين عشريتين على الأكثر.'**
  String get payInvalid;

  /// No description provided for @payCreditNote.
  ///
  /// In ar, this message translates to:
  /// **'الزائد {amount} يبقى رصيداً للزبون عندك، ويُخصم من أول دين جديد عليه.'**
  String payCreditNote(String amount);

  /// No description provided for @payNoDebtNote.
  ///
  /// In ar, this message translates to:
  /// **'ما عليه دين: المبلغ كله يبقى رصيداً له عندك.'**
  String get payNoDebtNote;

  /// No description provided for @payCreditAfter.
  ///
  /// In ar, this message translates to:
  /// **'يصير رصيده عندك'**
  String get payCreditAfter;

  /// No description provided for @payDoneCredit.
  ///
  /// In ar, this message translates to:
  /// **'رصيد {name} عندك الآن {amount}'**
  String payDoneCredit(String name, String amount);

  /// No description provided for @custCreditTitle.
  ///
  /// In ar, this message translates to:
  /// **'رصيده عندك'**
  String get custCreditTitle;

  /// No description provided for @custCreditChip.
  ///
  /// In ar, this message translates to:
  /// **'له رصيد {amount}'**
  String custCreditChip(String amount);

  /// No description provided for @custCreditHint.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم وحده من أول دين جديد عليه.'**
  String get custCreditHint;

  /// No description provided for @custListCredit.
  ///
  /// In ar, this message translates to:
  /// **'له رصيد'**
  String get custListCredit;

  /// No description provided for @payNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد على هذا الزبون مبلغ متبقٍّ.'**
  String get payNothing;

  /// No description provided for @payDone.
  ///
  /// In ar, this message translates to:
  /// **'استُلمت {amount}'**
  String payDone(String amount);

  /// No description provided for @payDoneRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي على {name} الآن {amount}'**
  String payDoneRemaining(String name, String amount);

  /// No description provided for @payDoneButton.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get payDoneButton;

  /// No description provided for @prodSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم أو الباركود'**
  String get prodSearchHint;

  /// No description provided for @prodAdd.
  ///
  /// In ar, this message translates to:
  /// **'+ بضاعة'**
  String get prodAdd;

  /// No description provided for @prodFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get prodFilterAll;

  /// No description provided for @prodFilterLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفض'**
  String get prodFilterLow;

  /// No description provided for @prodFilterNegative.
  ///
  /// In ar, this message translates to:
  /// **'سالب'**
  String get prodFilterNegative;

  /// No description provided for @prodEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما في بضاعة لسّا'**
  String get prodEmptyTitle;

  /// No description provided for @prodEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'امسح رمز الصنف أو الباركود لإضافته بسرعة، أو استورد قائمتك من الويب.'**
  String get prodEmptyBody;

  /// No description provided for @prodNoResults.
  ///
  /// In ar, this message translates to:
  /// **'ما في بضاعة بهذا الاسم.'**
  String get prodNoResults;

  /// No description provided for @prodLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل البضاعة.'**
  String get prodLoadError;

  /// No description provided for @prodStockOk.
  ///
  /// In ar, this message translates to:
  /// **'متوفر'**
  String get prodStockOk;

  /// No description provided for @prodStockLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفض'**
  String get prodStockLow;

  /// No description provided for @prodStockOut.
  ///
  /// In ar, this message translates to:
  /// **'نفد'**
  String get prodStockOut;

  /// No description provided for @prodStockNegative.
  ///
  /// In ar, this message translates to:
  /// **'سالب'**
  String get prodStockNegative;

  /// No description provided for @prodPerPiece.
  ///
  /// In ar, this message translates to:
  /// **'قطعة'**
  String get prodPerPiece;

  /// No description provided for @prodPerKg.
  ///
  /// In ar, this message translates to:
  /// **'كغ'**
  String get prodPerKg;

  /// No description provided for @addTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صنف'**
  String get addTitle;

  /// No description provided for @addScan.
  ///
  /// In ar, this message translates to:
  /// **'مسح رمز QR أو الباركود'**
  String get addScan;

  /// No description provided for @addScanSub.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ ما في الرمز ونعبّئ الحقول'**
  String get addScanSub;

  /// No description provided for @addManual.
  ///
  /// In ar, this message translates to:
  /// **'إدخال يدوي'**
  String get addManual;

  /// No description provided for @addManualSub.
  ///
  /// In ar, this message translates to:
  /// **'للأصناف بلا رمز، مثل الموزون'**
  String get addManualSub;

  /// No description provided for @addChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الرمز…'**
  String get addChecking;

  /// No description provided for @addExistsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الصنف موجود'**
  String get addExistsTitle;

  /// No description provided for @addExistsBody.
  ///
  /// In ar, this message translates to:
  /// **'الباركود {code} مسجّل في متجرك. لن نضيفه مرة ثانية.'**
  String addExistsBody(String code);

  /// No description provided for @addScanAnother.
  ///
  /// In ar, this message translates to:
  /// **'مسح رمز آخر'**
  String get addScanAnother;

  /// No description provided for @addFromCode.
  ///
  /// In ar, this message translates to:
  /// **'من الرمز'**
  String get addFromCode;

  /// No description provided for @addBarcodeOnly.
  ///
  /// In ar, this message translates to:
  /// **'الرمز يحتوي الباركود فقط. أكمل الاسم والسعر.'**
  String get addBarcodeOnly;

  /// No description provided for @addReadFields.
  ///
  /// In ar, this message translates to:
  /// **'قرأنا من الرمز: {fields}. راجعها قبل الحفظ.'**
  String addReadFields(String fields);

  /// No description provided for @addFieldName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get addFieldName;

  /// No description provided for @addFieldBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get addFieldBarcode;

  /// No description provided for @addFieldPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get addFieldPrice;

  /// No description provided for @addFieldUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get addFieldUnit;

  /// No description provided for @addUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرمز لا يحتوي بيانات صنف. أدخل الصنف يدوياً؛ لن نستخدم محتواه.'**
  String get addUnreadable;

  /// No description provided for @addManualNote.
  ///
  /// In ar, this message translates to:
  /// **'إدخال يدوي. الاسم وسعر البيع مطلوبان.'**
  String get addManualNote;

  /// No description provided for @addLookupFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من وجود الصنف الآن؛ سنتحقق عند الحفظ.'**
  String get addLookupFailed;

  /// No description provided for @addFromCatalog.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف معروف في حسبة، فملأنا اسمه ووحدته. أدخل سعر البيع والتكلفة والكمية لمتجرك.'**
  String get addFromCatalog;

  /// No description provided for @formNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'صنف جديد'**
  String get formNewTitle;

  /// No description provided for @formName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الصنف'**
  String get formName;

  /// No description provided for @formNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: تمر مجهول 1 كغ'**
  String get formNameHint;

  /// No description provided for @formBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get formBarcode;

  /// No description provided for @formOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get formOptional;

  /// No description provided for @formSoldBy.
  ///
  /// In ar, this message translates to:
  /// **'يُباع'**
  String get formSoldBy;

  /// No description provided for @formByPiece.
  ///
  /// In ar, this message translates to:
  /// **'بالقطعة'**
  String get formByPiece;

  /// No description provided for @formByKg.
  ///
  /// In ar, this message translates to:
  /// **'بالوزن (كغ)'**
  String get formByKg;

  /// No description provided for @formPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر للزبون (سعر البيع)'**
  String get formPrice;

  /// No description provided for @formCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة الصنف عليك (سعر الشراء)'**
  String get formCost;

  /// No description provided for @formStock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الموجودة الآن'**
  String get formStock;

  /// No description provided for @formMin.
  ///
  /// In ar, this message translates to:
  /// **'نبّهني لمّا توصل الكمية إلى'**
  String get formMin;

  /// No description provided for @formNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الصنف.'**
  String get formNameRequired;

  /// No description provided for @formPriceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعراً صحيحاً.'**
  String get formPriceInvalid;

  /// No description provided for @formStockPiece.
  ///
  /// In ar, this message translates to:
  /// **'عدد صحيح للصنف بالقطعة.'**
  String get formStockPiece;

  /// No description provided for @formStockKg.
  ///
  /// In ar, this message translates to:
  /// **'حتى 3 خانات عشرية.'**
  String get formStockKg;

  /// No description provided for @formSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الصنف'**
  String get formSave;

  /// No description provided for @formSaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get formSaving;

  /// No description provided for @formNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ: لا اتصال بالخادم. بياناتك باقية في النموذج؛ أعد المحاولة.'**
  String get formNetwork;

  /// No description provided for @formForbidden.
  ///
  /// In ar, this message translates to:
  /// **'إضافة البضاعة للمالك أو المدير. اطلب من المالك إضافته.'**
  String get formForbidden;

  /// No description provided for @formFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ. حاول مرة أخرى.'**
  String get formFailed;

  /// No description provided for @savedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف «{name}»'**
  String savedTitle(String name);

  /// No description provided for @savedScanNext.
  ///
  /// In ar, this message translates to:
  /// **'امسح صنف ثاني'**
  String get savedScanNext;

  /// No description provided for @savedBack.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع للمخزن'**
  String get savedBack;

  /// No description provided for @homeAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباهك'**
  String get homeAttention;

  /// No description provided for @homeOverdueAlert.
  ///
  /// In ar, this message translates to:
  /// **'ديون متأخرة: {count}'**
  String homeOverdueAlert(int count);

  /// No description provided for @homeDueTodayAlert.
  ///
  /// In ar, this message translates to:
  /// **'مستحق اليوم: {count}'**
  String homeDueTodayAlert(int count);

  /// No description provided for @homeLowStockAlert.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة تحت الحد: {count}'**
  String homeLowStockAlert(int count);

  /// No description provided for @homeNegativeAlert.
  ///
  /// In ar, this message translates to:
  /// **'مخزون سالب للمراجعة: {count}'**
  String homeNegativeAlert(int count);

  /// No description provided for @homeAllClear.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء يحتاج انتباهك الآن.'**
  String get homeAllClear;

  /// No description provided for @homeCollections.
  ///
  /// In ar, this message translates to:
  /// **'التحصيلات'**
  String get homeCollections;

  /// No description provided for @homeCollectionsSplit.
  ///
  /// In ar, this message translates to:
  /// **'عند البيع {atSale} · ديون {repayments}'**
  String homeCollectionsSplit(String atSale, String repayments);

  /// No description provided for @loginNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get loginNoAccount;

  /// No description provided for @loginCreateStore.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء متجر جديد'**
  String get loginCreateStore;

  /// No description provided for @storeSuspended.
  ///
  /// In ar, this message translates to:
  /// **'حساب هذا المتجر موقوف. تواصل مع إدارة حسبة لإعادة تفعيله.'**
  String get storeSuspended;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء متجر جديد'**
  String get registerTitle;

  /// No description provided for @registerHelper.
  ///
  /// In ar, this message translates to:
  /// **'ثلاث خطوات، وتبدأ بفترة تجريبية مجانية 30 يوماً.'**
  String get registerHelper;

  /// No description provided for @registerStepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {current} من {total}'**
  String registerStepOf(int current, int total);

  /// No description provided for @registerStepStore.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get registerStepStore;

  /// No description provided for @registerStepStoreSub.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ باسم متجرك واسم صاحبه المسؤول عنه.'**
  String get registerStepStoreSub;

  /// No description provided for @registerStepContact.
  ///
  /// In ar, this message translates to:
  /// **'الموقع والتواصل'**
  String get registerStepContact;

  /// No description provided for @registerStepContactSub.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف والعنوان يظهران على إيصال الزبون.'**
  String get registerStepContactSub;

  /// No description provided for @registerStepAccount.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول'**
  String get registerStepAccount;

  /// No description provided for @registerStepAccountSub.
  ///
  /// In ar, this message translates to:
  /// **'اختر كلمة المرور التي تدخل بها إلى حسبة مع رقم جوالك.'**
  String get registerStepAccountSub;

  /// No description provided for @storeNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المتجر'**
  String get storeNameLabel;

  /// No description provided for @ownerNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم صاحب المتجر'**
  String get ownerNameLabel;

  /// No description provided for @storePhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get storePhoneLabel;

  /// No description provided for @cityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get cityLabel;

  /// No description provided for @cityHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المدينة'**
  String get cityHint;

  /// No description provided for @streetLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان (الشارع والمنطقة)'**
  String get streetLabel;

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get passwordConfirmLabel;

  /// No description provided for @passwordMinHint.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور للدخول، 8 أحرف على الأقل'**
  String get passwordMinHint;

  /// No description provided for @storeNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال اسم المتجر.'**
  String get storeNameRequired;

  /// No description provided for @ownerNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال اسم صاحب المتجر.'**
  String get ownerNameRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم جوالك.'**
  String get phoneRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال 10 أرقام يبدأ بـ 05، مثل 0599123456.'**
  String get phoneInvalid;

  /// No description provided for @cityRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار المدينة.'**
  String get cityRequired;

  /// No description provided for @streetRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال عنوان المتجر.'**
  String get streetRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور 8 أحرف على الأقل.'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'التأكيد لا يطابق كلمة المرور.'**
  String get passwordMismatch;

  /// No description provided for @phoneTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم مسجّل مسبقاً. سجّل الدخول، أو استخدم رقماً آخر.'**
  String get phoneTaken;

  /// No description provided for @registerFailedTaken.
  ///
  /// In ar, this message translates to:
  /// **'لم يُنشأ المتجر: رقم الجوال مستخدم.'**
  String get registerFailedTaken;

  /// No description provided for @registerFailedValidation.
  ///
  /// In ar, this message translates to:
  /// **'لم يُنشأ المتجر. راجع الحقول المعلّمة.'**
  String get registerFailedValidation;

  /// No description provided for @registerNetworkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. بياناتك باقية في النموذج، أعد المحاولة.'**
  String get registerNetworkError;

  /// No description provided for @registerServerError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ في الخادم ولم يُنشأ المتجر. أعد المحاولة بعد قليل.'**
  String get registerServerError;

  /// No description provided for @registerNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get registerNext;

  /// No description provided for @registerBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get registerBack;

  /// No description provided for @registerSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء المتجر'**
  String get registerSubmit;

  /// No description provided for @registerSubmitting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ إنشاء المتجر…'**
  String get registerSubmitting;

  /// No description provided for @registerHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟'**
  String get registerHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get registerSignIn;

  /// No description provided for @subscriptionTrialEndedTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الفترة التجريبية'**
  String get subscriptionTrialEndedTitle;

  /// No description provided for @subscriptionPaidEndedTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهى اشتراك متجرك'**
  String get subscriptionPaidEndedTitle;

  /// No description provided for @subscriptionEndedOn.
  ///
  /// In ar, this message translates to:
  /// **'متجر «{store}»، انتهت في {date}'**
  String subscriptionEndedOn(String store, String date);

  /// No description provided for @subscriptionDataSafe.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محفوظة كما هي: الزبائن والديون والمبيعات والمخزن. يعود كل شيء فور تفعيل الاشتراك.'**
  String get subscriptionDataSafe;

  /// No description provided for @subscriptionContactSupport.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم'**
  String get subscriptionContactSupport;

  /// No description provided for @subscriptionSupportMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، أحتاج مساعدة بخصوص متجر «{store}» على حسبة.\nالجوال: {phone}'**
  String subscriptionSupportMessage(String store, String phone);

  /// No description provided for @subscriptionWhatsappFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح واتساب. رقم الدعم: {number}'**
  String subscriptionWhatsappFailed(String number);

  /// No description provided for @subscriptionCheckAgain.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من جديد'**
  String get subscriptionCheckAgain;

  /// No description provided for @subscriptionChecking.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق…'**
  String get subscriptionChecking;

  /// No description provided for @subscriptionStillInactive.
  ///
  /// In ar, this message translates to:
  /// **'لم يُفعَّل الاشتراك بعد.'**
  String get subscriptionStillInactive;

  /// No description provided for @saleScanTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسح أصناف البيع'**
  String get saleScanTitle;

  /// No description provided for @saleScanKeepGoing.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا شغّالة: امسح الصنف اللي بعده'**
  String get saleScanKeepGoing;

  /// No description provided for @saleScanCloseA11y.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الكاميرا والعودة إلى السلة'**
  String get saleScanCloseA11y;

  /// No description provided for @cartPanelTitle.
  ///
  /// In ar, this message translates to:
  /// **'السلة'**
  String get cartPanelTitle;

  /// No description provided for @saleScanEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'وجّه الكاميرا إلى باركود الصنف. تبقى الكاميرا مفتوحة لتضيف البضاعة واحداً تلو الآخر.'**
  String get saleScanEmptyBody;

  /// No description provided for @completeSale.
  ///
  /// In ar, this message translates to:
  /// **'إتمام البيع'**
  String get completeSale;

  /// No description provided for @methodRecordOnly.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من وصول المبلغ إلى {method} قبل التأكيد؛ حسبة تسجّل الدفع فقط ولا تتحقق منه.'**
  String methodRecordOnly(String method);

  /// No description provided for @invTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة بضاعة بالمسح'**
  String get invTitle;

  /// No description provided for @invInstruction.
  ///
  /// In ar, this message translates to:
  /// **'امسح باركود الصنف لإضافته إلى متجرك. لا يدخل سلة البيع.'**
  String get invInstruction;

  /// No description provided for @invWaiting.
  ///
  /// In ar, this message translates to:
  /// **'أكمل النموذج أو أغلقه لمسح الصنف التالي'**
  String get invWaiting;

  /// No description provided for @invCloseA11y.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الكاميرا والرجوع للمخزن'**
  String get invCloseA11y;

  /// No description provided for @invBackToScanning.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق والعودة إلى المسح'**
  String get invBackToScanning;

  /// No description provided for @invStockNow.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الآن {stock}'**
  String invStockNow(String stock);

  /// No description provided for @invExistsNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف في متجرك، فلن يُضاف مرة ثانية. لإدخال بضاعة جديدة منه اختر «إضافة كمية».'**
  String get invExistsNote;

  /// No description provided for @invAddStock.
  ///
  /// In ar, this message translates to:
  /// **'إضافة كمية'**
  String get invAddStock;

  /// No description provided for @invAddStockQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية المستلمة ({unit})'**
  String invAddStockQty(String unit);

  /// No description provided for @invReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get invReason;

  /// No description provided for @invReasonDefault.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة واردة'**
  String get invReasonDefault;

  /// No description provided for @invReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب إضافة الكمية.'**
  String get invReasonRequired;

  /// No description provided for @invQtyPiece.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدداً صحيحاً أكبر من صفر.'**
  String get invQtyPiece;

  /// No description provided for @invQtyKg.
  ///
  /// In ar, this message translates to:
  /// **'أدخل وزناً أكبر من صفر، حتى 3 خانات عشرية.'**
  String get invQtyKg;

  /// No description provided for @invAddStockSave.
  ///
  /// In ar, this message translates to:
  /// **'إضافة للكمية'**
  String get invAddStockSave;

  /// No description provided for @invStockAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت الكمية إلى «{name}». الكمية الآن {stock}'**
  String invStockAdded(String name, String stock);

  /// No description provided for @invStockForbidden.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المخزون للمالك أو المدير.'**
  String get invStockForbidden;

  /// No description provided for @invOpeningStock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الموجودة الآن ({unit})'**
  String invOpeningStock(String unit);

  /// No description provided for @invNetworkUncertain.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الاتصال قبل أن يصل رد الخادم، فقد يكون الحفظ تمّ. بياناتك باقية؛ اضغط «إعادة المحاولة» وسنتحقق دون تكرار الصنف.'**
  String get invNetworkUncertain;

  /// No description provided for @invFromCatalog.
  ///
  /// In ar, this message translates to:
  /// **'معروف في حسبة: الاسم والوحدة جاهزان. أكمل أسعار متجرك والكمية.'**
  String get invFromCatalog;

  /// No description provided for @packWord.
  ///
  /// In ar, this message translates to:
  /// **'كرتونة'**
  String get packWord;

  /// No description provided for @unitChipPack.
  ///
  /// In ar, this message translates to:
  /// **'كرتونة ×{size}'**
  String unitChipPack(int size);

  /// No description provided for @packPer.
  ///
  /// In ar, this message translates to:
  /// **'كرتونة ({size} قطعة)'**
  String packPer(int size);

  /// No description provided for @packEquals.
  ///
  /// In ar, this message translates to:
  /// **'= {pieces} قطعة'**
  String packEquals(String pieces);

  /// No description provided for @addPackLine.
  ///
  /// In ar, this message translates to:
  /// **'+ كرتونة ({size} قطعة) بـ {price}'**
  String addPackLine(int size, String price);

  /// No description provided for @packToggle.
  ///
  /// In ar, this message translates to:
  /// **'يُباع بالكرتونة أيضاً (جملة)'**
  String get packToggle;

  /// No description provided for @packToggleSub.
  ///
  /// In ar, this message translates to:
  /// **'المخزون يبقى بالقطعة؛ بيع كرتونة يخصم كل قطعها.'**
  String get packToggleSub;

  /// No description provided for @packSizeLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد القطع في الكرتونة'**
  String get packSizeLabel;

  /// No description provided for @packPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكرتونة كاملة'**
  String get packPriceLabel;

  /// No description provided for @packSizeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'عدد صحيح من 2 إلى 10000.'**
  String get packSizeInvalid;

  /// No description provided for @packPriceNotAbovePiece.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكرتونة يجب أن يكون أعلى من سعر القطعة. هل أدخلت سعر القطعة هنا؟'**
  String get packPriceNotAbovePiece;

  /// No description provided for @packPerPiece.
  ///
  /// In ar, this message translates to:
  /// **'القطعة داخل الكرتونة بـ {price}.'**
  String packPerPiece(String price);

  /// No description provided for @packPerPieceVs.
  ///
  /// In ar, this message translates to:
  /// **'القطعة داخل الكرتونة بـ {pack} مقابل {piece} بالمفرد.'**
  String packPerPieceVs(String pack, String piece);

  /// No description provided for @invQtyPack.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدداً صحيحاً من الكراتين أكبر من صفر.'**
  String get invQtyPack;

  /// No description provided for @formPriceHelpPiece.
  ///
  /// In ar, this message translates to:
  /// **'ما يدفعه الزبون مقابل قطعة واحدة.'**
  String get formPriceHelpPiece;

  /// No description provided for @formPriceHelpKg.
  ///
  /// In ar, this message translates to:
  /// **'ما يدفعه الزبون مقابل كيلو واحد.'**
  String get formPriceHelpKg;

  /// No description provided for @formCostHelp.
  ///
  /// In ar, this message translates to:
  /// **'ما تدفعه للمورّد، لا يراه الزبون'**
  String get formCostHelp;

  /// No description provided for @formMinHelp.
  ///
  /// In ar, this message translates to:
  /// **'عند هذا العدد أو أقل يظهر في «منخفض»'**
  String get formMinHelp;

  /// No description provided for @formRequiredA11y.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get formRequiredA11y;

  /// No description provided for @formFixErrors.
  ///
  /// In ar, this message translates to:
  /// **'راجع الحقول المعلَّمة باللون الأحمر.'**
  String get formFixErrors;

  /// No description provided for @subscriptionHowTo.
  ///
  /// In ar, this message translates to:
  /// **'يدير صاحب المتجر اشتراك المتجر. عند تفعيل الاشتراك اضغط «تحقق من جديد» لتعود إلى متجرك.'**
  String get subscriptionHowTo;

  /// No description provided for @subscriptionDetails.
  ///
  /// In ar, this message translates to:
  /// **'اذكر هذه البيانات عند التواصل:'**
  String get subscriptionDetails;

  /// No description provided for @subscriptionStoreLine.
  ///
  /// In ar, this message translates to:
  /// **'المتجر: {store}'**
  String subscriptionStoreLine(String store);

  /// No description provided for @subscriptionPhoneLine.
  ///
  /// In ar, this message translates to:
  /// **'الجوال: {phone}'**
  String subscriptionPhoneLine(String phone);

  /// No description provided for @subscriptionCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ البيانات'**
  String get subscriptionCopy;

  /// No description provided for @subscriptionCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخت البيانات.'**
  String get subscriptionCopied;

  /// No description provided for @discardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل ما كتبته؟'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ هذا الصنف بعد. إذا خرجت الآن ستضيع البيانات التي أدخلتها.'**
  String get discardBody;

  /// No description provided for @discardKeep.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الإدخال'**
  String get discardKeep;

  /// No description provided for @discardConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل وخروج'**
  String get discardConfirm;

  /// No description provided for @saleDetailError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الفاتورة. تحقق من الاتصال ثم أعد المحاولة.'**
  String get saleDetailError;

  /// No description provided for @saleReturnedNote.
  ///
  /// In ar, this message translates to:
  /// **'أُرجعت بضاعة من هذه الفاتورة بقيمة {amount}.'**
  String saleReturnedNote(String amount);

  /// No description provided for @moreSectionStore.
  ///
  /// In ar, this message translates to:
  /// **'المحل'**
  String get moreSectionStore;

  /// No description provided for @moreStaff.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون'**
  String get moreStaff;

  /// No description provided for @moreStaffSub.
  ///
  /// In ar, this message translates to:
  /// **'دعوة موظف، تغيير الدور، الإيقاف'**
  String get moreStaffSub;

  /// No description provided for @moreStoreInfo.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المحل'**
  String get moreStoreInfo;

  /// No description provided for @moreStoreInfoSub.
  ///
  /// In ar, this message translates to:
  /// **'الاسم والهاتف والعنوان على الإيصال'**
  String get moreStoreInfoSub;

  /// No description provided for @moreSectionStock.
  ///
  /// In ar, this message translates to:
  /// **'المخزن والكميات'**
  String get moreSectionStock;

  /// No description provided for @moreLowStock.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة قرّبت تخلص'**
  String get moreLowStock;

  /// No description provided for @moreLowStockSub.
  ///
  /// In ar, this message translates to:
  /// **'عند الحد الأدنى أو أقل'**
  String get moreLowStockSub;

  /// No description provided for @moreNegative.
  ///
  /// In ar, this message translates to:
  /// **'مخزون سالب للمراجعة'**
  String get moreNegative;

  /// No description provided for @moreNegativeSub.
  ///
  /// In ar, this message translates to:
  /// **'بيعت بأكثر من الكمية المسجّلة'**
  String get moreNegativeSub;

  /// No description provided for @moreSectionSales.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get moreSectionSales;

  /// No description provided for @moreSalesHistory.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get moreSalesHistory;

  /// No description provided for @moreSalesHistorySub.
  ///
  /// In ar, this message translates to:
  /// **'كل الفواتير، وفتح أي فاتورة كاملة'**
  String get moreSalesHistorySub;

  /// No description provided for @moreSectionSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get moreSectionSettings;

  /// No description provided for @morePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get morePassword;

  /// No description provided for @morePasswordSub.
  ///
  /// In ar, this message translates to:
  /// **'ويُسجَّل الخروج من الأجهزة الأخرى'**
  String get morePasswordSub;

  /// No description provided for @moreSubscription.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك'**
  String get moreSubscription;

  /// No description provided for @moreSubTrialUntil.
  ///
  /// In ar, this message translates to:
  /// **'تجربة مجانية حتى {date}'**
  String moreSubTrialUntil(String date);

  /// No description provided for @moreSubActiveUntil.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل حتى {date}'**
  String moreSubActiveUntil(String date);

  /// No description provided for @moreSubActive.
  ///
  /// In ar, this message translates to:
  /// **'مفعّل'**
  String get moreSubActive;

  /// No description provided for @moreSubContact.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع إدارة حسبة عبر واتساب'**
  String get moreSubContact;

  /// No description provided for @moreSubWhatsappText.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، بخصوص اشتراك متجر «{store}» على حسبة.'**
  String moreSubWhatsappText(String store);

  /// No description provided for @staffTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموظفون'**
  String get staffTitle;

  /// No description provided for @staffInvite.
  ///
  /// In ar, this message translates to:
  /// **'دعوة موظف'**
  String get staffInvite;

  /// No description provided for @staffEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا موظفين بعد. ادعُ أول موظف برابط يفتحه من جواله.'**
  String get staffEmpty;

  /// No description provided for @staffYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get staffYou;

  /// No description provided for @staffInactive.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get staffInactive;

  /// No description provided for @staffMakeManager.
  ///
  /// In ar, this message translates to:
  /// **'جعله مديراً'**
  String get staffMakeManager;

  /// No description provided for @staffMakeEmployee.
  ///
  /// In ar, this message translates to:
  /// **'جعله موظفاً'**
  String get staffMakeEmployee;

  /// No description provided for @staffDeactivate.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الموظف'**
  String get staffDeactivate;

  /// No description provided for @staffDeactivateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف {name}؟'**
  String staffDeactivateTitle(String name);

  /// No description provided for @staffDeactivateBody.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل خروجه من كل الأجهزة فوراً ولن يستطيع الدخول. فواتيره ودفعاته تبقى باسمه في السجل.'**
  String get staffDeactivateBody;

  /// No description provided for @staffRolesNote.
  ///
  /// In ar, this message translates to:
  /// **'المدير: كل شيء عدا الموظفين وبيانات المحل. الموظف: البيع والزبائن وتسجيل الدفعات، بلا مرتجع أو إلغاء فاتورة أو تعديل مخزون أو تجاوز حد الدين.'**
  String get staffRolesNote;

  /// No description provided for @staffLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الموظفين. تحقق من الاتصال ثم أعد المحاولة.'**
  String get staffLoadError;

  /// No description provided for @staffActionError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنفيذ الإجراء. تحقق من الاتصال ثم حاول مرة أخرى.'**
  String get staffActionError;

  /// No description provided for @staffOwnerOnly.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الموظفين للمالك فقط.'**
  String get staffOwnerOnly;

  /// No description provided for @staffRoleChanged.
  ///
  /// In ar, this message translates to:
  /// **'أصبح {name} {role}.'**
  String staffRoleChanged(String name, String role);

  /// No description provided for @staffDeactivated.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف {name}.'**
  String staffDeactivated(String name);

  /// No description provided for @inviteRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get inviteRole;

  /// No description provided for @inviteValid.
  ///
  /// In ar, this message translates to:
  /// **'صلاحية الرابط'**
  String get inviteValid;

  /// No description provided for @invite24h.
  ///
  /// In ar, this message translates to:
  /// **'24 ساعة'**
  String get invite24h;

  /// No description provided for @invite3d.
  ///
  /// In ar, this message translates to:
  /// **'3 أيام'**
  String get invite3d;

  /// No description provided for @invite7d.
  ///
  /// In ar, this message translates to:
  /// **'7 أيام'**
  String get invite7d;

  /// No description provided for @inviteCreate.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء رابط الدعوة'**
  String get inviteCreate;

  /// No description provided for @inviteCreating.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الإنشاء…'**
  String get inviteCreating;

  /// No description provided for @inviteReady.
  ///
  /// In ar, this message translates to:
  /// **'الدعوة جاهزة. أرسل الرابط إلى الموظف؛ يظهر هنا مرة واحدة فقط.'**
  String get inviteReady;

  /// No description provided for @inviteExpires.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي في {date}'**
  String inviteExpires(String date);

  /// No description provided for @inviteHowTo.
  ///
  /// In ar, this message translates to:
  /// **'يفتح الموظف الرابط، يكتب اسمه وبريده وكلمة مرور، ثم يدخل من تطبيق حسبة.'**
  String get inviteHowTo;

  /// No description provided for @inviteCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get inviteCopy;

  /// No description provided for @inviteCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ الرابط.'**
  String get inviteCopied;

  /// No description provided for @inviteWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'إرسال عبر واتساب'**
  String get inviteWhatsapp;

  /// No description provided for @inviteWhatsappText.
  ///
  /// In ar, this message translates to:
  /// **'دعوة للانضمام إلى متجر «{store}» على حسبة كـ{role}. افتح الرابط وأنشئ حسابك:\n{link}'**
  String inviteWhatsappText(String store, String role, String link);

  /// No description provided for @inviteWhatsappFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح واتساب. انسخ الرابط وأرسله بأي طريقة.'**
  String get inviteWhatsappFailed;

  /// No description provided for @inviteDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get inviteDone;

  /// No description provided for @storeTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المحل'**
  String get storeTitle;

  /// No description provided for @storeName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المحل'**
  String get storeName;

  /// No description provided for @storePhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف المحل'**
  String get storePhone;

  /// No description provided for @storePhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'يظهر على الإيصال، مثل 0599123456'**
  String get storePhoneHint;

  /// No description provided for @storeAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get storeAddress;

  /// No description provided for @storeArea.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة أو المدينة'**
  String get storeArea;

  /// No description provided for @storeReceiptNote.
  ///
  /// In ar, this message translates to:
  /// **'تظهر هذه البيانات أعلى كل إيصال.'**
  String get storeReceiptNote;

  /// No description provided for @storeSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get storeSave;

  /// No description provided for @storeSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت بيانات المحل.'**
  String get storeSaved;

  /// No description provided for @storeOwnerOnly.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات المحل للمالك فقط.'**
  String get storeOwnerOnly;

  /// No description provided for @storeLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل بيانات المحل. تحقق من الاتصال ثم أعد المحاولة.'**
  String get storeLoadError;

  /// No description provided for @pwTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get pwTitle;

  /// No description provided for @pwCurrent.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get pwCurrent;

  /// No description provided for @pwNew.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get pwNew;

  /// No description provided for @pwConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور الجديدة'**
  String get pwConfirm;

  /// No description provided for @pwHelp.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل، والأجهزة الأخرى تُسجَّل خارجاً'**
  String get pwHelp;

  /// No description provided for @pwSave.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get pwSave;

  /// No description provided for @pwDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور، وسُجّل الخروج من الأجهزة الأخرى.'**
  String get pwDone;

  /// No description provided for @pwCurrentRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور الحالية.'**
  String get pwCurrentRequired;

  /// No description provided for @pwShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور 8 أحرف على الأقل.'**
  String get pwShort;

  /// No description provided for @pwMismatch.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور لا يطابقها.'**
  String get pwMismatch;

  /// No description provided for @salesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get salesTitle;

  /// No description provided for @salesToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get salesToday;

  /// No description provided for @sales7.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get sales7;

  /// No description provided for @sales30.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يوماً'**
  String get sales30;

  /// No description provided for @salesAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get salesAll;

  /// No description provided for @salesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مبيعات في هذه الفترة.'**
  String get salesEmpty;

  /// No description provided for @salesLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المبيعات. تحقق من الاتصال ثم أعد المحاولة.'**
  String get salesLoadError;

  /// No description provided for @salesMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get salesMore;

  /// No description provided for @salesMoreError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل المزيد. اضغط للمحاولة مرة أخرى.'**
  String get salesMoreError;

  /// No description provided for @salesWalkIn.
  ///
  /// In ar, this message translates to:
  /// **'بلا زبون'**
  String get salesWalkIn;

  /// No description provided for @salesItems.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صنف واحد} =2{صنفان} few{{count} أصناف} many{{count} صنفاً} other{{count} صنف}}'**
  String salesItems(int count);

  /// No description provided for @saleStatusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get saleStatusPaid;

  /// No description provided for @saleStatusCredit.
  ///
  /// In ar, this message translates to:
  /// **'دين'**
  String get saleStatusCredit;

  /// No description provided for @saleStatusPartial.
  ///
  /// In ar, this message translates to:
  /// **'دفع جزئي'**
  String get saleStatusPartial;

  /// No description provided for @prodDetailError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الصنف. تحقق من الاتصال ثم أعد المحاولة.'**
  String get prodDetailError;

  /// No description provided for @prodStockNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية الموجودة الآن'**
  String get prodStockNowLabel;

  /// No description provided for @prodMinimumLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه عند {qty}'**
  String prodMinimumLabel(String qty);

  /// No description provided for @prodCostLabel.
  ///
  /// In ar, this message translates to:
  /// **'التكلفة {price}'**
  String prodCostLabel(String price);

  /// No description provided for @prodPackLabel.
  ///
  /// In ar, this message translates to:
  /// **'كرتونة {size} قطعة بـ {price}'**
  String prodPackLabel(int size, String price);

  /// No description provided for @prodEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصنف'**
  String get prodEdit;

  /// No description provided for @prodAdjust.
  ///
  /// In ar, this message translates to:
  /// **'جرد أو تعديل الكمية'**
  String get prodAdjust;

  /// No description provided for @prodMovements.
  ///
  /// In ar, this message translates to:
  /// **'حركات البضاعة'**
  String get prodMovements;

  /// No description provided for @prodNoMovements.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات بعد.'**
  String get prodNoMovements;

  /// No description provided for @prodDeactivate.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الصنف'**
  String get prodDeactivate;

  /// No description provided for @prodDeactivateTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف «{name}»؟'**
  String prodDeactivateTitle(String name);

  /// No description provided for @prodDeactivateBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يظهر في البيع ولا في قائمة المخزن. حركاته وفواتيره السابقة تبقى في السجل، وتستطيع إعادته متى شئت من «موقوفة».'**
  String get prodDeactivateBody;

  /// No description provided for @prodDeactivated.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف «{name}».'**
  String prodDeactivated(String name);

  /// No description provided for @prodInactiveNote.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف موقوف: لا يُباع ولا يظهر في القائمة.'**
  String get prodInactiveNote;

  /// No description provided for @prodFilterInactive.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get prodFilterInactive;

  /// No description provided for @prodReactivate.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تفعيل الصنف'**
  String get prodReactivate;

  /// No description provided for @prodReactivated.
  ///
  /// In ar, this message translates to:
  /// **'رجع الصنف إلى البيع والقائمة كما كان.'**
  String get prodReactivated;

  /// No description provided for @invOpenProduct.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السعر والتفاصيل'**
  String get invOpenProduct;

  /// No description provided for @prodSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت التعديلات.'**
  String get prodSaved;

  /// No description provided for @prodViewOnly.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البضاعة والكمية للمالك أو المدير.'**
  String get prodViewOnly;

  /// No description provided for @moveOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد افتتاحي'**
  String get moveOpening;

  /// No description provided for @moveSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get moveSale;

  /// No description provided for @moveVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء فاتورة'**
  String get moveVoid;

  /// No description provided for @moveReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get moveReturn;

  /// No description provided for @moveIn.
  ///
  /// In ar, this message translates to:
  /// **'تعديل: زيادة'**
  String get moveIn;

  /// No description provided for @moveOut.
  ///
  /// In ar, this message translates to:
  /// **'تعديل: خصم'**
  String get moveOut;

  /// No description provided for @moveAfter.
  ///
  /// In ar, this message translates to:
  /// **'بعدها {qty}'**
  String moveAfter(String qty);

  /// No description provided for @adjTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل كمية «{name}»'**
  String adjTitle(String name);

  /// No description provided for @adjCount.
  ///
  /// In ar, this message translates to:
  /// **'جرد الرف'**
  String get adjCount;

  /// No description provided for @adjDelta.
  ///
  /// In ar, this message translates to:
  /// **'إضافة أو خصم'**
  String get adjDelta;

  /// No description provided for @adjCartons.
  ///
  /// In ar, this message translates to:
  /// **'استلام كراتين'**
  String get adjCartons;

  /// No description provided for @adjCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'كم يوجد الآن فعلياً؟ ({unit})'**
  String adjCountLabel(String unit);

  /// No description provided for @adjDeltaLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية ({unit})، بإشارة سالبة للخصم'**
  String adjDeltaLabel(String unit);

  /// No description provided for @adjCartonsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الكراتين المستلمة ({size} قطعة لكل كرتونة)'**
  String adjCartonsLabel(int size);

  /// No description provided for @adjReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get adjReason;

  /// No description provided for @adjReasonCount.
  ///
  /// In ar, this message translates to:
  /// **'جرد الرف'**
  String get adjReasonCount;

  /// No description provided for @adjReasonDamaged.
  ///
  /// In ar, this message translates to:
  /// **'تالف أو منتهي الصلاحية'**
  String get adjReasonDamaged;

  /// No description provided for @adjReasonReceived.
  ///
  /// In ar, this message translates to:
  /// **'استلام بضاعة'**
  String get adjReasonReceived;

  /// No description provided for @adjReasonFix.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح خطأ إدخال'**
  String get adjReasonFix;

  /// No description provided for @adjPreview.
  ///
  /// In ar, this message translates to:
  /// **'المسجّل {from} ← بعد التعديل {to}'**
  String adjPreview(String from, String to);

  /// No description provided for @adjNoChange.
  ///
  /// In ar, this message translates to:
  /// **'العدد مطابق للمسجّل؛ لا شيء لتعديله.'**
  String get adjNoChange;

  /// No description provided for @adjNegative.
  ///
  /// In ar, this message translates to:
  /// **'المخزون لا يصبح سالباً بالتعديل.'**
  String get adjNegative;

  /// No description provided for @adjInvalidPiece.
  ///
  /// In ar, this message translates to:
  /// **'عدد صحيح للصنف بالقطعة.'**
  String get adjInvalidPiece;

  /// No description provided for @adjInvalidKg.
  ///
  /// In ar, this message translates to:
  /// **'حتى 3 خانات عشرية.'**
  String get adjInvalidKg;

  /// No description provided for @adjSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديل'**
  String get adjSave;

  /// No description provided for @adjDone.
  ///
  /// In ar, this message translates to:
  /// **'تعدّلت الكمية. صارت {stock}'**
  String adjDone(String stock);

  /// No description provided for @lowTitle.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة قرّبت تخلص'**
  String get lowTitle;

  /// No description provided for @lowEmpty.
  ///
  /// In ar, this message translates to:
  /// **'كل البضاعة فوق حد التنبيه.'**
  String get lowEmpty;

  /// No description provided for @lowRow.
  ///
  /// In ar, this message translates to:
  /// **'الكمية {stock} · التنبيه عند {min}'**
  String lowRow(String stock, String min);

  /// No description provided for @negTitle.
  ///
  /// In ar, this message translates to:
  /// **'مخزون سالب للمراجعة'**
  String get negTitle;

  /// No description provided for @negEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أصناف بمخزون سالب.'**
  String get negEmpty;

  /// No description provided for @negHelp.
  ///
  /// In ar, this message translates to:
  /// **'بيعت هذه البضاعة بأكثر مما هو مسجّل. عُدّ الرف ثم صحّح المخزون من صفحة الصنف.'**
  String get negHelp;

  /// No description provided for @negSale.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة #{id} · {qty}'**
  String negSale(int id, String qty);

  /// No description provided for @listLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحميل. تحقق من الاتصال ثم أعد المحاولة.'**
  String get listLoadError;

  /// No description provided for @legacyAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دين قديم'**
  String get legacyAction;

  /// No description provided for @custFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get custFilterAll;

  /// No description provided for @custFilterOwing.
  ///
  /// In ar, this message translates to:
  /// **'عليهم دين'**
  String get custFilterOwing;

  /// No description provided for @custFilterOverdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخرين'**
  String get custFilterOverdue;

  /// No description provided for @custFilterNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد هنا الآن.'**
  String get custFilterNone;

  /// No description provided for @legacyActionSub.
  ///
  /// In ar, this message translates to:
  /// **'دين على زبون من قبل ما تستعمل حسبة، من دفترك القديم'**
  String get legacyActionSub;

  /// No description provided for @legacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دين قديم'**
  String get legacyTitle;

  /// No description provided for @legacyIntro.
  ///
  /// In ar, this message translates to:
  /// **'بيتسجّل كدين على الزبون بس: ما بينحسب بيع، وما بينقص من البضاعة، وما بيدخل الصندوق.'**
  String get legacyIntro;

  /// No description provided for @legacyCustomer.
  ///
  /// In ar, this message translates to:
  /// **'الزبون'**
  String get legacyCustomer;

  /// No description provided for @legacyPickCustomer.
  ///
  /// In ar, this message translates to:
  /// **'اختر الزبون'**
  String get legacyPickCustomer;

  /// No description provided for @legacyChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get legacyChange;

  /// No description provided for @legacyAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ اللي عليه'**
  String get legacyAmount;

  /// No description provided for @legacyAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 150'**
  String get legacyAmountHint;

  /// No description provided for @legacyAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ صحيح أكبر من صفر، وبحد أقصى رقمين بعد الفاصلة.'**
  String get legacyAmountInvalid;

  /// No description provided for @legacyAmountTooBig.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من المسموح.'**
  String get legacyAmountTooBig;

  /// No description provided for @legacyPartlyPaid.
  ///
  /// In ar, this message translates to:
  /// **'إذا الزبون دفع جزء منه قبل، اكتب الباقي عليه بس.'**
  String get legacyPartlyPaid;

  /// No description provided for @legacyOrigin.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدين'**
  String get legacyOrigin;

  /// No description provided for @legacyOriginNone.
  ///
  /// In ar, this message translates to:
  /// **'مش محدد'**
  String get legacyOriginNone;

  /// No description provided for @legacyDue.
  ///
  /// In ar, this message translates to:
  /// **'موعد السداد (اختياري)'**
  String get legacyDue;

  /// No description provided for @legacyDueNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون موعد'**
  String get legacyDueNone;

  /// No description provided for @legacyNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة (اختياري)'**
  String get legacyNote;

  /// No description provided for @legacyNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: من دفتر الديون القديم'**
  String get legacyNoteHint;

  /// No description provided for @legacyClear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get legacyClear;

  /// No description provided for @legacySave.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدين'**
  String get legacySave;

  /// No description provided for @legacySaving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التسجيل…'**
  String get legacySaving;

  /// No description provided for @legacyRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get legacyRetry;

  /// No description provided for @legacyUncertain.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الاتصال قبل ما يوصل رد الخادم، ويمكن يكون الدين تسجّل. اضغط «أعد المحاولة» وما رح يتسجّل مرتين.'**
  String get legacyUncertain;

  /// No description provided for @legacyConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدين القديم'**
  String get legacyConfirmTitle;

  /// No description provided for @legacyConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'رح يتسجّل على {name} دين قديم بقيمة {amount}. بتقدر تعدّله أو تحذفه لاحقاً من لوحة الويب.'**
  String legacyConfirmBody(String name, String amount);

  /// No description provided for @legacyConfirmOk.
  ///
  /// In ar, this message translates to:
  /// **'نعم، سجّل'**
  String get legacyConfirmOk;

  /// No description provided for @legacyBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get legacyBack;

  /// No description provided for @legacyDone.
  ///
  /// In ar, this message translates to:
  /// **'تسجّل الدين القديم'**
  String get legacyDone;

  /// No description provided for @legacyDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'صار على {name} دين قديم بقيمة {amount}.'**
  String legacyDoneBody(String name, String amount);

  /// No description provided for @legacyDoneButton.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get legacyDoneButton;

  /// No description provided for @legacyForbidden.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الديون القديمة للمالك أو المدير.'**
  String get legacyForbidden;

  /// No description provided for @legacySince.
  ///
  /// In ar, this message translates to:
  /// **'من {date}'**
  String legacySince(String date);

  /// No description provided for @offlineSavedBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — البيع والدفعات تُحفظ على الهاتف وتُرسل عند عودة الإنترنت'**
  String get offlineSavedBanner;

  /// No description provided for @offlineSavedBannerCount.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال — {count} عملية محفوظة على الهاتف بانتظار الإرسال'**
  String offlineSavedBannerCount(int count);

  /// No description provided for @syncSynced.
  ///
  /// In ar, this message translates to:
  /// **'متزامن'**
  String get syncSynced;

  /// No description provided for @syncSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة…'**
  String get syncSyncing;

  /// No description provided for @syncPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المزامنة ({count})'**
  String syncPending(int count);

  /// No description provided for @syncOfflinePending.
  ///
  /// In ar, this message translates to:
  /// **'غير متصل · {count}'**
  String syncOfflinePending(int count);

  /// No description provided for @syncNeedsReview.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة ({count})'**
  String syncNeedsReview(int count);

  /// No description provided for @syncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncNow;

  /// No description provided for @syncTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة'**
  String get syncTitle;

  /// No description provided for @syncOfflineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال · {count} عملية بانتظار الإرسال'**
  String syncOfflineTitle(int count);

  /// No description provided for @syncAllSent.
  ///
  /// In ar, this message translates to:
  /// **'كل العمليات وصلت إلى الخادم'**
  String get syncAllSent;

  /// No description provided for @syncStuck.
  ///
  /// In ar, this message translates to:
  /// **'{count} عملية تعذّر إرسالها عدة مرات. تواصل مع الدعم إن استمر ذلك.'**
  String syncStuck(int count);

  /// No description provided for @syncHeldTitle.
  ///
  /// In ar, this message translates to:
  /// **'أوقفها الخادم للمراجعة ({count})'**
  String syncHeldTitle(int count);

  /// No description provided for @syncHeldHelp.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحذف. يراجعها المالك أو المدير من موقع حسبة على الويب.'**
  String get syncHeldHelp;

  /// No description provided for @syncHeldPayment.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة أكبر من رصيد العميل الآن على الخادم.'**
  String get syncHeldPayment;

  /// No description provided for @syncHeldClock.
  ///
  /// In ar, this message translates to:
  /// **'وقت العملية خارج المدة المسموحة. راجع ساعة الهاتف.'**
  String get syncHeldClock;

  /// No description provided for @syncPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الإرسال'**
  String get syncPendingTitle;

  /// No description provided for @syncNothingPending.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء بانتظار الإرسال.'**
  String get syncNothingPending;

  /// No description provided for @syncItemSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع'**
  String get syncItemSale;

  /// No description provided for @syncItemCreditSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع بالدين'**
  String get syncItemCreditSale;

  /// No description provided for @syncItemPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get syncItemPayment;

  /// No description provided for @syncItemPurchase.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة من مورد'**
  String get syncItemPurchase;

  /// No description provided for @syncItemStuck.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الإرسال {count} مرة'**
  String syncItemStuck(int count);

  /// No description provided for @queueWarnBody.
  ///
  /// In ar, this message translates to:
  /// **'{count} عملية بانتظار المزامنة من أصل {limit}. اتصل بالإنترنت وزامن الآن.'**
  String queueWarnBody(int count, int limit);

  /// No description provided for @queueFullTitle.
  ///
  /// In ar, this message translates to:
  /// **'امتلأت قائمة الانتظار — لا يمكن حفظ بيع أو دفعة جديدة دون اتصال'**
  String get queueFullTitle;

  /// No description provided for @queueFullBody.
  ///
  /// In ar, this message translates to:
  /// **'على الهاتف 1000 عملية لم تُرسل بعد. اتصل بالإنترنت لإرسالها، ثم تابع. البحث والعرض يعملان.'**
  String get queueFullBody;

  /// No description provided for @receiptPendingNote.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ على الهاتف بانتظار الإرسال. يُرسل تلقائيًا عند عودة الإنترنت.'**
  String get receiptPendingNote;

  /// No description provided for @receiptLocalRef.
  ///
  /// In ar, this message translates to:
  /// **'رقم مؤقت'**
  String get receiptLocalRef;

  /// No description provided for @payPendingNote.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة على الهاتف ({ref}) وتُرسل عند عودة الإنترنت.'**
  String payPendingNote(String ref);

  /// No description provided for @logoutPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'{count} عملية لم تُرسل بعد'**
  String logoutPendingTitle(int count);

  /// No description provided for @logoutPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تسجيل الخروج قبل إرسالها، حتى لا تضيع ولا تُنسب لحساب آخر.'**
  String get logoutPendingBody;

  /// No description provided for @formByCarton.
  ///
  /// In ar, this message translates to:
  /// **'بالكرتونة'**
  String get formByCarton;

  /// No description provided for @cartonsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد الكراتين عندك'**
  String get cartonsLabel;

  /// No description provided for @cartonsHint.
  ///
  /// In ar, this message translates to:
  /// **'كم كرتونة على الرف'**
  String get cartonsHint;

  /// No description provided for @looseLabel.
  ///
  /// In ar, this message translates to:
  /// **'قطع زيادة'**
  String get looseLabel;

  /// No description provided for @looseHint.
  ///
  /// In ar, this message translates to:
  /// **'من كرتونة مفتوحة'**
  String get looseHint;

  /// No description provided for @cartonPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكرتونة (جملة)'**
  String get cartonPriceLabel;

  /// No description provided for @piecePriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر القطعة الواحدة'**
  String get piecePriceLabel;

  /// No description provided for @cartonTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع: {total} قطعة'**
  String cartonTotal(int total);

  /// No description provided for @cartonsInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدداً صحيحاً، 0 أو أكثر.'**
  String get cartonsInvalid;

  /// No description provided for @looseTooMany.
  ///
  /// In ar, this message translates to:
  /// **'القطع الزيادة أقل من {size}؛ وإلا فهي كرتونة كاملة.'**
  String looseTooMany(int size);

  /// No description provided for @prodColName.
  ///
  /// In ar, this message translates to:
  /// **'المنتج'**
  String get prodColName;

  /// No description provided for @prodColCartons.
  ///
  /// In ar, this message translates to:
  /// **'الكراتين'**
  String get prodColCartons;

  /// No description provided for @prodColPieces.
  ///
  /// In ar, this message translates to:
  /// **'عدد القطع'**
  String get prodColPieces;

  /// No description provided for @prodColPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر القطعة'**
  String get prodColPrice;

  /// No description provided for @cartonsCell.
  ///
  /// In ar, this message translates to:
  /// **'{count} كرتونة'**
  String cartonsCell(int count);

  /// No description provided for @cartonsCellLoose.
  ///
  /// In ar, this message translates to:
  /// **'{count} كرتونة + {pieces} قطعة'**
  String cartonsCellLoose(int count, int pieces);

  /// No description provided for @loginPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get loginPhoneLabel;

  /// No description provided for @phLoginPhone.
  ///
  /// In ar, this message translates to:
  /// **'مثل 0599123456'**
  String get phLoginPhone;

  /// No description provided for @loginForgot.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get loginForgot;

  /// No description provided for @ownerPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم جوالك (تسجّل الدخول به)'**
  String get ownerPhoneLabel;

  /// No description provided for @otpTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز التأكيد'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمزاً من 6 أرقام برسالة إلى {phone}.'**
  String otpSentTo(String phone);

  /// No description provided for @otpCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرمز'**
  String get otpCodeLabel;

  /// No description provided for @phOtpCode.
  ///
  /// In ar, this message translates to:
  /// **'6 أرقام'**
  String get phOtpCode;

  /// No description provided for @otpCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الرمز 6 أرقام.'**
  String get otpCodeInvalid;

  /// No description provided for @otpResend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل رمزاً جديداً'**
  String get otpResend;

  /// No description provided for @otpResendIn.
  ///
  /// In ar, this message translates to:
  /// **'رمز جديد بعد {seconds} ث'**
  String otpResendIn(int seconds);

  /// No description provided for @otpChangeNumber.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الرقم'**
  String get otpChangeNumber;

  /// No description provided for @otpSend.
  ///
  /// In ar, this message translates to:
  /// **'أرسل الرمز'**
  String get otpSend;

  /// No description provided for @otpDailyLimit.
  ///
  /// In ar, this message translates to:
  /// **'توقّفت رسائل الرمز لليوم. حاول غداً أو تواصل مع الدعم.'**
  String get otpDailyLimit;

  /// No description provided for @otpSendFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال الرسالة الآن. حاول بعد قليل.'**
  String get otpSendFailed;

  /// No description provided for @otpUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'رسائل الرمز غير متاحة الآن.'**
  String get otpUnavailable;

  /// No description provided for @registerConfirmCode.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الرمز وإنشاء المتجر'**
  String get registerConfirmCode;

  /// No description provided for @resetTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة المرور'**
  String get resetTitle;

  /// No description provided for @resetHelper.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم جوالك، ونرسل لك رمزاً برسالة لتختار كلمة مرور جديدة.'**
  String get resetHelper;

  /// No description provided for @resetSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كلمة المرور الجديدة'**
  String get resetSave;

  /// No description provided for @resetDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور. سجّل الدخول برقم جوالك وكلمة المرور الجديدة.'**
  String get resetDone;

  /// No description provided for @morePhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال للدخول'**
  String get morePhone;

  /// No description provided for @morePhoneAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف رقم جوالك لتدخل به'**
  String get morePhoneAdd;

  /// No description provided for @phoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال للدخول'**
  String get phoneTitle;

  /// No description provided for @phoneHelper.
  ///
  /// In ar, this message translates to:
  /// **'تسجّل الدخول بهذا الرقم وكلمة مرورك.'**
  String get phoneHelper;

  /// No description provided for @phoneNewLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get phoneNewLabel;

  /// No description provided for @phoneSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الرقم'**
  String get phoneSave;

  /// No description provided for @phoneDone.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الرقم. سجّل الدخول به من الآن.'**
  String get phoneDone;

  /// No description provided for @goodsTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة مشتريات'**
  String get goodsTitle;

  /// No description provided for @goodsStepItems.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة'**
  String get goodsStepItems;

  /// No description provided for @goodsStepSupplier.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get goodsStepSupplier;

  /// No description provided for @goodsScan.
  ///
  /// In ar, this message translates to:
  /// **'امسح باركود'**
  String get goodsScan;

  /// No description provided for @goodsManual.
  ///
  /// In ar, this message translates to:
  /// **'أضف يدوي'**
  String get goodsManual;

  /// No description provided for @goodsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'امسح أول صنف'**
  String get goodsEmpty;

  /// No description provided for @goodsNextSupplier.
  ///
  /// In ar, this message translates to:
  /// **'التالي: المورد'**
  String get goodsNextSupplier;

  /// No description provided for @goodsItemEdit.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get goodsItemEdit;

  /// No description provided for @goodsScanned.
  ///
  /// In ar, this message translates to:
  /// **'تم المسح'**
  String get goodsScanned;

  /// No description provided for @goodsKindCarton.
  ///
  /// In ar, this message translates to:
  /// **'كرتونة'**
  String get goodsKindCarton;

  /// No description provided for @goodsKindWeight.
  ///
  /// In ar, this message translates to:
  /// **'وزن'**
  String get goodsKindWeight;

  /// No description provided for @goodsName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get goodsName;

  /// No description provided for @goodsByCase.
  ///
  /// In ar, this message translates to:
  /// **'بتيجي بالطرد'**
  String get goodsByCase;

  /// No description provided for @goodsByCaseSub.
  ///
  /// In ar, this message translates to:
  /// **'طرد فيه كراتين، وكل كرتونة فيها قطع'**
  String get goodsByCaseSub;

  /// No description provided for @goodsCases.
  ///
  /// In ar, this message translates to:
  /// **'الطرود'**
  String get goodsCases;

  /// No description provided for @goodsCaseSize.
  ///
  /// In ar, this message translates to:
  /// **'كراتين بالطرد'**
  String get goodsCaseSize;

  /// No description provided for @goodsCartonsOutside.
  ///
  /// In ar, this message translates to:
  /// **'كراتين برا الطرد'**
  String get goodsCartonsOutside;

  /// No description provided for @goodsCaseSizeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كم كرتونة في الطرد'**
  String get goodsCaseSizeRequired;

  /// No description provided for @goodsBuyCase.
  ///
  /// In ar, this message translates to:
  /// **'سعر الطرد'**
  String get goodsBuyCase;

  /// No description provided for @goodsCasesValue.
  ///
  /// In ar, this message translates to:
  /// **'{cases} طرد، {cartons} كرتونة، {pieces} قطعة'**
  String goodsCasesValue(String cases, String cartons, String pieces);

  /// No description provided for @purchaseCases.
  ///
  /// In ar, this message translates to:
  /// **'{count} طرد'**
  String purchaseCases(String count);

  /// No description provided for @goodsCartons.
  ///
  /// In ar, this message translates to:
  /// **'الكراتين'**
  String get goodsCartons;

  /// No description provided for @goodsPackSize.
  ///
  /// In ar, this message translates to:
  /// **'قطع بالكرتونة'**
  String get goodsPackSize;

  /// No description provided for @goodsQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get goodsQuantity;

  /// No description provided for @goodsKilos.
  ///
  /// In ar, this message translates to:
  /// **'الكمية (كغ)'**
  String get goodsKilos;

  /// No description provided for @goodsSellPiece.
  ///
  /// In ar, this message translates to:
  /// **'سعر بيع القطعة'**
  String get goodsSellPiece;

  /// No description provided for @goodsSellKilo.
  ///
  /// In ar, this message translates to:
  /// **'سعر بيع الكيلو'**
  String get goodsSellKilo;

  /// No description provided for @goodsAddToList.
  ///
  /// In ar, this message translates to:
  /// **'أضف للقائمة'**
  String get goodsAddToList;

  /// No description provided for @goodsSaveLine.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get goodsSaveLine;

  /// No description provided for @goodsNumberRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم صحيح'**
  String get goodsNumberRequired;

  /// No description provided for @goodsRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get goodsRemove;

  /// No description provided for @goodsSupplierName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المورد'**
  String get goodsSupplierName;

  /// No description provided for @goodsSupplierRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المورد'**
  String get goodsSupplierRequired;

  /// No description provided for @goodsBuyCarton.
  ///
  /// In ar, this message translates to:
  /// **'سعر الشراء'**
  String get goodsBuyCarton;

  /// No description provided for @goodsBuyKilo.
  ///
  /// In ar, this message translates to:
  /// **'شراء الكيلو'**
  String get goodsBuyKilo;

  /// No description provided for @goodsBuyRequired.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get goodsBuyRequired;

  /// No description provided for @goodsLineTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get goodsLineTotal;

  /// No description provided for @goodsTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get goodsTotal;

  /// No description provided for @goodsSave.
  ///
  /// In ar, this message translates to:
  /// **'سجّل البضاعة'**
  String get goodsSave;

  /// No description provided for @goodsFinish.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get goodsFinish;

  /// No description provided for @goodsQueued.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة على الجوال بدون إنترنت. الأصناف الجديدة جاهزة للبيع الآن، والفاتورة بتنبعت لحالها لما يرجع النت.'**
  String get goodsQueued;

  /// No description provided for @suppliersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموردين'**
  String get suppliersTitle;

  /// No description provided for @suppliersSub.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير والدفعات'**
  String get suppliersSub;

  /// No description provided for @suppliersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لسا ما في موردين'**
  String get suppliersEmpty;

  /// No description provided for @supplierOwed.
  ///
  /// In ar, this message translates to:
  /// **'عليك للمورد'**
  String get supplierOwed;

  /// No description provided for @supplierPay.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دفعة'**
  String get supplierPay;

  /// No description provided for @supplierPayTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفعة للمورد'**
  String get supplierPayTitle;

  /// No description provided for @supplierOwes.
  ///
  /// In ar, this message translates to:
  /// **'عليك'**
  String get supplierOwes;

  /// No description provided for @supplierAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get supplierAmount;

  /// No description provided for @supplierStillOwed.
  ///
  /// In ar, this message translates to:
  /// **'بيضل عليك'**
  String get supplierStillOwed;

  /// No description provided for @supplierPaySave.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدفعة'**
  String get supplierPaySave;

  /// No description provided for @supplierPayTooMuch.
  ///
  /// In ar, this message translates to:
  /// **'أكبر من المبلغ اللي عليك'**
  String get supplierPayTooMuch;

  /// No description provided for @coachSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get coachSkip;

  /// No description provided for @coachWelcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب معنا: سجّل بضاعة، وبعدها بيع أول فاتورة.'**
  String get coachWelcomeBody;

  /// No description provided for @coachProductsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المخزن»'**
  String get coachProductsTitle;

  /// No description provided for @coachProductsBody.
  ///
  /// In ar, this message translates to:
  /// **'هون بتسجل اللي جبته من المورد.'**
  String get coachProductsBody;

  /// No description provided for @coachAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «+ بضاعة»'**
  String get coachAddTitle;

  /// No description provided for @coachAddBody.
  ///
  /// In ar, this message translates to:
  /// **'من هون بتبدأ تسجيل البضاعة.'**
  String get coachAddBody;

  /// No description provided for @coachScanTitle.
  ///
  /// In ar, this message translates to:
  /// **'امسح أي صنف عندك'**
  String get coachScanTitle;

  /// No description provided for @coachScanBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب هلأ، على علبة قدامك.'**
  String get coachScanBody;

  /// No description provided for @coachNextTitle.
  ///
  /// In ar, this message translates to:
  /// **'كمّل للمورد'**
  String get coachNextTitle;

  /// No description provided for @coachNextBody.
  ///
  /// In ar, this message translates to:
  /// **'بعدها بتكتب سعر الشراء وسعر البيع.'**
  String get coachNextBody;

  /// No description provided for @coachSellTitle.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «بيع»'**
  String get coachSellTitle;

  /// No description provided for @coachSellBody.
  ///
  /// In ar, this message translates to:
  /// **'هون بتعمل فاتورة الزبون.'**
  String get coachSellBody;

  /// No description provided for @otpNoSmsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما وصلتك الرسالة؟'**
  String get otpNoSmsTitle;

  /// No description provided for @otpNoSmsBody.
  ///
  /// In ar, this message translates to:
  /// **'احكي معنا على واتساب ومنعطيك الرمز.'**
  String get otpNoSmsBody;

  /// No description provided for @otpNoSmsAction.
  ///
  /// In ar, this message translates to:
  /// **'اطلب الرمز على واتساب'**
  String get otpNoSmsAction;

  /// No description provided for @goodsPieces.
  ///
  /// In ar, this message translates to:
  /// **'{count} قطعة'**
  String goodsPieces(String count);

  /// No description provided for @goodsKilosValue.
  ///
  /// In ar, this message translates to:
  /// **'{kilos} كغ'**
  String goodsKilosValue(String kilos);

  /// No description provided for @goodsCartonsValue.
  ///
  /// In ar, this message translates to:
  /// **'{cartons} كرتونة، {pieces} قطعة'**
  String goodsCartonsValue(String cartons, String pieces);

  /// No description provided for @goodsPieceCost.
  ///
  /// In ar, this message translates to:
  /// **'القطعة {price}'**
  String goodsPieceCost(String price);

  /// No description provided for @otpWhatsappText.
  ///
  /// In ar, this message translates to:
  /// **'بدي رمز تفعيل حسبة لرقم {phone}'**
  String otpWhatsappText(String phone);

  /// No description provided for @goodsInvoiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة مشتريات'**
  String get goodsInvoiceTitle;

  /// No description provided for @goodsBarcode.
  ///
  /// In ar, this message translates to:
  /// **'الباركود'**
  String get goodsBarcode;

  /// No description provided for @goodsBarcodeRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم الباركود'**
  String get goodsBarcodeRequired;

  /// No description provided for @goodsSellCarton.
  ///
  /// In ar, this message translates to:
  /// **'سعر بيع الكرتونة'**
  String get goodsSellCarton;

  /// No description provided for @goodsCartonPriceLow.
  ///
  /// In ar, this message translates to:
  /// **'أعلى من سعر القطعة'**
  String get goodsCartonPriceLow;

  /// No description provided for @supplierProducts.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف'**
  String get supplierProducts;

  /// No description provided for @supplierInvoices.
  ///
  /// In ar, this message translates to:
  /// **'فواتير المورد'**
  String get supplierInvoices;

  /// No description provided for @supplierPayments.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get supplierPayments;

  /// No description provided for @supplierNoPayments.
  ///
  /// In ar, this message translates to:
  /// **'لسا ما في دفعات'**
  String get supplierNoPayments;

  /// No description provided for @supplierTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get supplierTime;

  /// No description provided for @supplierPieces.
  ///
  /// In ar, this message translates to:
  /// **'القطع'**
  String get supplierPieces;

  /// No description provided for @supplierBy.
  ///
  /// In ar, this message translates to:
  /// **'سجّلها'**
  String get supplierBy;

  /// No description provided for @supplierFinalPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر النهائي'**
  String get supplierFinalPrice;

  /// No description provided for @supplierPaymentDetail.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الدفعة'**
  String get supplierPaymentDetail;

  /// No description provided for @supplierMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get supplierMethod;

  /// No description provided for @moreWeb.
  ///
  /// In ar, this message translates to:
  /// **'لوحة التحكم على الويب'**
  String get moreWeb;

  /// No description provided for @moreWebSub.
  ///
  /// In ar, this message translates to:
  /// **'افتحها في المتصفح'**
  String get moreWebSub;

  /// No description provided for @supplierInvoiceNumber.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة رقم {number}'**
  String supplierInvoiceNumber(String number);

  /// No description provided for @printAction.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get printAction;

  /// No description provided for @printPrinter.
  ///
  /// In ar, this message translates to:
  /// **'الطابعة'**
  String get printPrinter;

  /// No description provided for @printPaper.
  ///
  /// In ar, this message translates to:
  /// **'عرض الورق'**
  String get printPaper;

  /// No description provided for @printPaper58.
  ///
  /// In ar, this message translates to:
  /// **'58 ملم'**
  String get printPaper58;

  /// No description provided for @printPaper80.
  ///
  /// In ar, this message translates to:
  /// **'80 ملم'**
  String get printPaper80;

  /// No description provided for @printNeedsPermission.
  ///
  /// In ar, this message translates to:
  /// **'اسمح للتطبيق باستخدام البلوتوث عشان يوصل للطابعة.'**
  String get printNeedsPermission;

  /// No description provided for @printBluetoothOff.
  ///
  /// In ar, this message translates to:
  /// **'البلوتوث مطفي. شغّله من إعدادات الجوال، وبعدها اضغط «إعادة المحاولة».'**
  String get printBluetoothOff;

  /// No description provided for @printNoPrinters.
  ///
  /// In ar, this message translates to:
  /// **'ما في طابعة مقترنة. شغّل الطابعة واقرنها من إعدادات البلوتوث في الجوال، وبعدها اضغط «إعادة المحاولة».'**
  String get printNoPrinters;

  /// No description provided for @printRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get printRetry;

  /// No description provided for @printNow.
  ///
  /// In ar, this message translates to:
  /// **'اطبع'**
  String get printNow;

  /// No description provided for @printing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الطباعة…'**
  String get printing;

  /// No description provided for @printDone.
  ///
  /// In ar, this message translates to:
  /// **'انبعتت للطابعة.'**
  String get printDone;

  /// No description provided for @printFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نطبع. تأكد إن الطابعة شغالة وقريبة من الجوال، وجرّب مرة ثانية.'**
  String get printFailed;

  /// No description provided for @printOther.
  ///
  /// In ar, this message translates to:
  /// **'طابعة ثانية أو ملف PDF'**
  String get printOther;

  /// No description provided for @docSale.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة مبيعات'**
  String get docSale;

  /// No description provided for @docSaleReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع مبيعات'**
  String get docSaleReturn;

  /// No description provided for @docPurchase.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة مشتريات'**
  String get docPurchase;

  /// No description provided for @docPurchaseReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع مشتريات'**
  String get docPurchaseReturn;

  /// No description provided for @docThanks.
  ///
  /// In ar, this message translates to:
  /// **'شكراً لتعاملكم معنا'**
  String get docThanks;

  /// No description provided for @docSupplier.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get docSupplier;

  /// No description provided for @docForInvoice.
  ///
  /// In ar, this message translates to:
  /// **'عن الفاتورة'**
  String get docForInvoice;

  /// No description provided for @docReturned.
  ///
  /// In ar, this message translates to:
  /// **'المرتجعات'**
  String get docReturned;

  /// No description provided for @docToDebt.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم من الدين'**
  String get docToDebt;

  /// No description provided for @docToCredit.
  ///
  /// In ar, this message translates to:
  /// **'يرجع لرصيد الزبون'**
  String get docToCredit;

  /// No description provided for @docToBalance.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم من حساب المورد'**
  String get docToBalance;

  /// No description provided for @docRefunded.
  ///
  /// In ar, this message translates to:
  /// **'يُعاد للزبون نقداً'**
  String get docRefunded;

  /// No description provided for @docRefundFromSupplier.
  ///
  /// In ar, this message translates to:
  /// **'يردّه المورد نقداً'**
  String get docRefundFromSupplier;

  /// No description provided for @docDamaged.
  ///
  /// In ar, this message translates to:
  /// **'تالفة'**
  String get docDamaged;

  /// No description provided for @docOffShelf.
  ///
  /// In ar, this message translates to:
  /// **'خارج المخزن'**
  String get docOffShelf;

  /// No description provided for @retHelp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكمية المرتجعة من كل صنف.'**
  String get retHelp;

  /// No description provided for @retQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية المرتجعة'**
  String get retQuantity;

  /// No description provided for @retDamaged.
  ///
  /// In ar, this message translates to:
  /// **'تالفة، ما بترجع للمخزن'**
  String get retDamaged;

  /// No description provided for @retOffShelf.
  ///
  /// In ar, this message translates to:
  /// **'مش موجودة بالمخزن، رجعت تالفة من زبون'**
  String get retOffShelf;

  /// No description provided for @retReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإرجاع'**
  String get retReason;

  /// No description provided for @retReasonDamaged.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة تالفة'**
  String get retReasonDamaged;

  /// No description provided for @retReasonExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية الصلاحية'**
  String get retReasonExpired;

  /// No description provided for @retReasonWrong.
  ///
  /// In ar, this message translates to:
  /// **'صنف غلط'**
  String get retReasonWrong;

  /// No description provided for @retReasonDispute.
  ///
  /// In ar, this message translates to:
  /// **'خلاف على البضاعة'**
  String get retReasonDispute;

  /// No description provided for @retReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الإرجاع.'**
  String get retReasonRequired;

  /// No description provided for @retChooseLine.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كمية لصنف واحد على الأقل.'**
  String get retChooseLine;

  /// No description provided for @retValue.
  ///
  /// In ar, this message translates to:
  /// **'قيمة المرتجع'**
  String get retValue;

  /// No description provided for @retConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سجّل المرتجع'**
  String get retConfirm;

  /// No description provided for @retDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل المرتجع'**
  String get retDoneTitle;

  /// No description provided for @retClose.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get retClose;

  /// No description provided for @retAction.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get retAction;

  /// No description provided for @retToSupplier.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع للمورد'**
  String get retToSupplier;

  /// No description provided for @returnsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المرتجعات'**
  String get returnsTitle;

  /// No description provided for @returnsSub.
  ///
  /// In ar, this message translates to:
  /// **'من الزبائن وللموردين'**
  String get returnsSub;

  /// No description provided for @returnsSales.
  ///
  /// In ar, this message translates to:
  /// **'من الزبائن'**
  String get returnsSales;

  /// No description provided for @returnsPurchases.
  ///
  /// In ar, this message translates to:
  /// **'للموردين'**
  String get returnsPurchases;

  /// No description provided for @returnsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مرتجعات في هذه الفترة.'**
  String get returnsEmpty;

  /// No description provided for @returnsEmptySalesHow.
  ///
  /// In ar, this message translates to:
  /// **'لإرجاع بضاعة من زبون: افتح فاتورته من «المبيعات» واضغط «مرتجع».'**
  String get returnsEmptySalesHow;

  /// No description provided for @returnsEmptyPurchasesHow.
  ///
  /// In ar, this message translates to:
  /// **'لإرجاع بضاعة للمورد: افتح فاتورته من «المشتريات» واضغط «إرجاع للمورد».'**
  String get returnsEmptyPurchasesHow;

  /// No description provided for @purchasesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get purchasesTitle;

  /// No description provided for @purchasesSub.
  ///
  /// In ar, this message translates to:
  /// **'فواتير الموردين'**
  String get purchasesSub;

  /// No description provided for @purchasesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا مشتريات في هذه الفترة.'**
  String get purchasesEmpty;

  /// No description provided for @purchasesAdd.
  ///
  /// In ar, this message translates to:
  /// **'+ فاتورة'**
  String get purchasesAdd;

  /// No description provided for @homePurchasesToday.
  ///
  /// In ar, this message translates to:
  /// **'مشتريات اليوم'**
  String get homePurchasesToday;

  /// No description provided for @homeReturnsToday.
  ///
  /// In ar, this message translates to:
  /// **'مرتجعات اليوم'**
  String get homeReturnsToday;

  /// No description provided for @salesNetOfReturns.
  ///
  /// In ar, this message translates to:
  /// **'بعد خصم مرتجعات {returns} من {gross}'**
  String salesNetOfReturns(String returns, String gross);

  /// No description provided for @collectionsAtSale.
  ///
  /// In ar, this message translates to:
  /// **'عند البيع'**
  String get collectionsAtSale;

  /// No description provided for @collectionsRepayments.
  ///
  /// In ar, this message translates to:
  /// **'سداد ديون'**
  String get collectionsRepayments;

  /// No description provided for @collectionsRefunded.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع نقداً للزبائن'**
  String get collectionsRefunded;

  /// No description provided for @collectionsNet.
  ///
  /// In ar, this message translates to:
  /// **'الصافي في الصندوق'**
  String get collectionsNet;

  /// No description provided for @collectionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في سداد ديون اليوم.'**
  String get collectionsEmpty;

  /// No description provided for @debtorsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في ديون مفتوحة.'**
  String get debtorsEmpty;

  /// No description provided for @movePurchase.
  ///
  /// In ar, this message translates to:
  /// **'مشتريات'**
  String get movePurchase;

  /// No description provided for @movePurchaseReturn.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع مشتريات'**
  String get movePurchaseReturn;

  /// No description provided for @moreSectionPurchases.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات والموردين'**
  String get moreSectionPurchases;

  /// No description provided for @printTitle.
  ///
  /// In ar, this message translates to:
  /// **'طباعة {title} {number}'**
  String printTitle(String title, String number);

  /// No description provided for @docReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب: {reason}'**
  String docReason(String reason);

  /// No description provided for @retTitleSale.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع من الفاتورة #{id}'**
  String retTitleSale(String id);

  /// No description provided for @retTitlePurchase.
  ///
  /// In ar, this message translates to:
  /// **'إرجاع من الفاتورة #{id}'**
  String retTitlePurchase(String id);

  /// No description provided for @retAvailable.
  ///
  /// In ar, this message translates to:
  /// **'المتاح للإرجاع: {quantity}'**
  String retAvailable(String quantity);

  /// No description provided for @retTooMuch.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى {max}'**
  String retTooMuch(String max);

  /// No description provided for @purchaseReturned.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع {amount}'**
  String purchaseReturned(String amount);

  /// No description provided for @purchasePieces.
  ///
  /// In ar, this message translates to:
  /// **'{quantity} قطعة'**
  String purchasePieces(String quantity);

  /// No description provided for @purchaseLineReturned.
  ///
  /// In ar, this message translates to:
  /// **'أُرجع منها {quantity}'**
  String purchaseLineReturned(String quantity);

  /// No description provided for @homeOwedSuppliers.
  ///
  /// In ar, this message translates to:
  /// **'للموردين {amount}'**
  String homeOwedSuppliers(String amount);

  /// No description provided for @homeReturnsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مرتجع'**
  String homeReturnsCount(int count);

  /// No description provided for @debtorsOpen.
  ///
  /// In ar, this message translates to:
  /// **'ديون مفتوحة: {count}'**
  String debtorsOpen(int count);

  /// No description provided for @subtotalWord.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get subtotalWord;

  /// No description provided for @discountWord.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get discountWord;

  /// No description provided for @addDiscount.
  ///
  /// In ar, this message translates to:
  /// **'خصم على الفاتورة'**
  String get addDiscount;

  /// No description provided for @removeDiscount.
  ///
  /// In ar, this message translates to:
  /// **'بدون خصم'**
  String get removeDiscount;

  /// No description provided for @discountLabel.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ الخصم'**
  String get discountLabel;

  /// No description provided for @phDiscount.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 1'**
  String get phDiscount;

  /// No description provided for @discountMakeIt.
  ///
  /// In ar, this message translates to:
  /// **'اجعلها {amount}'**
  String discountMakeIt(String amount);

  /// No description provided for @discountHint.
  ///
  /// In ar, this message translates to:
  /// **'المجموع {subtotal} · بعد الخصم {total}'**
  String discountHint(String subtotal, String total);

  /// No description provided for @discountErrorInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغ الخصم بالأرقام، مثل 1 أو 0.50.'**
  String get discountErrorInvalid;

  /// No description provided for @discountErrorTooBig.
  ///
  /// In ar, this message translates to:
  /// **'الخصم لازم يكون أقل من مجموع الفاتورة.'**
  String get discountErrorTooBig;

  /// No description provided for @invItem.
  ///
  /// In ar, this message translates to:
  /// **'الصنف'**
  String get invItem;

  /// No description provided for @invQty.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get invQty;

  /// No description provided for @invPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get invPrice;

  /// No description provided for @invAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get invAmount;

  /// No description provided for @invPayment.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get invPayment;

  /// No description provided for @invItemsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد الأصناف: {count}'**
  String invItemsCount(int count);

  /// No description provided for @goodsLoose.
  ///
  /// In ar, this message translates to:
  /// **'قطع زيادة (كرتونة مفتوحة)'**
  String get goodsLoose;

  /// No description provided for @goodsLooseTooMany.
  ///
  /// In ar, this message translates to:
  /// **'هذا العدد كرتونة أو أكثر؛ زِد عدد الكراتين بدلاً منه.'**
  String get goodsLooseTooMany;

  /// No description provided for @goodsCartonsLooseValue.
  ///
  /// In ar, this message translates to:
  /// **'{cartons} كرتونة + {loose} قطعة، {pieces} قطعة'**
  String goodsCartonsLooseValue(String cartons, String loose, String pieces);

  /// No description provided for @purchaseCartonsLoose.
  ///
  /// In ar, this message translates to:
  /// **'{cartons} كرتونة + {loose} قطعة'**
  String purchaseCartonsLoose(String cartons, String loose);

  /// No description provided for @goodsLooseFact.
  ///
  /// In ar, this message translates to:
  /// **'قطع زيادة'**
  String get goodsLooseFact;

  /// No description provided for @priceOfPiece.
  ///
  /// In ar, this message translates to:
  /// **'سعر القطعة'**
  String get priceOfPiece;

  /// No description provided for @priceOfPack.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكرتونة'**
  String get priceOfPack;

  /// No description provided for @priceOfKg.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكيلو'**
  String get priceOfKg;

  /// No description provided for @priceDecrease.
  ///
  /// In ar, this message translates to:
  /// **'رخّص سعر {name}'**
  String priceDecrease(String name);

  /// No description provided for @priceIncrease.
  ///
  /// In ar, this message translates to:
  /// **'غلّي سعر {name}'**
  String priceIncrease(String name);

  /// No description provided for @priceType.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر {name}'**
  String priceType(String name);

  /// No description provided for @priceEditedNote.
  ///
  /// In ar, this message translates to:
  /// **'سعر معدّل · الأصلي {price}'**
  String priceEditedNote(String price);

  /// No description provided for @priceRestore.
  ///
  /// In ar, this message translates to:
  /// **'رجّع الأصلي'**
  String get priceRestore;

  /// No description provided for @priceBelowCost.
  ///
  /// In ar, this message translates to:
  /// **'أقل من سعر الشراء ({cost})'**
  String priceBelowCost(String cost);

  /// No description provided for @priceSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعر {name}'**
  String priceSheetTitle(String name);

  /// No description provided for @priceSheetOriginal.
  ///
  /// In ar, this message translates to:
  /// **'السعر الأصلي {price}'**
  String priceSheetOriginal(String price);

  /// No description provided for @priceSheetCost.
  ///
  /// In ar, this message translates to:
  /// **'الشراء {cost}'**
  String priceSheetCost(String cost);

  /// No description provided for @priceSheetField.
  ///
  /// In ar, this message translates to:
  /// **'السعر لهذه البيعة'**
  String get priceSheetField;

  /// No description provided for @priceSheetNote.
  ///
  /// In ar, this message translates to:
  /// **'التعديل لهذه البيعة فقط. سعر المنتج في المخزن يبقى {price}، والسعر الجديد يظهر على الفاتورة.'**
  String priceSheetNote(String price);

  /// No description provided for @priceSheetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اعتمد {price}'**
  String priceSheetConfirm(String price);

  /// No description provided for @priceErrorZero.
  ///
  /// In ar, this message translates to:
  /// **'السعر يجب أن يكون أكبر من صفر.'**
  String get priceErrorZero;

  /// No description provided for @stockValueTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيمة البضاعة في المخزن'**
  String get stockValueTitle;

  /// No description provided for @stockValueAtCost.
  ///
  /// In ar, this message translates to:
  /// **'بسعر الشراء'**
  String get stockValueAtCost;

  /// No description provided for @stockValueAtSelling.
  ///
  /// In ar, this message translates to:
  /// **'لو بيعت كلها بسعر البيع'**
  String get stockValueAtSelling;

  /// No description provided for @stockValueMissingCost.
  ///
  /// In ar, this message translates to:
  /// **'أصناف بلا سعر شراء: {count} — غير محسوبة'**
  String stockValueMissingCost(String count);

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccountTitle;

  /// No description provided for @moreDeleteAccountSub.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك أو إغلاق المتجر نهائياً'**
  String get moreDeleteAccountSub;

  /// No description provided for @morePrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get morePrivacy;

  /// No description provided for @morePrivacySub.
  ///
  /// In ar, this message translates to:
  /// **'كيف تُجمع بياناتك وتُحفظ'**
  String get morePrivacySub;

  /// No description provided for @deleteAccountStaffBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف اسمك ورقم جوالك وكلمة مرورك ويُسجَّل خروجك من كل الأجهزة. تبقى عمليات المتجر التي سجّلتها (مبيعات، دفعات) لأنها من سجلات المتجر، باسم «حساب محذوف». لا يمكن التراجع.'**
  String get deleteAccountStaffBody;

  /// No description provided for @deleteAccountOwnerBody.
  ///
  /// In ar, this message translates to:
  /// **'حسابك هو حساب صاحب متجر «{store}». حذفه يغلق المتجر: يُسجَّل خروج كل الموظفين فوراً، ثم يُحذف المتجر وكل بياناته (الأصناف، الزبائن، المبيعات، الديون، الموردون) بعد {days} يوماً. يمكنك الإلغاء قبل ذلك من موقع حسبة.'**
  String deleteAccountOwnerBody(String store, int days);

  /// No description provided for @deleteAccountStoreLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المتجر «{store}» للتأكيد'**
  String deleteAccountStoreLabel(String store);

  /// No description provided for @deleteAccountPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور لتأكيد الحذف.'**
  String get deleteAccountPasswordRequired;

  /// No description provided for @deleteAccountStoreRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المتجر لتأكيد الحذف.'**
  String get deleteAccountStoreRequired;

  /// No description provided for @deleteAccountPending.
  ///
  /// In ar, this message translates to:
  /// **'في الجوال مبيعات أو دفعات لم تُرسل بعد. أرسلها من «المزامنة» أولاً، ثم احذف الحساب.'**
  String get deleteAccountPending;

  /// No description provided for @deleteAccountStaffConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابي نهائياً'**
  String get deleteAccountStaffConfirm;

  /// No description provided for @deleteAccountOwnerConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق المتجر وحذفه'**
  String get deleteAccountOwnerConfirm;

  /// No description provided for @deleteAccountDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلب الحذف'**
  String get deleteAccountDoneTitle;

  /// No description provided for @deleteAccountDone.
  ///
  /// In ar, this message translates to:
  /// **'حُذف حسابك وسُجّل خروجك.'**
  String get deleteAccountDone;

  /// No description provided for @deleteAccountScheduled.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف المتجر وكل بياناته في {date}. سُجّل خروج الجميع، ويمكنك الإلغاء قبل ذلك من موقع حسبة.'**
  String deleteAccountScheduled(String date);

  /// No description provided for @deleteAccountAlreadyScheduled.
  ///
  /// In ar, this message translates to:
  /// **'طلبت حذف هذا المتجر من قبل. يمكنك الإلغاء من موقع حسبة قبل الموعد.'**
  String get deleteAccountAlreadyScheduled;

  /// No description provided for @deleteAccountOk.
  ///
  /// In ar, this message translates to:
  /// **'حسناً'**
  String get deleteAccountOk;

  /// No description provided for @cancelReturnAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المرتجع'**
  String get cancelReturnAction;

  /// No description provided for @cancelReturnTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء المرتجع على الفاتورة #{id}'**
  String cancelReturnTitle(int id);

  /// No description provided for @cancelReturnEffectsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي يحدث عند الإلغاء:'**
  String get cancelReturnEffectsTitle;

  /// No description provided for @cancelSaleReturnStock.
  ///
  /// In ar, this message translates to:
  /// **'تخرج الأصناف المرتجعة من المخزون مرة أخرى.'**
  String get cancelSaleReturnStock;

  /// No description provided for @cancelSaleReturnDebt.
  ///
  /// In ar, this message translates to:
  /// **'يعود {amount} على دين {name}.'**
  String cancelSaleReturnDebt(String amount, String name);

  /// No description provided for @cancelSaleReturnCredit.
  ///
  /// In ar, this message translates to:
  /// **'يُسحب {amount} من رصيد {name}، وإن لم يكفِ عاد على دينه.'**
  String cancelSaleReturnCredit(String amount, String name);

  /// No description provided for @cancelSaleReturnRefund.
  ///
  /// In ar, this message translates to:
  /// **'رُدّ للزبون {amount} نقداً: استرجعه منه.'**
  String cancelSaleReturnRefund(String amount);

  /// No description provided for @cancelPurchaseReturnStock.
  ///
  /// In ar, this message translates to:
  /// **'تعود الأصناف إلى المخزون.'**
  String get cancelPurchaseReturnStock;

  /// No description provided for @cancelPurchaseReturnBalance.
  ///
  /// In ar, this message translates to:
  /// **'يعود {amount} إلى رصيد {name}.'**
  String cancelPurchaseReturnBalance(String amount, String name);

  /// No description provided for @cancelPurchaseReturnRefund.
  ///
  /// In ar, this message translates to:
  /// **'ردّ المورد {amount}: أعده إليه.'**
  String cancelPurchaseReturnRefund(String amount);

  /// No description provided for @cancelReturnKept.
  ///
  /// In ar, this message translates to:
  /// **'يبقى المرتجع في السجل بحالة «ملغى» مع السبب.'**
  String get cancelReturnKept;

  /// No description provided for @cancelReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإلغاء'**
  String get cancelReasonLabel;

  /// No description provided for @cancelReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الإلغاء — يُحفظ في سجل التدقيق'**
  String get cancelReasonRequired;

  /// No description provided for @cancelForbidden.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء للمالك أو المدير فقط.'**
  String get cancelForbidden;

  /// No description provided for @cancelNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال — لم يُلغَ شيء. أعد المحاولة.'**
  String get cancelNetwork;

  /// No description provided for @cancelDone.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء المرتجع.'**
  String get cancelDone;

  /// No description provided for @returnVoidedBadge.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get returnVoidedBadge;

  /// No description provided for @returnVoidedNote.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي هذا المرتجع: {reason}'**
  String returnVoidedNote(String reason);

  /// No description provided for @productDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصنف نهائياً'**
  String get productDelete;

  /// No description provided for @productDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}» نهائياً؟'**
  String productDeleteTitle(String name);

  /// No description provided for @productDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف لم يُبع ولم يُشترَ ولم تُعدَّل كميته، فيُحذف كأنه لم يُضَف. لا يمكن التراجع عن الحذف. لإخفائه فقط استخدم «إيقاف».'**
  String get productDeleteBody;

  /// No description provided for @productDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف الصنف.'**
  String get productDeleted;

  /// No description provided for @moveReturnVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء مرتجع'**
  String get moveReturnVoid;

  /// No description provided for @movePurchaseVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء فاتورة مورد'**
  String get movePurchaseVoid;

  /// No description provided for @movePurchaseReturnVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء مرتجع مشتريات'**
  String get movePurchaseReturnVoid;

  /// No description provided for @moveAdjustmentReversal.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن تعديل'**
  String get moveAdjustmentReversal;

  /// No description provided for @stockOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'نفد مخزون {name}'**
  String stockOutTitle(String name);

  /// No description provided for @stockOutLeft.
  ///
  /// In ar, this message translates to:
  /// **'المتوفر {quantity} فقط — لا يُباع أكثر من المخزون.'**
  String stockOutLeft(String quantity);

  /// No description provided for @stockOutEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يُباع بالسالب. إذا عندك منه على الرف، اجرده الآن وكمّل البيع.'**
  String get stockOutEmpty;

  /// No description provided for @stockOutEmployee.
  ///
  /// In ar, this message translates to:
  /// **'لا يُباع بالسالب. اطلب من المالك أو المدير جرده.'**
  String get stockOutEmployee;

  /// No description provided for @stockCountAction.
  ///
  /// In ar, this message translates to:
  /// **'جرد'**
  String get stockCountAction;

  /// No description provided for @quickAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'صنف جديد — أضِفه وبِعه'**
  String get quickAddTitle;

  /// No description provided for @quickAddBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الباركود غير مسجَّل. اكتب اسمه وسعره وكم عندك منه على الرف: يُضاف للمخزون ولفاتورة الزبون مباشرة.'**
  String get quickAddBody;

  /// No description provided for @quickAddShelf.
  ///
  /// In ar, this message translates to:
  /// **'الموجود على الرف'**
  String get quickAddShelf;

  /// No description provided for @quickAddShelfInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كمية أكبر من صفر حتى تبيعه'**
  String get quickAddShelfInvalid;

  /// No description provided for @quickAddSave.
  ///
  /// In ar, this message translates to:
  /// **'أضِف وبِع'**
  String get quickAddSave;

  /// No description provided for @quickAddDone.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف {name} للمخزون والفاتورة'**
  String quickAddDone(String name);

  /// No description provided for @holdCart.
  ///
  /// In ar, this message translates to:
  /// **'علّق'**
  String get holdCart;

  /// No description provided for @holdTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعليق فاتورة الزبون'**
  String get holdTitle;

  /// No description provided for @holdBody.
  ///
  /// In ar, this message translates to:
  /// **'تبقى محفوظة على هذا الجوال حتى ترجع لها، حتى لو أُغلق التطبيق. لا يُسجَّل بيع ولا يُخصم مخزون قبل الدفع.'**
  String get holdBody;

  /// No description provided for @holdLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الزبون أو علامة'**
  String get holdLabel;

  /// No description provided for @holdLabelHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: أبو أحمد'**
  String get holdLabelHint;

  /// No description provided for @holdConfirm.
  ///
  /// In ar, this message translates to:
  /// **'علّق وابدأ زبوناً جديداً'**
  String get holdConfirm;

  /// No description provided for @holdDone.
  ///
  /// In ar, this message translates to:
  /// **'عُلّقت فاتورة {label}'**
  String holdDone(String label);

  /// No description provided for @heldTitle.
  ///
  /// In ar, this message translates to:
  /// **'فواتير معلّقة'**
  String get heldTitle;

  /// No description provided for @heldUnnamed.
  ///
  /// In ar, this message translates to:
  /// **'زبون {count}'**
  String heldUnnamed(int count);

  /// No description provided for @heldSwapTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة الزبون الحالي مفتوحة'**
  String get heldSwapTitle;

  /// No description provided for @heldSwapBody.
  ///
  /// In ar, this message translates to:
  /// **'تُعلَّق الفاتورة المفتوحة الآن، وتُفتح فاتورة {label} لتكمّلها.'**
  String heldSwapBody(String label);

  /// No description provided for @heldSwapConfirm.
  ///
  /// In ar, this message translates to:
  /// **'علّق الحالية وافتح'**
  String get heldSwapConfirm;

  /// No description provided for @heldOpened.
  ///
  /// In ar, this message translates to:
  /// **'فُتحت فاتورة {label}'**
  String heldOpened(String label);

  /// No description provided for @heldDiscard.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get heldDiscard;

  /// No description provided for @heldDiscardTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف فاتورة {label} المعلّقة؟'**
  String heldDiscardTitle(String label);

  /// No description provided for @heldDiscardBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يُبَع منها شيء، فلا يتغير مخزون ولا دين.'**
  String get heldDiscardBody;

  /// No description provided for @heldStockChanged.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر المخزون منذ التعليق — راجع الأسطر المعلَّمة قبل الدفع.'**
  String get heldStockChanged;

  /// No description provided for @transfersPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار حوالة · {count}'**
  String transfersPending(int count);

  /// No description provided for @homeHideAmounts.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المبالغ'**
  String get homeHideAmounts;

  /// No description provided for @homeShowAmounts.
  ///
  /// In ar, this message translates to:
  /// **'إظهار المبالغ'**
  String get homeShowAmounts;

  /// No description provided for @salesThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get salesThisWeek;

  /// No description provided for @salesThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get salesThisMonth;

  /// No description provided for @salesTotalTitle.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المبيعات'**
  String get salesTotalTitle;

  /// No description provided for @salesTotalCash.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المبيعات النقدية'**
  String get salesTotalCash;

  /// No description provided for @salesTotalCredit.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المبيعات الآجلة'**
  String get salesTotalCredit;

  /// No description provided for @salesTotalAllTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر فترة لترى مجموعها'**
  String get salesTotalAllTime;

  /// No description provided for @salesTotalNote.
  ///
  /// In ar, this message translates to:
  /// **'بدون الفواتير الملغاة'**
  String get salesTotalNote;

  /// No description provided for @rxLabel.
  ///
  /// In ar, this message translates to:
  /// **'حساب استقبال الحوالة'**
  String get rxLabel;

  /// No description provided for @rxPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب الذي وصلته الحوالة'**
  String get rxPick;

  /// No description provided for @rxTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب {provider}'**
  String rxTitle(String provider);

  /// No description provided for @rxAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب جديد'**
  String get rxAdd;

  /// No description provided for @rxName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحساب'**
  String get rxName;

  /// No description provided for @rxNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: محفظة المحل'**
  String get rxNameHint;

  /// No description provided for @rxIdentifier.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحساب أو الجوال'**
  String get rxIdentifier;

  /// No description provided for @rxIdentifierHint.
  ///
  /// In ar, this message translates to:
  /// **'الرقم الذي يحوّل إليه الزبون'**
  String get rxIdentifierHint;

  /// No description provided for @rxSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ واختره'**
  String get rxSave;

  /// No description provided for @rxRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب الذي حُوّل إليه المبلغ قبل إتمام البيع.'**
  String get rxRequired;

  /// No description provided for @rxEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب {provider} بعد. أضِفه هنا مرة واحدة ويبقى للمرات القادمة.'**
  String rxEmpty(String provider);

  /// No description provided for @rxEmptyEmployee.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب {provider} بعد. اطلب من المالك أو المدير إضافته.'**
  String rxEmptyEmployee(String provider);

  /// No description provided for @rxManage.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحسابات وأرشفتها'**
  String get rxManage;

  /// No description provided for @rxLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الحسابات. تحقّق من الاتصال وأعد المحاولة.'**
  String get rxLoadError;

  /// No description provided for @rxSaveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الحساب. أعد المحاولة.'**
  String get rxSaveError;

  /// No description provided for @homeNetProfit.
  ///
  /// In ar, this message translates to:
  /// **'صافي ربح اليوم'**
  String get homeNetProfit;

  /// No description provided for @homeNetProfitNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد التكلفة والالتزامات'**
  String get homeNetProfitNote;

  /// No description provided for @homeNetLossNote.
  ///
  /// In ar, this message translates to:
  /// **'خسارة بعد التكلفة والالتزامات'**
  String get homeNetLossNote;

  /// No description provided for @profitTitle.
  ///
  /// In ar, this message translates to:
  /// **'صافي ربح اليوم'**
  String get profitTitle;

  /// No description provided for @profitIntro.
  ///
  /// In ar, this message translates to:
  /// **'ما ربحه المحل اليوم بعيدًا عن رأس مال البضاعة والمصاريف الثابتة.'**
  String get profitIntro;

  /// No description provided for @profitSales.
  ///
  /// In ar, this message translates to:
  /// **'ربح المبيعات'**
  String get profitSales;

  /// No description provided for @profitSalesHint.
  ///
  /// In ar, this message translates to:
  /// **'سعر البيع ناقص سعر الشراء لكل صنف بيع'**
  String get profitSalesHint;

  /// No description provided for @profitDiscounts.
  ///
  /// In ar, this message translates to:
  /// **'الخصومات'**
  String get profitDiscounts;

  /// No description provided for @profitReturns.
  ///
  /// In ar, this message translates to:
  /// **'ربح المرتجعات'**
  String get profitReturns;

  /// No description provided for @profitObligations.
  ///
  /// In ar, this message translates to:
  /// **'حصة اليوم من الالتزامات'**
  String get profitObligations;

  /// No description provided for @profitNet.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get profitNet;

  /// No description provided for @profitUncosted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صنف واحد بيع اليوم ليس له سعر شراء، فلم يدخل في الحساب.} =2{صنفان بيعا اليوم ليس لهما سعر شراء، فلم يدخلا في الحساب.} few{{count} أصناف بيعت اليوم ليس لها سعر شراء، فلم تدخل في الحساب.} other{{count} صنفًا بيع اليوم ليس لها سعر شراء، فلم تدخل في الحساب.}}'**
  String profitUncosted(int count);

  /// No description provided for @profitUncostedHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف سعر الشراء من صفحة المنتج ليدخل في الربح.'**
  String get profitUncostedHint;

  /// No description provided for @profitManageObligations.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات'**
  String get profitManageObligations;

  /// No description provided for @profitNoObligations.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف التزامات بعد، مثل الإيجار والكهرباء والرواتب.'**
  String get profitNoObligations;

  /// No description provided for @obTitle.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات'**
  String get obTitle;

  /// No description provided for @obMoreSub.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار والكهرباء والرواتب وأي مصروف ثابت'**
  String get obMoreSub;

  /// No description provided for @obIntro.
  ///
  /// In ar, this message translates to:
  /// **'تُخصم حصة كل يوم منها من صافي الربح في الرئيسية.'**
  String get obIntro;

  /// No description provided for @obEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا التزامات بعد'**
  String get obEmptyTitle;

  /// No description provided for @obEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف مصاريف المحل الثابتة مثل الإيجار والكهرباء والرواتب.'**
  String get obEmptyBody;

  /// No description provided for @obAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة التزام'**
  String get obAdd;

  /// No description provided for @obEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الالتزام'**
  String get obEdit;

  /// No description provided for @obName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get obName;

  /// No description provided for @obNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: إيجار المحل'**
  String get obNameHint;

  /// No description provided for @obAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get obAmount;

  /// No description provided for @obFrequency.
  ///
  /// In ar, this message translates to:
  /// **'كل متى يُدفع'**
  String get obFrequency;

  /// No description provided for @obDaily.
  ///
  /// In ar, this message translates to:
  /// **'يوميًا'**
  String get obDaily;

  /// No description provided for @obWeekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعيًا'**
  String get obWeekly;

  /// No description provided for @obMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهريًا'**
  String get obMonthly;

  /// No description provided for @obYearly.
  ///
  /// In ar, this message translates to:
  /// **'سنويًا'**
  String get obYearly;

  /// No description provided for @obPerDay.
  ///
  /// In ar, this message translates to:
  /// **'حصة اليوم {amount}'**
  String obPerDay(String amount);

  /// No description provided for @obDailyTotal.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم من ربح كل يوم'**
  String get obDailyTotal;

  /// No description provided for @obPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get obPaused;

  /// No description provided for @obActive.
  ///
  /// In ar, this message translates to:
  /// **'يُخصم من الربح'**
  String get obActive;

  /// No description provided for @obDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الالتزام'**
  String get obDelete;

  /// No description provided for @obDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{name}»؟ لن يُخصم من الربح بعد الآن.'**
  String obDeleteBody(String name);

  /// No description provided for @obDeleteAction.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get obDeleteAction;

  /// No description provided for @obSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الالتزام'**
  String get obSave;

  /// No description provided for @obSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ الالتزام'**
  String get obSaved;

  /// No description provided for @obDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف الالتزام'**
  String get obDeleted;

  /// No description provided for @obNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الالتزام.'**
  String get obNameRequired;

  /// No description provided for @obAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغًا أكبر من صفر.'**
  String get obAmountInvalid;

  /// No description provided for @obLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الالتزامات. تحقّق من الاتصال وأعد المحاولة.'**
  String get obLoadError;

  /// No description provided for @obSaveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الالتزام. أعد المحاولة.'**
  String get obSaveError;

  /// No description provided for @payAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب الذي وصل عليه التحويل'**
  String get payAccount;

  /// No description provided for @payAccountPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب (اختياري)'**
  String get payAccountPick;

  /// No description provided for @payAccountChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get payAccountChange;

  /// No description provided for @payAccountRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب (مطلوب)'**
  String get payAccountRequired;

  /// No description provided for @payAccountMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب الذي وصل عليه التحويل قبل التأكيد.'**
  String get payAccountMissing;

  /// No description provided for @homeByAccount.
  ///
  /// In ar, this message translates to:
  /// **'التحصيل حسب الحساب'**
  String get homeByAccount;

  /// No description provided for @homeByAccountNote.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات {sales} · ديون {debts}'**
  String homeByAccountNote(String sales, String debts);

  /// No description provided for @homeByAccountNone.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحصَّل شيء اليوم بعد.'**
  String get homeByAccountNone;

  /// No description provided for @homeAccountUnknown.
  ///
  /// In ar, this message translates to:
  /// **'بدون حساب محدد'**
  String get homeAccountUnknown;

  /// No description provided for @noticeChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات المتجر'**
  String get noticeChannelName;

  /// No description provided for @noticeChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصباح والديون والموردين والمخزون'**
  String get noticeChannelDescription;

  /// No description provided for @noticeMorningTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصباح'**
  String get noticeMorningTitle;

  /// No description provided for @noticeMorningDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون الزبائن: {total} · الزبائن: {count}'**
  String noticeMorningDebts(String total, int count);

  /// No description provided for @noticeMorningDebtsChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر الديون أمس: {change}'**
  String noticeMorningDebtsChange(String change);

  /// No description provided for @noticeMorningSales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات أمس: {total} · الفواتير: {count}'**
  String noticeMorningSales(String total, int count);

  /// No description provided for @noticeMorningSuppliers.
  ///
  /// In ar, this message translates to:
  /// **'عليك للموردين: {amount}'**
  String noticeMorningSuppliers(String amount);

  /// No description provided for @noticeDebtsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ديون مستحقة'**
  String get noticeDebtsTitle;

  /// No description provided for @noticeDebtsDueToday.
  ///
  /// In ar, this message translates to:
  /// **'مستحق اليوم: {count} · {amount}'**
  String noticeDebtsDueToday(int count, String amount);

  /// No description provided for @noticeDebtsOverdue.
  ///
  /// In ar, this message translates to:
  /// **'زبائن متأخرون: {customers} · {amount}'**
  String noticeDebtsOverdue(int customers, String amount);

  /// No description provided for @noticeSuppliersTitle.
  ///
  /// In ar, this message translates to:
  /// **'فواتير موردين لم تُسدَّد'**
  String get noticeSuppliersTitle;

  /// No description provided for @noticeSupplierLine.
  ///
  /// In ar, this message translates to:
  /// **'{name}: {amount} · منذ {days} يوم'**
  String noticeSupplierLine(String name, String amount, int days);

  /// No description provided for @noticeSuppliersMore.
  ///
  /// In ar, this message translates to:
  /// **'وموردون آخرون: {count}'**
  String noticeSuppliersMore(int count);

  /// No description provided for @noticeLowStockTitle.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة قاربت على النفاد'**
  String get noticeLowStockTitle;

  /// No description provided for @noticeLowStockNew.
  ///
  /// In ar, this message translates to:
  /// **'أصناف نزلت تحت الحد الأدنى: {count}'**
  String noticeLowStockNew(int count);

  /// No description provided for @noticeLowStockTotals.
  ///
  /// In ar, this message translates to:
  /// **'تحت الحد الآن: {low} · نفد: {out}'**
  String noticeLowStockTotals(int low, int out);

  /// No description provided for @noticeSubscriptionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك ينتهي قريبًا'**
  String get noticeSubscriptionTitle;

  /// No description provided for @noticeSubscriptionBody.
  ///
  /// In ar, this message translates to:
  /// **'الأيام الباقية في اشتراك المتجر: {days}. جدّده ليبقى المتجر يعمل بلا توقف.'**
  String noticeSubscriptionBody(int days);

  /// No description provided for @noticeUnsyncedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات لم تُرسل بعد'**
  String get noticeUnsyncedTitle;

  /// No description provided for @noticeUnsyncedBody.
  ///
  /// In ar, this message translates to:
  /// **'عمليات محفوظة على الهاتف: {count}، أقدمها منذ {hours} ساعة. افتح التطبيق وهو متصل بالإنترنت لإرسالها.'**
  String noticeUnsyncedBody(int count, int hours);

  /// No description provided for @noticeHeldTitle.
  ///
  /// In ar, this message translates to:
  /// **'سلات معلقة'**
  String get noticeHeldTitle;

  /// No description provided for @noticeHeldBody.
  ///
  /// In ar, this message translates to:
  /// **'سلات ما زالت معلقة على الصندوق: {count}. أكملها أو احذفها قبل الإغلاق.'**
  String noticeHeldBody(int count);

  /// No description provided for @noticeEveningTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص اليوم'**
  String get noticeEveningTitle;

  /// No description provided for @noticeEveningSales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم: {total} · الفواتير: {count}'**
  String noticeEveningSales(String total, int count);

  /// No description provided for @noticeEveningProfit.
  ///
  /// In ar, this message translates to:
  /// **'صافي الربح: {amount}'**
  String noticeEveningProfit(String amount);

  /// No description provided for @noticeEveningCollected.
  ///
  /// In ar, this message translates to:
  /// **'المحصَّل اليوم: {amount}'**
  String noticeEveningCollected(String amount);

  /// No description provided for @alertsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات'**
  String get alertsTitle;

  /// No description provided for @alertsDebtsTotal.
  ///
  /// In ar, this message translates to:
  /// **'ديون الزبائن'**
  String get alertsDebtsTotal;

  /// No description provided for @alertsOwedSuppliers.
  ///
  /// In ar, this message translates to:
  /// **'عليك للموردين'**
  String get alertsOwedSuppliers;

  /// No description provided for @alertsSuppliersSection.
  ///
  /// In ar, this message translates to:
  /// **'موردون لم تُسدَّد فواتيرهم'**
  String get alertsSuppliersSection;

  /// No description provided for @alertsSupplierSince.
  ///
  /// In ar, this message translates to:
  /// **'أقدم فاتورة منذ {days} يوم'**
  String alertsSupplierSince(int days);

  /// No description provided for @alertsNeedsAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباهك'**
  String get alertsNeedsAttention;

  /// No description provided for @alertsOutOfStock.
  ///
  /// In ar, this message translates to:
  /// **'نفد من المخزون: {count}'**
  String alertsOutOfStock(int count);

  /// No description provided for @alertsSubscription.
  ///
  /// In ar, this message translates to:
  /// **'الأيام الباقية في الاشتراك: {days}'**
  String alertsSubscription(int days);

  /// No description provided for @alertsUnsynced.
  ///
  /// In ar, this message translates to:
  /// **'عمليات لم تُرسل: {count}'**
  String alertsUnsynced(int count);

  /// No description provided for @alertsHeld.
  ///
  /// In ar, this message translates to:
  /// **'سلات معلقة: {count}'**
  String alertsHeld(int count);

  /// No description provided for @alertsLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التنبيهات.'**
  String get alertsLoadError;

  /// No description provided for @alertsPermissionOff.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات متوقفة على هذا الهاتف، فلن تصلك التنبيهات.'**
  String get alertsPermissionOff;

  /// No description provided for @alertsPermissionAllow.
  ///
  /// In ar, this message translates to:
  /// **'السماح بالإشعارات'**
  String get alertsPermissionAllow;

  /// No description provided for @noticeSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get noticeSettingsTitle;

  /// No description provided for @noticeSettingsMorning.
  ///
  /// In ar, this message translates to:
  /// **'الصباح'**
  String get noticeSettingsMorning;

  /// No description provided for @noticeSettingsEvening.
  ///
  /// In ar, this message translates to:
  /// **'المساء'**
  String get noticeSettingsEvening;

  /// No description provided for @noticeSettingsAnytime.
  ///
  /// In ar, this message translates to:
  /// **'في أي وقت'**
  String get noticeSettingsAnytime;

  /// No description provided for @noticeSettingsTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت الإشعار'**
  String get noticeSettingsTime;

  /// No description provided for @noticeSettingsNote.
  ///
  /// In ar, this message translates to:
  /// **'تصل الإشعارات حتى والتطبيق مغلق. قد يؤخّرها توفير البطارية قليلًا في بعض الهواتف، وتصل عند فتح التطبيق إن تأخرت.'**
  String get noticeSettingsNote;

  /// No description provided for @noticeKindMorning.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصباح'**
  String get noticeKindMorning;

  /// No description provided for @noticeKindMorningSub.
  ///
  /// In ar, this message translates to:
  /// **'ديون الزبائن ومبيعات أمس وما عليك للموردين'**
  String get noticeKindMorningSub;

  /// No description provided for @noticeKindDebtsDue.
  ///
  /// In ar, this message translates to:
  /// **'ديون مستحقة ومتأخرة'**
  String get noticeKindDebtsDue;

  /// No description provided for @noticeKindDebtsDueSub.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن المستحق عليهم اليوم والمتأخرون'**
  String get noticeKindDebtsDueSub;

  /// No description provided for @noticeKindSuppliers.
  ///
  /// In ar, this message translates to:
  /// **'فواتير الموردين'**
  String get noticeKindSuppliers;

  /// No description provided for @noticeKindSuppliersSub.
  ///
  /// In ar, this message translates to:
  /// **'كل مورد لم تُسدَّد فاتورته منذ أسبوع، مرة في الأسبوع'**
  String get noticeKindSuppliersSub;

  /// No description provided for @noticeKindLowStock.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة قاربت على النفاد'**
  String get noticeKindLowStock;

  /// No description provided for @noticeKindLowStockSub.
  ///
  /// In ar, this message translates to:
  /// **'عند نزول صنف تحت الحد الأدنى'**
  String get noticeKindLowStockSub;

  /// No description provided for @noticeKindSubscription.
  ///
  /// In ar, this message translates to:
  /// **'انتهاء الاشتراك'**
  String get noticeKindSubscription;

  /// No description provided for @noticeKindSubscriptionSub.
  ///
  /// In ar, this message translates to:
  /// **'في الأيام الأخيرة قبل انتهاء الاشتراك'**
  String get noticeKindSubscriptionSub;

  /// No description provided for @noticeKindUnsynced.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات لم تُرسل'**
  String get noticeKindUnsynced;

  /// No description provided for @noticeKindUnsyncedSub.
  ///
  /// In ar, this message translates to:
  /// **'إذا بقيت على الهاتف أكثر من 3 ساعات'**
  String get noticeKindUnsyncedSub;

  /// No description provided for @noticeKindHeldCarts.
  ///
  /// In ar, this message translates to:
  /// **'سلات معلقة'**
  String get noticeKindHeldCarts;

  /// No description provided for @noticeKindHeldCartsSub.
  ///
  /// In ar, this message translates to:
  /// **'إذا بقيت سلات معلقة في المساء'**
  String get noticeKindHeldCartsSub;

  /// No description provided for @noticeKindEvening.
  ///
  /// In ar, this message translates to:
  /// **'ملخص آخر اليوم'**
  String get noticeKindEvening;

  /// No description provided for @noticeKindEveningSub.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم وصافي الربح والمحصَّل'**
  String get noticeKindEveningSub;

  /// No description provided for @moreNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get moreNotifications;

  /// No description provided for @moreNotificationsSub.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصباح، الديون، الموردين، المخزون'**
  String get moreNotificationsSub;

  /// No description provided for @guideHubIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختار الفصل اللي بدك تتعلمه. كل فصل دقيقة أو اثنتين، والشاشة بتضوّي على الزر الحقيقي اللي بتضغطه.'**
  String get guideHubIntro;

  /// No description provided for @guideChapterDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصته'**
  String get guideChapterDone;

  /// No description provided for @guideChapterSteps.
  ///
  /// In ar, this message translates to:
  /// **'{count} خطوات'**
  String guideChapterSteps(int count);

  /// No description provided for @guideNextChapter.
  ///
  /// In ar, this message translates to:
  /// **'الفصل التالي: {title}'**
  String guideNextChapter(String title);

  /// No description provided for @guideBackToHub.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للدليل'**
  String get guideBackToHub;

  /// No description provided for @guideChapterDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلصت «{title}»'**
  String guideChapterDoneTitle(String title);

  /// No description provided for @guideAllDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصت كل الفصول. بتقدر ترجعلها من «المزيد» ← «دليل الاستخدام».'**
  String get guideAllDone;

  /// No description provided for @guideEnd.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الدليل'**
  String get guideEnd;

  /// No description provided for @guideNotHere.
  ///
  /// In ar, this message translates to:
  /// **'هالزر مش ظاهر هلأ على الشاشة. كمّل بـ«التالي».'**
  String get guideNotHere;

  /// No description provided for @guideCardTitleGuest.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في المحل التجريبي'**
  String get guideCardTitleGuest;

  /// No description provided for @guideCardBodyGuest.
  ///
  /// In ar, this message translates to:
  /// **'كل اللي هون تجريبي: أصناف وزباين وفواتير شهر كامل. افتح الدليل وتعرّف على التطبيق خطوة بخطوة.'**
  String get guideCardBodyGuest;

  /// No description provided for @moreGuideSubAll.
  ///
  /// In ar, this message translates to:
  /// **'فصول قصيرة على كل شيء في التطبيق'**
  String get moreGuideSubAll;

  /// No description provided for @guideWelcomeBodyNew.
  ///
  /// In ar, this message translates to:
  /// **'خلينا نبدأ بأول شي بتعمله: تسجّل البضاعة اللي عندك، وبعدها بتبيع. كل اللي بتعمله هون حقيقي وبينحفظ في متجرك.'**
  String get guideWelcomeBodyNew;

  /// No description provided for @gHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية وأرقام اليوم'**
  String get gHomeTitle;

  /// No description provided for @gHomeSub.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات، صافي الربح، الديون، والفلوس اللي وصلت'**
  String get gHomeSub;

  /// No description provided for @gHomeDone.
  ///
  /// In ar, this message translates to:
  /// **'كل رقم على الرئيسية بينفتح لو ضغطت عليه، وبتشوف تفاصيله.'**
  String get gHomeDone;

  /// No description provided for @gSellTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيع والفاتورة'**
  String get gSellTitle;

  /// No description provided for @gSellSub.
  ///
  /// In ar, this message translates to:
  /// **'امسح، ابحث، علّق الفاتورة، وادفع نقداً أو تحويل أو دين'**
  String get gSellSub;

  /// No description provided for @gSellDone.
  ///
  /// In ar, this message translates to:
  /// **'الفاتورة بتنحفظ حتى لو النت مقطوع، وبتنبعت لحالها لما يرجع.'**
  String get gSellDone;

  /// No description provided for @gCustTitle.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن والديون'**
  String get gCustTitle;

  /// No description provided for @gCustSub.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد، كشف حساب، وتسديد الديون'**
  String get gCustSub;

  /// No description provided for @gCustDone.
  ///
  /// In ar, this message translates to:
  /// **'الزبون اللي عليه دين متأخر بيطلعلك في الإشعارات كل صبح.'**
  String get gCustDone;

  /// No description provided for @gGoodsTitle.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة وفواتير الموردين'**
  String get gGoodsTitle;

  /// No description provided for @gGoodsSub.
  ///
  /// In ar, this message translates to:
  /// **'استلام بضاعة، فاتورة المورد، والدفع للموردين'**
  String get gGoodsSub;

  /// No description provided for @gGoodsDone.
  ///
  /// In ar, this message translates to:
  /// **'كل استلام بيصير فاتورة مورد في «المشتريات»، ومنها بترجّع التالف أو بتلغي الغلط.'**
  String get gGoodsDone;

  /// No description provided for @gStockTitle.
  ///
  /// In ar, this message translates to:
  /// **'المخزن والأسعار'**
  String get gStockTitle;

  /// No description provided for @gStockSub.
  ///
  /// In ar, this message translates to:
  /// **'قيمة البضاعة، الأسعار، وحركة كل صنف'**
  String get gStockSub;

  /// No description provided for @gStockDone.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف اللي قربت تخلص بتلاقيها في «المزيد» ← «قارب على النفاد»، وبتوصلك في الإشعارات.'**
  String get gStockDone;

  /// No description provided for @gInvTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير والمرتجعات'**
  String get gInvTitle;

  /// No description provided for @gInvSub.
  ///
  /// In ar, this message translates to:
  /// **'سجل المبيعات، الطباعة، المرتجع والإلغاء'**
  String get gInvSub;

  /// No description provided for @gInvDone.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء بيرجّع البضاعة للمخزن وبيشيل الدين، والفاتورة بتضل محفوظة ومكتوب عليها «ملغاة».'**
  String get gInvDone;

  /// No description provided for @gSetTitle.
  ///
  /// In ar, this message translates to:
  /// **'المصاريف والإعدادات'**
  String get gSetTitle;

  /// No description provided for @gSetSub.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات، بيانات المحل، الموظفين والإشعارات'**
  String get gSetSub;

  /// No description provided for @gSetDone.
  ///
  /// In ar, this message translates to:
  /// **'هيك صرت بتعرف كل التطبيق. أي سؤال؟ «المزيد» ← «الدعم الفني».'**
  String get gSetDone;

  /// No description provided for @gHomeTabT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «الرئيسية»'**
  String get gHomeTabT;

  /// No description provided for @gHomeTabB.
  ///
  /// In ar, this message translates to:
  /// **'هون ملخص محلك اليوم.'**
  String get gHomeTabB;

  /// No description provided for @gHomeTodayT.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم'**
  String get gHomeTodayT;

  /// No description provided for @gHomeTodayB.
  ///
  /// In ar, this message translates to:
  /// **'كل اللي بعته اليوم، نقدي وآجل. العين بتخبّي الأرقام لو حد جنبك.'**
  String get gHomeTodayB;

  /// No description provided for @gHomeProfitT.
  ///
  /// In ar, this message translates to:
  /// **'صافي ربح اليوم'**
  String get gHomeProfitT;

  /// No description provided for @gHomeProfitB.
  ///
  /// In ar, this message translates to:
  /// **'الربح بعد سعر الشراء، وناقص الخصومات والمرتجعات وحصة اليوم من الإيجار والكهرباء.'**
  String get gHomeProfitB;

  /// No description provided for @gHomeDebtT.
  ///
  /// In ar, this message translates to:
  /// **'ديون مستحقة'**
  String get gHomeDebtT;

  /// No description provided for @gHomeDebtB.
  ///
  /// In ar, this message translates to:
  /// **'مجموع اللي على الزباين. اضغطه بتشوف مين عليه وقديش.'**
  String get gHomeDebtB;

  /// No description provided for @gHomeMoneyT.
  ///
  /// In ar, this message translates to:
  /// **'الفلوس اللي وصلت'**
  String get gHomeMoneyT;

  /// No description provided for @gHomeMoneyB.
  ///
  /// In ar, this message translates to:
  /// **'قديش دخل كاش، وقديش على كل حساب تحويل: جوال باي، بال باي، البنك.'**
  String get gHomeMoneyB;

  /// No description provided for @gHomeBellT.
  ///
  /// In ar, this message translates to:
  /// **'الجرس'**
  String get gHomeBellT;

  /// No description provided for @gHomeBellB.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات المحل: ديون متأخرة، موردين بدهم دفعة، وأصناف قربت تخلص.'**
  String get gHomeBellB;

  /// No description provided for @gSellTabT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «بيع»'**
  String get gSellTabT;

  /// No description provided for @gSellTabB.
  ///
  /// In ar, this message translates to:
  /// **'هون بتعمل فاتورة الزبون.'**
  String get gSellTabB;

  /// No description provided for @gSellScanT.
  ///
  /// In ar, this message translates to:
  /// **'امسح الباركود'**
  String get gSellScanT;

  /// No description provided for @gSellScanB.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا بتفتح، وكل صنف بتمسحه بيدخل الفاتورة. امسحه مرة ثانية بتزيد الكمية.'**
  String get gSellScanB;

  /// No description provided for @gSellSearchT.
  ///
  /// In ar, this message translates to:
  /// **'أو ابحث بالاسم'**
  String get gSellSearchT;

  /// No description provided for @gSellSearchB.
  ///
  /// In ar, this message translates to:
  /// **'للأصناف اللي ما عليها باركود، أو الوزن مثل الرز والسكر بالكيلو.'**
  String get gSellSearchB;

  /// No description provided for @gSellPayT.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get gSellPayT;

  /// No description provided for @gSellPayB.
  ///
  /// In ar, this message translates to:
  /// **'بتختار نقداً، أو تحويل وبتحدد الحساب اللي وصله المبلغ، أو دين على زبون. وبتقدر تعمل خصم.'**
  String get gSellPayB;

  /// No description provided for @gSellHoldT.
  ///
  /// In ar, this message translates to:
  /// **'علّق الفاتورة'**
  String get gSellHoldT;

  /// No description provided for @gSellHoldB.
  ///
  /// In ar, this message translates to:
  /// **'زبون نسي إشي؟ اضغط «علّق» وكمّل مع غيره، وبعدين بترجع لفاتورته من فوق.'**
  String get gSellHoldB;

  /// No description provided for @gCustTabT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «الزبائن»'**
  String get gCustTabT;

  /// No description provided for @gCustTabB.
  ///
  /// In ar, this message translates to:
  /// **'هون زباينك وديونهم.'**
  String get gCustTabB;

  /// No description provided for @gCustAddT.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد'**
  String get gCustAddT;

  /// No description provided for @gCustAddB.
  ///
  /// In ar, this message translates to:
  /// **'الاسم ورقم الجوال، وإذا بدك سقف دين ما يتعداه.'**
  String get gCustAddB;

  /// No description provided for @gCustListT.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن زبون'**
  String get gCustListT;

  /// No description provided for @gCustListB.
  ///
  /// In ar, this message translates to:
  /// **'جنب كل زبون قديش عليه. اضغط عليه بتشوف كشف حسابه.'**
  String get gCustListB;

  /// No description provided for @gCustPayT.
  ///
  /// In ar, this message translates to:
  /// **'التسديد'**
  String get gCustPayT;

  /// No description provided for @gCustPayB.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة الزبون اضغط «تسديد»: كاش أو تحويل على حسابك، وبينخصم من أقدم دين.'**
  String get gCustPayB;

  /// No description provided for @gGoodsMoreT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المزيد»'**
  String get gGoodsMoreT;

  /// No description provided for @gGoodsMoreB.
  ///
  /// In ar, this message translates to:
  /// **'هون الموردين والمشتريات.'**
  String get gGoodsMoreB;

  /// No description provided for @gGoodsSuppliersT.
  ///
  /// In ar, this message translates to:
  /// **'الموردين'**
  String get gGoodsSuppliersT;

  /// No description provided for @gGoodsSuppliersB.
  ///
  /// In ar, this message translates to:
  /// **'قديش عليك لكل مورد. اضغط المورد بتشوف فواتيره، ومن «دفعة» بتسدّدله.'**
  String get gGoodsSuppliersB;

  /// No description provided for @gGoodsPurchasesT.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get gGoodsPurchasesT;

  /// No description provided for @gGoodsPurchasesB.
  ///
  /// In ar, this message translates to:
  /// **'كل فواتير الموردين. منها بترجّع بضاعة تالفة للمورد.'**
  String get gGoodsPurchasesB;

  /// No description provided for @gGoodsTabT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المخزن»'**
  String get gGoodsTabT;

  /// No description provided for @gGoodsTabB.
  ///
  /// In ar, this message translates to:
  /// **'من هون بتسجل البضاعة اللي وصلتك.'**
  String get gGoodsTabB;

  /// No description provided for @gGoodsAddT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «+ بضاعة»'**
  String get gGoodsAddT;

  /// No description provided for @gGoodsAddB.
  ///
  /// In ar, this message translates to:
  /// **'لما توصلك بضاعة من المورد بتبدأ من هون.'**
  String get gGoodsAddB;

  /// No description provided for @gGoodsScanT.
  ///
  /// In ar, this message translates to:
  /// **'امسح كل صنف'**
  String get gGoodsScanT;

  /// No description provided for @gGoodsScanB.
  ///
  /// In ar, this message translates to:
  /// **'إذا الصنف معروف بنعبّي اسمه لحاله. إنت بتكتب الكراتين والحبات وسعر الشراء والبيع.'**
  String get gGoodsScanB;

  /// No description provided for @gGoodsNextT.
  ///
  /// In ar, this message translates to:
  /// **'كمّل للمورد'**
  String get gGoodsNextT;

  /// No description provided for @gGoodsNextB.
  ///
  /// In ar, this message translates to:
  /// **'بتختار المورد وبتكتب قديش دفعتله، والباقي بينحسب عليك للمورد.'**
  String get gGoodsNextB;

  /// No description provided for @gStockTabT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المخزن»'**
  String get gStockTabT;

  /// No description provided for @gStockTabB.
  ///
  /// In ar, this message translates to:
  /// **'هون كل أصنافك.'**
  String get gStockTabB;

  /// No description provided for @gStockValueT.
  ///
  /// In ar, this message translates to:
  /// **'قيمة البضاعة'**
  String get gStockValueT;

  /// No description provided for @gStockValueB.
  ///
  /// In ar, this message translates to:
  /// **'قديش بضاعتك بسعر الشراء، وقديش بتجيب لو بعتها كلها.'**
  String get gStockValueB;

  /// No description provided for @gStockListT.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن صنف'**
  String get gStockListT;

  /// No description provided for @gStockListB.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي صنف: بتغيّر سعره، وبتشوف كل حركة عليه (بيع، استلام، مرتجع).'**
  String get gStockListB;

  /// No description provided for @gInvMoreT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المزيد»'**
  String get gInvMoreT;

  /// No description provided for @gInvMoreB.
  ///
  /// In ar, this message translates to:
  /// **'هون سجل المبيعات والمرتجعات.'**
  String get gInvMoreB;

  /// No description provided for @gInvReturnsT.
  ///
  /// In ar, this message translates to:
  /// **'المرتجعات'**
  String get gInvReturnsT;

  /// No description provided for @gInvReturnsB.
  ///
  /// In ar, this message translates to:
  /// **'كل اللي رجّعه الزباين، وكل اللي رجّعته للموردين.'**
  String get gInvReturnsB;

  /// No description provided for @gInvSalesT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المبيعات»'**
  String get gInvSalesT;

  /// No description provided for @gInvSalesB.
  ///
  /// In ar, this message translates to:
  /// **'كل فواتيرك، يوم بيوم.'**
  String get gInvSalesB;

  /// No description provided for @gInvDetailT.
  ///
  /// In ar, this message translates to:
  /// **'افتح أي فاتورة'**
  String get gInvDetailT;

  /// No description provided for @gInvDetailB.
  ///
  /// In ar, this message translates to:
  /// **'منها بتطبعها، أو بتعمل مرتجع لصنف، أو بتلغيها لو انعملت غلط.'**
  String get gInvDetailB;

  /// No description provided for @gSetMoreT.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المزيد»'**
  String get gSetMoreT;

  /// No description provided for @gSetMoreB.
  ///
  /// In ar, this message translates to:
  /// **'هون إعدادات المحل.'**
  String get gSetMoreB;

  /// No description provided for @gSetObT.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات'**
  String get gSetObT;

  /// No description provided for @gSetObB.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار والكهرباء والرواتب. حصة كل يوم بتنخصم من صافي الربح.'**
  String get gSetObB;

  /// No description provided for @gSetStoreT.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المحل'**
  String get gSetStoreT;

  /// No description provided for @gSetStoreB.
  ///
  /// In ar, this message translates to:
  /// **'اسم المحل ورقمه وعنوانه، وبيطلعوا على الفاتورة المطبوعة.'**
  String get gSetStoreB;

  /// No description provided for @gSetStaffT.
  ///
  /// In ar, this message translates to:
  /// **'الموظفين'**
  String get gSetStaffT;

  /// No description provided for @gSetStaffB.
  ///
  /// In ar, this message translates to:
  /// **'ضيف موظف يبيع من جواله، وإنت بتشوف كل شي.'**
  String get gSetStaffB;

  /// No description provided for @gSetNoticeT.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get gSetNoticeT;

  /// No description provided for @gSetNoticeB.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الصبح وآخر اليوم، وتنبيهات الديون والموردين والمخزون.'**
  String get gSetNoticeB;

  /// No description provided for @gSetGuideT.
  ///
  /// In ar, this message translates to:
  /// **'دليل الاستخدام'**
  String get gSetGuideT;

  /// No description provided for @gSetGuideB.
  ///
  /// In ar, this message translates to:
  /// **'بترجع لهالفصول من هون وقت ما بدك.'**
  String get gSetGuideB;

  /// No description provided for @guestTry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب التطبيق بمحل تجريبي'**
  String get guestTry;

  /// No description provided for @guestTryNote.
  ///
  /// In ar, this message translates to:
  /// **'أصناف وزباين وفواتير جاهزة، بدون تسجيل.'**
  String get guestTryNote;

  /// No description provided for @guestPreparing.
  ///
  /// In ar, this message translates to:
  /// **'بنجهّزلك المحل التجريبي…'**
  String get guestPreparing;

  /// No description provided for @guestOr.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get guestOr;

  /// No description provided for @guestBanner.
  ///
  /// In ar, this message translates to:
  /// **'محل تجريبي: الأرقام مش حقيقية'**
  String get guestBanner;

  /// No description provided for @guestCreate.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ متجري'**
  String get guestCreate;

  /// No description provided for @guestLeaveTitle.
  ///
  /// In ar, this message translates to:
  /// **'جاهز لمحلك الحقيقي؟'**
  String get guestLeaveTitle;

  /// No description provided for @guestLeaveBody.
  ///
  /// In ar, this message translates to:
  /// **'بنمسح المحل التجريبي وكل ما فيه، وبتسجّل متجرك من جديد فاضي ونظيف. لما تمسح باركود صنف، اسمه بيطلعلك لحاله.'**
  String get guestLeaveBody;

  /// No description provided for @guestLeaveConfirm.
  ///
  /// In ar, this message translates to:
  /// **'امسح التجربة وأنشئ متجري'**
  String get guestLeaveConfirm;

  /// No description provided for @guestLeaveStay.
  ///
  /// In ar, this message translates to:
  /// **'كمّل التجربة'**
  String get guestLeaveStay;

  /// No description provided for @guestExit.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء التجربة'**
  String get guestExit;

  /// No description provided for @guestExitTitle.
  ///
  /// In ar, this message translates to:
  /// **'تطلع من التجربة؟'**
  String get guestExitTitle;

  /// No description provided for @guestExitBody.
  ///
  /// In ar, this message translates to:
  /// **'المحل التجريبي بينمسح، وبترجع لشاشة الدخول.'**
  String get guestExitBody;

  /// No description provided for @guestProfile.
  ///
  /// In ar, this message translates to:
  /// **'ضيف · محل تجريبي'**
  String get guestProfile;

  /// No description provided for @guestDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'المحل التجريبي بينمسح لحاله بعد 3 أيام.'**
  String get guestDaysLeft;

  /// No description provided for @cntMoreTitle.
  ///
  /// In ar, this message translates to:
  /// **'جرد المحل'**
  String get cntMoreTitle;

  /// No description provided for @cntMoreSub.
  ///
  /// In ar, this message translates to:
  /// **'بعد انقطاع أو كل فترة: عُدّ الرفوف وصحّح المخزون'**
  String get cntMoreSub;

  /// No description provided for @cntTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع بعد انقطاع'**
  String get cntTitle;

  /// No description provided for @cntIntroTitle.
  ///
  /// In ar, this message translates to:
  /// **'رجعت بعد انقطاع؟'**
  String get cntIntroTitle;

  /// No description provided for @cntIntroBody.
  ///
  /// In ar, this message translates to:
  /// **'إذا بعت فترة بدون التطبيق، المخزون فيه ما عاد يطابق الرفوف. رتّبه بأربع خطوات، والمحل بيضل يبيع وإنت بتجرد.'**
  String get cntIntroBody;

  /// No description provided for @cntIdle.
  ///
  /// In ar, this message translates to:
  /// **'آخر بيع سجّلته بالتطبيق كان قبل {days} يوم ({date}).'**
  String cntIdle(int days, String date);

  /// No description provided for @cntStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get cntStart;

  /// No description provided for @cntStartRoutine.
  ///
  /// In ar, this message translates to:
  /// **'جرد عادي بدون انقطاع'**
  String get cntStartRoutine;

  /// No description provided for @cntStep1.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة اللي وصلتك'**
  String get cntStep1;

  /// No description provided for @cntStep1Body.
  ///
  /// In ar, this message translates to:
  /// **'سجّل فواتير الموردين الورقية اللي وصلت خلال الانقطاع. سجّلها قبل الجرد عشان ما تنحسب مرتين.'**
  String get cntStep1Body;

  /// No description provided for @cntStep1Action.
  ///
  /// In ar, this message translates to:
  /// **'سجّل بضاعة وصلت'**
  String get cntStep1Action;

  /// No description provided for @cntGoodsFirst.
  ///
  /// In ar, this message translates to:
  /// **'سجّلت البضاعة اللي وصلت خلال الانقطاع؟ إذا لا، سجّلها قبل ما تجرد، وإلا بتنحسب مرتين: مرة بالجرد ومرة بالفاتورة.'**
  String get cntGoodsFirst;

  /// No description provided for @cntGoodsNone.
  ///
  /// In ar, this message translates to:
  /// **'ما وصلني شي، ابدأ الجرد'**
  String get cntGoodsNone;

  /// No description provided for @cntStep2.
  ///
  /// In ar, this message translates to:
  /// **'جرد الرفوف'**
  String get cntStep2;

  /// No description provided for @cntStep2Body.
  ///
  /// In ar, this message translates to:
  /// **'اكتب العدد اللي على الرف لكل منتج، والتطبيق بيحسب الفرق لحاله. المنتج اللي ما بتجرده بيضل زي ما هو.'**
  String get cntStep2Body;

  /// No description provided for @cntStep2Start.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الجرد'**
  String get cntStep2Start;

  /// No description provided for @cntStep2Action.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الجرد'**
  String get cntStep2Action;

  /// No description provided for @cntStep3.
  ///
  /// In ar, this message translates to:
  /// **'الديون من الدفتر'**
  String get cntStep3;

  /// No description provided for @cntStep3Body.
  ///
  /// In ar, this message translates to:
  /// **'زبون صار عليه دين خلال الانقطاع؟ زيده كدين سابق من صفحته. زبون دفع؟ سجّل الدفعة.'**
  String get cntStep3Body;

  /// No description provided for @cntStep3Action.
  ///
  /// In ar, this message translates to:
  /// **'افتح الزباين'**
  String get cntStep3Action;

  /// No description provided for @cntStep4.
  ///
  /// In ar, this message translates to:
  /// **'سكّر الجرد'**
  String get cntStep4;

  /// No description provided for @cntStep4Body.
  ///
  /// In ar, this message translates to:
  /// **'راجع النقص واختار: انباع خلال الانقطاع، أو خسارة.'**
  String get cntStep4Body;

  /// No description provided for @cntStep4Action.
  ///
  /// In ar, this message translates to:
  /// **'راجع وسكّر'**
  String get cntStep4Action;

  /// No description provided for @cntMarkDone.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get cntMarkDone;

  /// No description provided for @cntStepDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّت'**
  String get cntStepDone;

  /// No description provided for @cntUndo.
  ///
  /// In ar, this message translates to:
  /// **'رجّعها'**
  String get cntUndo;

  /// No description provided for @cntProgress.
  ///
  /// In ar, this message translates to:
  /// **'جُرد {counted} من {total}'**
  String cntProgress(int counted, int total);

  /// No description provided for @cntShort.
  ///
  /// In ar, this message translates to:
  /// **'ناقص'**
  String get cntShort;

  /// No description provided for @cntOver.
  ///
  /// In ar, this message translates to:
  /// **'زايد'**
  String get cntOver;

  /// No description provided for @cntFilterPending.
  ///
  /// In ar, this message translates to:
  /// **'لسّا'**
  String get cntFilterPending;

  /// No description provided for @cntFilterCounted.
  ///
  /// In ar, this message translates to:
  /// **'انجرد'**
  String get cntFilterCounted;

  /// No description provided for @cntFilterDiff.
  ///
  /// In ar, this message translates to:
  /// **'فيه فرق'**
  String get cntFilterDiff;

  /// No description provided for @cntSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الباركود'**
  String get cntSearch;

  /// No description provided for @cntScan.
  ///
  /// In ar, this message translates to:
  /// **'امسح باركود'**
  String get cntScan;

  /// No description provided for @cntInApp.
  ///
  /// In ar, this message translates to:
  /// **'بالتطبيق: {stock}'**
  String cntInApp(String stock);

  /// No description provided for @cntRowCounted.
  ///
  /// In ar, this message translates to:
  /// **'عدّيت {counted} · كان {before}'**
  String cntRowCounted(String counted, String before);

  /// No description provided for @cntRowShort.
  ///
  /// In ar, this message translates to:
  /// **'ناقص {quantity}'**
  String cntRowShort(String quantity);

  /// No description provided for @cntRowOver.
  ///
  /// In ar, this message translates to:
  /// **'زايد {quantity}'**
  String cntRowOver(String quantity);

  /// No description provided for @cntRowSame.
  ///
  /// In ar, this message translates to:
  /// **'مطابق'**
  String get cntRowSame;

  /// No description provided for @cntEmptyPending.
  ///
  /// In ar, this message translates to:
  /// **'جردت كل المنتجات.'**
  String get cntEmptyPending;

  /// No description provided for @cntEmptyCounted.
  ///
  /// In ar, this message translates to:
  /// **'لسّا ما جردت ولا منتج.'**
  String get cntEmptyCounted;

  /// No description provided for @cntEmptyDiff.
  ///
  /// In ar, this message translates to:
  /// **'ما في فرق لحد هلأ.'**
  String get cntEmptyDiff;

  /// No description provided for @cntEmptySearch.
  ///
  /// In ar, this message translates to:
  /// **'ما في منتج بهالاسم أو الباركود.'**
  String get cntEmptySearch;

  /// No description provided for @cntSheetSub.
  ///
  /// In ar, this message translates to:
  /// **'بالتطبيق هلأ: {stock}'**
  String cntSheetSub(String stock);

  /// No description provided for @cntShelfLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموجود على الرف ({unit})'**
  String cntShelfLabel(String unit);

  /// No description provided for @cntCartons.
  ///
  /// In ar, this message translates to:
  /// **'كراتين كاملة'**
  String get cntCartons;

  /// No description provided for @cntLoose.
  ///
  /// In ar, this message translates to:
  /// **'حبات فرط'**
  String get cntLoose;

  /// No description provided for @cntCartonHint.
  ///
  /// In ar, this message translates to:
  /// **'الكرتونة فيها {size} حبة'**
  String cntCartonHint(int size);

  /// No description provided for @cntPreviewShort.
  ///
  /// In ar, this message translates to:
  /// **'ناقص {quantity} · {value}'**
  String cntPreviewShort(String quantity, String value);

  /// No description provided for @cntPreviewOver.
  ///
  /// In ar, this message translates to:
  /// **'زايد {quantity} · {value}'**
  String cntPreviewOver(String quantity, String value);

  /// No description provided for @cntPreviewSame.
  ///
  /// In ar, this message translates to:
  /// **'مطابق للتطبيق'**
  String get cntPreviewSame;

  /// No description provided for @cntSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ العدد'**
  String get cntSave;

  /// No description provided for @cntSaved.
  ///
  /// In ar, this message translates to:
  /// **'انحفظ عدد {name}'**
  String cntSaved(String name);

  /// No description provided for @cntClosed.
  ///
  /// In ar, this message translates to:
  /// **'هذا الجرد انتهى.'**
  String get cntClosed;

  /// No description provided for @cntShortValue.
  ///
  /// In ar, this message translates to:
  /// **'النقص بسعر البيع'**
  String get cntShortValue;

  /// No description provided for @cntShortCost.
  ///
  /// In ar, this message translates to:
  /// **'تكلفته {cost}'**
  String cntShortCost(String cost);

  /// No description provided for @cntOverValue.
  ///
  /// In ar, this message translates to:
  /// **'الزيادة بسعر البيع'**
  String get cntOverValue;

  /// No description provided for @cntUncounted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منتج واحد ما انجرد، وبيضل زي ما هو.} =2{منتجين ما انجردوا، وبيضلوا زي ما هم.} few{{count} منتجات ما انجردوا، وبيضلوا زي ما هم.} other{{count} منتج ما انجردوا، وبيضلوا زي ما هم.}}'**
  String cntUncounted(int count);

  /// No description provided for @cntNoDiff.
  ///
  /// In ar, this message translates to:
  /// **'ما في نقص ولا زيادة: المخزون مطابق للرفوف.'**
  String get cntNoDiff;

  /// No description provided for @cntHowTitle.
  ///
  /// In ar, this message translates to:
  /// **'النقص شو صار فيه؟'**
  String get cntHowTitle;

  /// No description provided for @cntHowSales.
  ///
  /// In ar, this message translates to:
  /// **'انباع خلال الانقطاع'**
  String get cntHowSales;

  /// No description provided for @cntHowLoss.
  ///
  /// In ar, this message translates to:
  /// **'خسارة (تالف أو ضايع)'**
  String get cntHowLoss;

  /// No description provided for @cntHowSalesBody.
  ///
  /// In ar, this message translates to:
  /// **'بتنسجل فاتورة كاش وحدة بتاريخ {date} بسعر البيع الحالي، وبتدخل بالمبيعات والأرباح.'**
  String cntHowSalesBody(String date);

  /// No description provided for @cntHowLossBody.
  ///
  /// In ar, this message translates to:
  /// **'ما بتنسجل مبيعات. النقص بيضل تعديل مخزون بس.'**
  String get cntHowLossBody;

  /// No description provided for @cntLinesHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على المنتج اللي كان تالف أو ضايع وما انباع.'**
  String get cntLinesHint;

  /// No description provided for @cntLineSold.
  ///
  /// In ar, this message translates to:
  /// **'انباع'**
  String get cntLineSold;

  /// No description provided for @cntLineLost.
  ///
  /// In ar, this message translates to:
  /// **'خسارة'**
  String get cntLineLost;

  /// No description provided for @cntToBook.
  ///
  /// In ar, this message translates to:
  /// **'رح تنسجل فاتورة بـ {value}'**
  String cntToBook(String value);

  /// No description provided for @cntCloseAction.
  ///
  /// In ar, this message translates to:
  /// **'سكّر الجرد'**
  String get cntCloseAction;

  /// No description provided for @cntConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسكّر الجرد؟'**
  String get cntConfirmTitle;

  /// No description provided for @cntConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'بعد ما تسكّره ما بتقدر تعدّل عليه. إذا بدك تصحّح منتج بعدين، صحّحه من صفحة المنتج.'**
  String get cntConfirmBody;

  /// No description provided for @cntDoneTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهى الجرد'**
  String get cntDoneTitle;

  /// No description provided for @cntDoneSales.
  ///
  /// In ar, this message translates to:
  /// **'انسجلت فاتورة #{id} بـ {value} لمبيعات فترة الانقطاع، والمخزون صار مطابق للرفوف.'**
  String cntDoneSales(int id, String value);

  /// No description provided for @cntDoneLoss.
  ///
  /// In ar, this message translates to:
  /// **'المخزون صار مطابق للرفوف.'**
  String get cntDoneLoss;

  /// No description provided for @cntOpenInvoice.
  ///
  /// In ar, this message translates to:
  /// **'شوف الفاتورة'**
  String get cntOpenInvoice;

  /// No description provided for @cntFinish.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get cntFinish;

  /// No description provided for @cntOverTitle.
  ///
  /// In ar, this message translates to:
  /// **'لقيت أكثر من المسجّل'**
  String get cntOverTitle;

  /// No description provided for @cntOverHelp.
  ///
  /// In ar, this message translates to:
  /// **'غالبًا بضاعة وصلت وما انسجلت. بتنضاف للمخزون بس.'**
  String get cntOverHelp;

  /// No description provided for @cntHomeOpen.
  ///
  /// In ar, this message translates to:
  /// **'عندك جرد مفتوح'**
  String get cntHomeOpen;

  /// No description provided for @cntHomeIdle.
  ///
  /// In ar, this message translates to:
  /// **'صار لك {days} يوم ما سجّلت بيع'**
  String cntHomeIdle(int days);

  /// No description provided for @cntHomeIdleSub.
  ///
  /// In ar, this message translates to:
  /// **'رجعت؟ رتّب المخزون والديون عن الفترة اللي فاتت.'**
  String get cntHomeIdleSub;

  /// No description provided for @accTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get accTitle;

  /// No description provided for @accAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الحسابات'**
  String get accAll;

  /// No description provided for @accBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get accBalance;

  /// No description provided for @accBalanceNow.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الآن'**
  String get accBalanceNow;

  /// No description provided for @accIn.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get accIn;

  /// No description provided for @accOut.
  ///
  /// In ar, this message translates to:
  /// **'خرج'**
  String get accOut;

  /// No description provided for @accToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get accToday;

  /// No description provided for @accWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get accWeek;

  /// No description provided for @accMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get accMonth;

  /// No description provided for @accEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات تحويل بعد. أضِفها من «المزيد ← حسابات الاستقبال».'**
  String get accEmpty;

  /// No description provided for @accNoMovements.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات على هذا الحساب في هذه الفترة.'**
  String get accNoMovements;

  /// No description provided for @accSale.
  ///
  /// In ar, this message translates to:
  /// **'بيع · فاتورة #{id}'**
  String accSale(int id);

  /// No description provided for @accRepayment.
  ///
  /// In ar, this message translates to:
  /// **'تسديد دين'**
  String get accRepayment;

  /// No description provided for @accSupplierPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة للمورد'**
  String get accSupplierPayment;

  /// No description provided for @accOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد البداية {amount}'**
  String accOpening(String amount);

  /// No description provided for @accHint.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد = رصيد البداية + ما دخل من بيع وتسديد − ما دُفع للموردين.'**
  String get accHint;

  /// No description provided for @accPickOut.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب الذي خرجت منه الدفعة'**
  String get accPickOut;

  /// No description provided for @payFromAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب المدفوع منه'**
  String get payFromAccount;

  /// No description provided for @payFromAccountPick.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب'**
  String get payFromAccountPick;

  /// No description provided for @payFromAccountMissing.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب الذي خرجت منه الدفعة.'**
  String get payFromAccountMissing;

  /// No description provided for @payAccountAfter.
  ///
  /// In ar, this message translates to:
  /// **'رصيد الحساب بعد الدفعة'**
  String get payAccountAfter;

  /// No description provided for @payAccountShort.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة أكبر من رصيد الحساب في التطبيق. تأكّد من الحساب.'**
  String get payAccountShort;

  /// No description provided for @supplierAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get supplierAccount;

  /// No description provided for @flavourChoiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'باركود جديد'**
  String get flavourChoiceTitle;

  /// No description provided for @flavourChoiceNew.
  ///
  /// In ar, this message translates to:
  /// **'صنف جديد'**
  String get flavourChoiceNew;

  /// No description provided for @flavourChoiceNewBody.
  ///
  /// In ar, this message translates to:
  /// **'استلام بضاعة: الاسم والسعر والكمية'**
  String get flavourChoiceNewBody;

  /// No description provided for @flavourChoiceAttach.
  ///
  /// In ar, this message translates to:
  /// **'طعم أو شكل تاني لصنف موجود'**
  String get flavourChoiceAttach;

  /// No description provided for @flavourChoiceAttachBody.
  ///
  /// In ar, this message translates to:
  /// **'بينطق بنفس الاسم والسعر ومن نفس المخزون'**
  String get flavourChoiceAttachBody;

  /// No description provided for @flavourPickTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذا الباركود طعم من أي صنف؟'**
  String get flavourPickTitle;

  /// No description provided for @flavourAttached.
  ///
  /// In ar, this message translates to:
  /// **'صار هذا الباركود يُسجَّل «{name}»'**
  String flavourAttached(String name);

  /// No description provided for @flavourNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'ربط الباركود بصنف بيحتاج إنترنت. جرّب لما يرجع النت.'**
  String get flavourNeedsInternet;

  /// No description provided for @flavourFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نربط الباركود. حاول مرة تانية.'**
  String get flavourFailed;

  /// No description provided for @barcodesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أطعم وأشكال بنفس الصنف'**
  String get barcodesTitle;

  /// No description provided for @barcodesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'إذا للصنف أكتر من طعم وكل طعم إله باركود، أضف باركوداتها هون: بتنطق كلها كهذا الصنف.'**
  String get barcodesEmpty;

  /// No description provided for @barcodesAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طعم بالكاميرا'**
  String get barcodesAdd;

  /// No description provided for @barcodesRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف الباركود'**
  String get barcodesRemove;

  /// No description provided for @barcodesRemoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الباركود {code}؟'**
  String barcodesRemoveTitle(String code);

  /// No description provided for @barcodesRemoveBody.
  ///
  /// In ar, this message translates to:
  /// **'بعدها ما رح ينطق هذا الباركود على الصنف. المبيعات والفواتير القديمة ما بتتغير.'**
  String get barcodesRemoveBody;

  /// No description provided for @goodsAttachFlavour.
  ///
  /// In ar, this message translates to:
  /// **'هذا طعم تاني لصنف موجود؟'**
  String get goodsAttachFlavour;

  /// No description provided for @welcomeSkip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get welcomeSkip;

  /// No description provided for @welcomeNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get welcomeNext;

  /// No description provided for @welcomeStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get welcomeStart;

  /// No description provided for @welcomeProgress.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {current} من {total}'**
  String welcomeProgress(int current, int total);

  /// No description provided for @welcome1Title.
  ///
  /// In ar, this message translates to:
  /// **'بيع أسرع على الكاشير'**
  String get welcome1Title;

  /// No description provided for @welcome1Body.
  ///
  /// In ar, this message translates to:
  /// **'امسح الباركود بكاميرا الجوال، والفاتورة جاهزة بثوانٍ: نقداً أو تطبيقاً أو ديناً.'**
  String get welcome1Body;

  /// No description provided for @welcome2Title.
  ///
  /// In ar, this message translates to:
  /// **'دفتر الديون على جوالك'**
  String get welcome2Title;

  /// No description provided for @welcome2Body.
  ///
  /// In ar, this message translates to:
  /// **'كل زبون وحسابه، مين متأخر، وكشف الحساب بيوصله برسالة.'**
  String get welcome2Body;

  /// No description provided for @welcome3Title.
  ///
  /// In ar, this message translates to:
  /// **'المخزن تحت عينك'**
  String get welcome3Title;

  /// No description provided for @welcome3Body.
  ///
  /// In ar, this message translates to:
  /// **'البضاعة اللي وصلت، اللي قرّبت تخلص، وقيمة المخزن بسعر الشراء.'**
  String get welcome3Body;

  /// No description provided for @welcome4Title.
  ///
  /// In ar, this message translates to:
  /// **'يكمّل لو قطع النت'**
  String get welcome4Title;

  /// No description provided for @welcome4Body.
  ///
  /// In ar, this message translates to:
  /// **'بتضل تبيع وقت ما يقطع النت، وحسبة بتزامن كل شي لما يرجع.'**
  String get welcome4Body;

  /// No description provided for @guidePrevious.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get guidePrevious;

  /// No description provided for @guideEndShort.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get guideEndShort;

  /// No description provided for @bizTitle.
  ///
  /// In ar, this message translates to:
  /// **'نوع المحل'**
  String get bizTitle;

  /// No description provided for @bizHint.
  ///
  /// In ar, this message translates to:
  /// **'بنجهّز التطبيق حسب شغلك، وبتقدر تغيّره بعدين من إعدادات المتجر.'**
  String get bizHint;

  /// No description provided for @bizGrocery.
  ///
  /// In ar, this message translates to:
  /// **'بقالة وسوبرماركت'**
  String get bizGrocery;

  /// No description provided for @bizPharmacy.
  ///
  /// In ar, this message translates to:
  /// **'صيدلية'**
  String get bizPharmacy;

  /// No description provided for @bizClothing.
  ///
  /// In ar, this message translates to:
  /// **'ملابس وأحذية'**
  String get bizClothing;

  /// No description provided for @bizCosmetics.
  ///
  /// In ar, this message translates to:
  /// **'عطور ومستحضرات تجميل'**
  String get bizCosmetics;

  /// No description provided for @bizElectronics.
  ///
  /// In ar, this message translates to:
  /// **'جوالات وإلكترونيات'**
  String get bizElectronics;

  /// No description provided for @bizStationery.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة وقرطاسية'**
  String get bizStationery;

  /// No description provided for @bizProduce.
  ///
  /// In ar, this message translates to:
  /// **'خضار وفواكه'**
  String get bizProduce;

  /// No description provided for @bizOther.
  ///
  /// In ar, this message translates to:
  /// **'غير ذلك'**
  String get bizOther;

  /// No description provided for @bizPharmacyNote.
  ///
  /// In ar, this message translates to:
  /// **'تواريخ انتهاء ومادة فعالة'**
  String get bizPharmacyNote;

  /// No description provided for @bizClothingNote.
  ///
  /// In ar, this message translates to:
  /// **'مقاسات وألوان'**
  String get bizClothingNote;

  /// No description provided for @bizCosmeticsNote.
  ///
  /// In ar, this message translates to:
  /// **'تواريخ انتهاء'**
  String get bizCosmeticsNote;

  /// No description provided for @bizSaved.
  ///
  /// In ar, this message translates to:
  /// **'صار نوع المحل: {type}'**
  String bizSaved(String type);

  /// No description provided for @prodGenericName.
  ///
  /// In ar, this message translates to:
  /// **'المادة الفعالة'**
  String get prodGenericName;

  /// No description provided for @prodGenericHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: باراسيتامول'**
  String get prodGenericHint;

  /// No description provided for @prodSize.
  ///
  /// In ar, this message translates to:
  /// **'المقاس'**
  String get prodSize;

  /// No description provided for @prodColor.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get prodColor;

  /// No description provided for @varTitle.
  ///
  /// In ar, this message translates to:
  /// **'المقاسات والألوان'**
  String get varTitle;

  /// No description provided for @varAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف مقاسات وألوان'**
  String get varAdd;

  /// No description provided for @varSizes.
  ///
  /// In ar, this message translates to:
  /// **'المقاسات'**
  String get varSizes;

  /// No description provided for @varColors.
  ///
  /// In ar, this message translates to:
  /// **'الألوان'**
  String get varColors;

  /// No description provided for @varCustomHint.
  ///
  /// In ar, this message translates to:
  /// **'مقاس أو لون غير موجود؟ اكتبه هون'**
  String get varCustomHint;

  /// No description provided for @varAddChip.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get varAddChip;

  /// No description provided for @varCreate.
  ///
  /// In ar, this message translates to:
  /// **'جهّز الأصناف ({count})'**
  String varCreate(int count);

  /// No description provided for @varEmpty.
  ///
  /// In ar, this message translates to:
  /// **'هذا الصنف ما إله مقاسات أو ألوان لسا.'**
  String get varEmpty;

  /// No description provided for @varNote.
  ///
  /// In ar, this message translates to:
  /// **'كل مقاس ولون بيصير صنف إله باركود ومخزون. الجديدة بتبدأ بمخزون صفر وبنفس السعر.'**
  String get varNote;

  /// No description provided for @varNeedOne.
  ///
  /// In ar, this message translates to:
  /// **'اختر مقاساً أو لوناً واحداً على الأقل'**
  String get varNeedOne;

  /// No description provided for @varDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تجهيز المقاسات والألوان'**
  String get varDone;

  /// No description provided for @varPieces.
  ///
  /// In ar, this message translates to:
  /// **'{count} قطعة'**
  String varPieces(String count);

  /// No description provided for @expTitle.
  ///
  /// In ar, this message translates to:
  /// **'تواريخ الانتهاء'**
  String get expTitle;

  /// No description provided for @expAdd.
  ///
  /// In ar, this message translates to:
  /// **'أضف تاريخ انتهاء'**
  String get expAdd;

  /// No description provided for @expDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء'**
  String get expDate;

  /// No description provided for @expPickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get expPickDate;

  /// No description provided for @expQuantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية اللي بتنتهي بهذا التاريخ'**
  String get expQuantity;

  /// No description provided for @expEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في تواريخ انتهاء مسجلة لهذا الصنف.'**
  String get expEmpty;

  /// No description provided for @expLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {left} من {total}'**
  String expLeft(String left, String total);

  /// No description provided for @expDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'بعد {days} يوم'**
  String expDaysLeft(int days);

  /// No description provided for @expExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get expExpired;

  /// No description provided for @expToday.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي اليوم'**
  String get expToday;

  /// No description provided for @expSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تاريخ الانتهاء'**
  String get expSaved;

  /// No description provided for @expRemoveTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف تاريخ الانتهاء؟'**
  String get expRemoveTitle;

  /// No description provided for @expListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قرب تنتهي صلاحيتها'**
  String get expListTitle;

  /// No description provided for @expListEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في أصناف بتنتهي خلال {days} يوم.'**
  String expListEmpty(int days);

  /// No description provided for @expWithin.
  ///
  /// In ar, this message translates to:
  /// **'خلال {days} يوم'**
  String expWithin(int days);

  /// No description provided for @expNote.
  ///
  /// In ar, this message translates to:
  /// **'البيع بيحسب من الأقرب انتهاءً أول.'**
  String get expNote;

  /// No description provided for @goodsExpiry.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء (اختياري)'**
  String get goodsExpiry;

  /// No description provided for @asTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get asTitle;

  /// No description provided for @asHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب أو احكي طلبك…'**
  String get asHint;

  /// No description provided for @asWelcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً! أنا مساعد حسبة. اسألني عن المخزون والمبيعات والديون، أو اطلب مني: «بيع ٢ بيبسي»، «خلي سعر السكر ٥»، «سجل على أبو أحمد ٢٠ شيكل». أي تغيير بجهّزه وإنت بتأكده.'**
  String get asWelcome;

  /// No description provided for @asSuggestLow.
  ///
  /// In ar, this message translates to:
  /// **'شو الناقص عندي؟'**
  String get asSuggestLow;

  /// No description provided for @asSuggestToday.
  ///
  /// In ar, this message translates to:
  /// **'قديش بعنا اليوم؟'**
  String get asSuggestToday;

  /// No description provided for @asSuggestDebts.
  ///
  /// In ar, this message translates to:
  /// **'مين عليه ديون؟'**
  String get asSuggestDebts;

  /// No description provided for @asSuggestExpiring.
  ///
  /// In ar, this message translates to:
  /// **'شو قرب ينتهي؟'**
  String get asSuggestExpiring;

  /// No description provided for @asConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get asConfirm;

  /// No description provided for @asCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get asCancel;

  /// No description provided for @asDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get asDone;

  /// No description provided for @asCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get asCancelled;

  /// No description provided for @asFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما زبطت: {reason}'**
  String asFailed(String reason);

  /// No description provided for @asNewChat.
  ///
  /// In ar, this message translates to:
  /// **'محادثة جديدة'**
  String get asNewChat;

  /// No description provided for @asListening.
  ///
  /// In ar, this message translates to:
  /// **'عم بسمع… احكي'**
  String get asListening;

  /// No description provided for @asMic.
  ///
  /// In ar, this message translates to:
  /// **'احكي'**
  String get asMic;

  /// No description provided for @asStopMic.
  ///
  /// In ar, this message translates to:
  /// **'وقّف'**
  String get asStopMic;

  /// No description provided for @asSpeakOn.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الردود بصوت: شغالة'**
  String get asSpeakOn;

  /// No description provided for @asSpeakOff.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الردود بصوت: متوقفة'**
  String get asSpeakOff;

  /// No description provided for @asNoSpeech.
  ///
  /// In ar, this message translates to:
  /// **'التعرّف على الصوت مش متوفر بهذا الجهاز. اكتب طلبك أو استعمل مايك الكيبورد.'**
  String get asNoSpeech;

  /// No description provided for @asMicDenied.
  ///
  /// In ar, this message translates to:
  /// **'لازم تسمح للتطبيق بالمايكروفون عشان تحكي معه.'**
  String get asMicDenied;

  /// No description provided for @asOff.
  ///
  /// In ar, this message translates to:
  /// **'المساعد غير مفعّل حالياً.'**
  String get asOff;

  /// No description provided for @asRemaining.
  ///
  /// In ar, this message translates to:
  /// **'باقي {count} رسالة اليوم'**
  String asRemaining(int count);

  /// No description provided for @asSaleInCart.
  ///
  /// In ar, this message translates to:
  /// **'دخلت الأصناف السلة. كمّل الدفع.'**
  String get asSaleInCart;

  /// No description provided for @asThinking.
  ///
  /// In ar, this message translates to:
  /// **'عم يفكّر…'**
  String get asThinking;

  /// No description provided for @asEntry.
  ///
  /// In ar, this message translates to:
  /// **'المساعد الذكي'**
  String get asEntry;

  /// No description provided for @asSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get asSend;

  /// No description provided for @asSendA11y.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرسالة'**
  String get asSendA11y;

  /// No description provided for @asMicA11y.
  ///
  /// In ar, this message translates to:
  /// **'احكي طلبك بالصوت'**
  String get asMicA11y;

  /// No description provided for @asCustomerAtCheckout.
  ///
  /// In ar, this message translates to:
  /// **'اختر الزبون {name} في شاشة الدفع.'**
  String asCustomerAtCheckout(String name);

  /// No description provided for @goodsAddBarcodes.
  ///
  /// In ar, this message translates to:
  /// **'في أصناف ناقصها باركود. اضغط على الصنف واكتب الباركود أو امسحه.'**
  String get goodsAddBarcodes;

  /// No description provided for @goodsLineNoBarcode.
  ///
  /// In ar, this message translates to:
  /// **'ناقص الباركود'**
  String get goodsLineNoBarcode;

  /// No description provided for @asGoodsSaved.
  ///
  /// In ar, this message translates to:
  /// **'انحفظت البضاعة على حساب المورد.'**
  String get asGoodsSaved;

  /// No description provided for @asSayConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أو قول «أكّد» أو «إلغاء»'**
  String get asSayConfirm;

  /// No description provided for @asHandsFree.
  ///
  /// In ar, this message translates to:
  /// **'محادثة بالصوت'**
  String get asHandsFree;

  /// No description provided for @asHandsFreeOn.
  ///
  /// In ar, this message translates to:
  /// **'محادثة بالصوت شغالة: احكي طلبك، وللبطاقة قول «أكّد» أو «إلغاء».'**
  String get asHandsFreeOn;

  /// No description provided for @asHandsFreeStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get asHandsFreeStop;

  /// No description provided for @asHandsFreeEnded.
  ///
  /// In ar, this message translates to:
  /// **'وقفت المحادثة بالصوت.'**
  String get asHandsFreeEnded;

  /// No description provided for @asVoiceDone.
  ///
  /// In ar, this message translates to:
  /// **'تم. {detail}'**
  String asVoiceDone(String detail);

  /// No description provided for @asVoiceCancelled.
  ///
  /// In ar, this message translates to:
  /// **'انلغت.'**
  String get asVoiceCancelled;

  /// No description provided for @asVoiceFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما زبطت. {reason}'**
  String asVoiceFailed(String reason);

  /// No description provided for @asNothingToConfirm.
  ///
  /// In ar, this message translates to:
  /// **'ما في بطاقة تستنى تأكيد.'**
  String get asNothingToConfirm;

  /// No description provided for @haseebIdle.
  ///
  /// In ar, this message translates to:
  /// **'حسيب جاهز'**
  String get haseebIdle;

  /// No description provided for @haseebBored.
  ///
  /// In ar, this message translates to:
  /// **'حسيب بستنّاك'**
  String get haseebBored;

  /// No description provided for @haseebThinking.
  ///
  /// In ar, this message translates to:
  /// **'حسيب عم يفكّر'**
  String get haseebThinking;

  /// No description provided for @haseebTalking.
  ///
  /// In ar, this message translates to:
  /// **'حسيب عم يحكي'**
  String get haseebTalking;

  /// No description provided for @cloPickSize.
  ///
  /// In ar, this message translates to:
  /// **'اختار المقاس واللون'**
  String get cloPickSize;

  /// No description provided for @cloOut.
  ///
  /// In ar, this message translates to:
  /// **'خلص'**
  String get cloOut;

  /// No description provided for @cloPiecesInShop.
  ///
  /// In ar, this message translates to:
  /// **'{count} قطعة بالمحل'**
  String cloPiecesInShop(int count);

  /// No description provided for @cloReceiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'استلام موديل'**
  String get cloReceiveTitle;

  /// No description provided for @cloNewModel.
  ///
  /// In ar, this message translates to:
  /// **'موديل جديد'**
  String get cloNewModel;

  /// No description provided for @cloExistingModel.
  ///
  /// In ar, this message translates to:
  /// **'موديل موجود'**
  String get cloExistingModel;

  /// No description provided for @cloNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'بدها إنترنت. جرّب كمان شوي.'**
  String get cloNeedsInternet;

  /// No description provided for @cloNeedNamePrice.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الموديل وسعر البيع'**
  String get cloNeedNamePrice;

  /// No description provided for @cloPickModelFirst.
  ///
  /// In ar, this message translates to:
  /// **'اختار الموديل أول'**
  String get cloPickModelFirst;

  /// No description provided for @cloNeedQuantity.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كم قطعة إجت من مقاس واحد على الأقل'**
  String get cloNeedQuantity;

  /// No description provided for @cloAddToDelivery.
  ///
  /// In ar, this message translates to:
  /// **'أضف {count} قطعة للبضاعة'**
  String cloAddToDelivery(int count);

  /// No description provided for @cloModelName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الموديل'**
  String get cloModelName;

  /// No description provided for @cloModelNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: بنطلون جينز سليم'**
  String get cloModelNameHint;

  /// No description provided for @cloSellPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر البيع'**
  String get cloSellPrice;

  /// No description provided for @cloCategory.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get cloCategory;

  /// No description provided for @cloSeason.
  ///
  /// In ar, this message translates to:
  /// **'الموسم'**
  String get cloSeason;

  /// No description provided for @cloCostPerPiece.
  ///
  /// In ar, this message translates to:
  /// **'سعر الشراء للقطعة'**
  String get cloCostPerPiece;

  /// No description provided for @cloChangeModel.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الموديل'**
  String get cloChangeModel;

  /// No description provided for @cloHowMany.
  ///
  /// In ar, this message translates to:
  /// **'كم قطعة إجت من كل مقاس؟'**
  String get cloHowMany;

  /// No description provided for @cloHowManyNote.
  ///
  /// In ar, this message translates to:
  /// **'اترك الخانة فاضية إذا ما إجا منه'**
  String get cloHowManyNote;

  /// No description provided for @cloTotalPieces.
  ///
  /// In ar, this message translates to:
  /// **'المجموع: {count} قطعة'**
  String cloTotalPieces(int count);

  /// No description provided for @cloReceiveButton.
  ///
  /// In ar, this message translates to:
  /// **'موديل بمقاسات'**
  String get cloReceiveButton;

  /// No description provided for @cloPrintLabelsForDelivery.
  ///
  /// In ar, this message translates to:
  /// **'اطبع ملصقات البضاعة'**
  String get cloPrintLabelsForDelivery;

  /// No description provided for @cloCatMen.
  ///
  /// In ar, this message translates to:
  /// **'رجالي'**
  String get cloCatMen;

  /// No description provided for @cloCatWomen.
  ///
  /// In ar, this message translates to:
  /// **'نسائي'**
  String get cloCatWomen;

  /// No description provided for @cloCatKids.
  ///
  /// In ar, this message translates to:
  /// **'أطفال'**
  String get cloCatKids;

  /// No description provided for @cloCatShoes.
  ///
  /// In ar, this message translates to:
  /// **'أحذية'**
  String get cloCatShoes;

  /// No description provided for @cloCatAccessories.
  ///
  /// In ar, this message translates to:
  /// **'إكسسوارات'**
  String get cloCatAccessories;

  /// No description provided for @cloSeasonSummer.
  ///
  /// In ar, this message translates to:
  /// **'صيفي'**
  String get cloSeasonSummer;

  /// No description provided for @cloSeasonWinter.
  ///
  /// In ar, this message translates to:
  /// **'شتوي'**
  String get cloSeasonWinter;

  /// No description provided for @cloSeasonAll.
  ///
  /// In ar, this message translates to:
  /// **'كل المواسم'**
  String get cloSeasonAll;

  /// No description provided for @cloLabelsHeader.
  ///
  /// In ar, this message translates to:
  /// **'ملصقات الأسعار'**
  String get cloLabelsHeader;

  /// No description provided for @cloLabelsNote.
  ///
  /// In ar, this message translates to:
  /// **'كل قطعة ملصق. غيّر العدد إذا بدك.'**
  String get cloLabelsNote;

  /// No description provided for @cloLabelsPrint.
  ///
  /// In ar, this message translates to:
  /// **'اطبع {count} ملصق'**
  String cloLabelsPrint(int count);

  /// No description provided for @cloLabelsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طباعة {count} ملصق'**
  String cloLabelsTitle(int count);

  /// No description provided for @cloLabelsJob.
  ///
  /// In ar, this message translates to:
  /// **'ملصقات'**
  String get cloLabelsJob;

  /// No description provided for @cloLess.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get cloLess;

  /// No description provided for @cloMore.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get cloMore;

  /// No description provided for @cloNoBarcodes.
  ///
  /// In ar, this message translates to:
  /// **'ما في باركود لمقاسات هالموديل'**
  String get cloNoBarcodes;

  /// No description provided for @cloModelSaved.
  ///
  /// In ar, this message translates to:
  /// **'انحفظ الموديل بكل مقاساته'**
  String get cloModelSaved;

  /// No description provided for @cloPrintLabels.
  ///
  /// In ar, this message translates to:
  /// **'اطبع ملصقات'**
  String get cloPrintLabels;

  /// No description provided for @cloEditModel.
  ///
  /// In ar, this message translates to:
  /// **'عدّل الموديل'**
  String get cloEditModel;

  /// No description provided for @cloEditModelNote.
  ///
  /// In ar, this message translates to:
  /// **'التعديل بيمشي على كل المقاسات والألوان'**
  String get cloEditModelNote;

  /// No description provided for @cloOnSale.
  ///
  /// In ar, this message translates to:
  /// **'عليه تصفية'**
  String get cloOnSale;

  /// No description provided for @cloMarkdown.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get cloMarkdown;

  /// No description provided for @cloSave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ'**
  String get cloSave;

  /// No description provided for @cloPriceLockedOnSale.
  ///
  /// In ar, this message translates to:
  /// **'عليه تصفية. أوقفها أول لتغيّر السعر.'**
  String get cloPriceLockedOnSale;

  /// No description provided for @cloMarkdownTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get cloMarkdownTitle;

  /// No description provided for @cloMarkdownNote.
  ///
  /// In ar, this message translates to:
  /// **'نزّل السعر بنسبة. السعر الأصلي بيضل محفوظ وبترجعه بكبسة.'**
  String get cloMarkdownNote;

  /// No description provided for @cloMarkdownApply.
  ///
  /// In ar, this message translates to:
  /// **'طبّق التصفية'**
  String get cloMarkdownApply;

  /// No description provided for @cloMarkdownEnd.
  ///
  /// In ar, this message translates to:
  /// **'أوقف التصفية ورجّع السعر'**
  String get cloMarkdownEnd;

  /// No description provided for @cloMarkdownOn.
  ///
  /// In ar, this message translates to:
  /// **'التصفية على'**
  String get cloMarkdownOn;

  /// No description provided for @cloThisModel.
  ///
  /// In ar, this message translates to:
  /// **'هالموديل'**
  String get cloThisModel;

  /// No description provided for @cloPercent.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الخصم %'**
  String get cloPercent;

  /// No description provided for @cloPercentRange.
  ///
  /// In ar, this message translates to:
  /// **'النسبة من 1 لـ 90'**
  String get cloPercentRange;

  /// No description provided for @cloNewPrice.
  ///
  /// In ar, this message translates to:
  /// **'السعر الجديد'**
  String get cloNewPrice;

  /// No description provided for @cloMarkdownDone.
  ///
  /// In ar, this message translates to:
  /// **'نزل السعر على {count} قطعة'**
  String cloMarkdownDone(int count);

  /// No description provided for @cloMarkdownEnded.
  ///
  /// In ar, this message translates to:
  /// **'رجع السعر على {count} قطعة'**
  String cloMarkdownEnded(int count);

  /// No description provided for @cloReportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الملابس'**
  String get cloReportTitle;

  /// No description provided for @cloReportSub.
  ///
  /// In ar, this message translates to:
  /// **'الراكد، المقاسات الخالصة، والأكثر مبيعاً'**
  String get cloReportSub;

  /// No description provided for @cloSlowTitle.
  ///
  /// In ar, this message translates to:
  /// **'بضاعة راكدة'**
  String get cloSlowTitle;

  /// No description provided for @cloSlowNote.
  ///
  /// In ar, this message translates to:
  /// **'موديلات بالمحل ما انباع منها شي من فترة. مرشحة للتصفية.'**
  String get cloSlowNote;

  /// No description provided for @cloDaysNoSale.
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم'**
  String cloDaysNoSale(int days);

  /// No description provided for @cloSlowEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في موديل واقف أكثر من {days} يوم'**
  String cloSlowEmpty(int days);

  /// No description provided for @cloSlowTied.
  ///
  /// In ar, this message translates to:
  /// **'{count} موديل راكد، بسعر الشراء'**
  String cloSlowTied(int count);

  /// No description provided for @cloSlowRow.
  ///
  /// In ar, this message translates to:
  /// **'{pieces} قطعة · بلا بيع من {days} يوم'**
  String cloSlowRow(int pieces, int days);

  /// No description provided for @cloBrokenTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقاسات خلصت'**
  String get cloBrokenTitle;

  /// No description provided for @cloBrokenNote.
  ///
  /// In ar, this message translates to:
  /// **'موديلات بتنباع وخلص منها مقاس. اطلبها قبل ما يروح الزبون.'**
  String get cloBrokenNote;

  /// No description provided for @cloBrokenEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في موديل بيتباع وناقصه مقاس'**
  String get cloBrokenEmpty;

  /// No description provided for @cloOutLabel.
  ///
  /// In ar, this message translates to:
  /// **'{label} خلص'**
  String cloOutLabel(String label);

  /// No description provided for @cloSoldIn30.
  ///
  /// In ar, this message translates to:
  /// **'انباع {count} قطعة بآخر 30 يوم'**
  String cloSoldIn30(int count);

  /// No description provided for @cloTopTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر مبيعاً (30 يوم)'**
  String get cloTopTitle;

  /// No description provided for @cloTopEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما انباع شي بآخر 30 يوم'**
  String get cloTopEmpty;

  /// No description provided for @cloExchange.
  ///
  /// In ar, this message translates to:
  /// **'استبدال'**
  String get cloExchange;

  /// No description provided for @cloExchangeCredit.
  ///
  /// In ar, this message translates to:
  /// **'استبدال من فاتورة {id}: للزبون {amount}'**
  String cloExchangeCredit(int id, String amount);

  /// No description provided for @cloExchangePick.
  ///
  /// In ar, this message translates to:
  /// **'ضيف القطعة الجديدة للفاتورة'**
  String get cloExchangePick;

  /// No description provided for @cloExchangeTake.
  ///
  /// In ar, this message translates to:
  /// **'الفرق: خذ من الزبون {amount}'**
  String cloExchangeTake(String amount);

  /// No description provided for @cloExchangeGiveBack.
  ///
  /// In ar, this message translates to:
  /// **'الفرق: رجّع للزبون {amount}'**
  String cloExchangeGiveBack(String amount);

  /// No description provided for @cloExchangeHow.
  ///
  /// In ar, this message translates to:
  /// **'بالتطبيق: المرتجع انسجل، وسجّل دفع الفاتورة الجديدة كاملة. بالإيد: خذ أو رجّع الفرق بس.'**
  String get cloExchangeHow;

  /// No description provided for @cloExchangeDone.
  ///
  /// In ar, this message translates to:
  /// **'خلص الاستبدال'**
  String get cloExchangeDone;

  /// No description provided for @haseebDockOpen.
  ///
  /// In ar, this message translates to:
  /// **'افتح حسيب'**
  String get haseebDockOpen;

  /// No description provided for @haseebDockHelp.
  ///
  /// In ar, this message translates to:
  /// **'بدك مساعدة بهالخطوة؟'**
  String get haseebDockHelp;

  /// No description provided for @haseebDockHide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get haseebDockHide;

  /// No description provided for @cloAllSections.
  ///
  /// In ar, this message translates to:
  /// **'كل الأقسام'**
  String get cloAllSections;

  /// No description provided for @cloCodeNewBody.
  ///
  /// In ar, this message translates to:
  /// **'استلام موديل بمقاساته، وهالباركود لمقاس منه'**
  String get cloCodeNewBody;

  /// No description provided for @cloCodeExisting.
  ///
  /// In ar, this message translates to:
  /// **'مقاس من موديل موجود'**
  String get cloCodeExisting;

  /// No description provided for @cloCodeExistingBody.
  ///
  /// In ar, this message translates to:
  /// **'اختار الموديل والمقاس، وبصير ينطق فيه'**
  String get cloCodeExistingBody;

  /// No description provided for @cloCodeWhichModel.
  ///
  /// In ar, this message translates to:
  /// **'هالباركود لأي موديل؟'**
  String get cloCodeWhichModel;

  /// No description provided for @cloCodeWhichSize.
  ///
  /// In ar, this message translates to:
  /// **'اختار مقاس ولون هالباركود'**
  String get cloCodeWhichSize;

  /// No description provided for @cloFactoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'باركود المصنع'**
  String get cloFactoryTitle;

  /// No description provided for @cloFactoryNote.
  ///
  /// In ar, this message translates to:
  /// **'القطع عليها باركود؟ امسحه لكل مقاس وبينطق فيه على الكاشير. اللي بلا باركود بنطبعله ملصق.'**
  String get cloFactoryNote;

  /// No description provided for @cloFactoryScan.
  ///
  /// In ar, this message translates to:
  /// **'امسح'**
  String get cloFactoryScan;

  /// No description provided for @cloFactoryPending.
  ///
  /// In ar, this message translates to:
  /// **'الباركود اللي مسحته لأي مقاس؟'**
  String get cloFactoryPending;

  /// No description provided for @cloFactoryThis.
  ///
  /// In ar, this message translates to:
  /// **'هاد'**
  String get cloFactoryThis;

  /// No description provided for @cloFactoryPickPending.
  ///
  /// In ar, this message translates to:
  /// **'اختار مقاس الباركود اللي مسحته'**
  String get cloFactoryPickPending;

  /// No description provided for @cloFactoryTaken.
  ///
  /// In ar, this message translates to:
  /// **'هالباركود لـ «{name}» بالمحل'**
  String cloFactoryTaken(String name);

  /// No description provided for @cloFactoryTwice.
  ///
  /// In ar, this message translates to:
  /// **'هالباركود ممسوح لمقاس تاني'**
  String get cloFactoryTwice;

  /// No description provided for @cloFactoryNeedQty.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكميات أول، وبعدين امسح الباركود'**
  String get cloFactoryNeedQty;

  /// No description provided for @cloFactoryRemove.
  ///
  /// In ar, this message translates to:
  /// **'شيل الباركود'**
  String get cloFactoryRemove;

  /// No description provided for @cloFactoryFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما انحفظ باركود {label}: {reason}'**
  String cloFactoryFailed(String label, String reason);

  /// iOS only (App Store 3.1.1): neutral wording that never mentions a subscription, trial or renewal.
  ///
  /// In ar, this message translates to:
  /// **'أقسام المتجر غير مفعّلة الآن'**
  String get iosStoreInactiveTitle;

  /// No description provided for @iosDataSafe.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محفوظة كما هي: الزبائن والديون والمبيعات والمخزن.'**
  String get iosDataSafe;

  /// No description provided for @iosHowTo.
  ///
  /// In ar, this message translates to:
  /// **'عندما يُفعَّل متجرك اضغط «تحقق من جديد» لتعود إليه.'**
  String get iosHowTo;

  /// No description provided for @iosStillInactive.
  ///
  /// In ar, this message translates to:
  /// **'لم يُفعَّل المتجر بعد.'**
  String get iosStillInactive;

  /// No description provided for @iosNotebookBanner.
  ///
  /// In ar, this message translates to:
  /// **'دفتر الديون مفتوح لك مجاناً.'**
  String get iosNotebookBanner;

  /// No description provided for @iosRegisterHelper.
  ///
  /// In ar, this message translates to:
  /// **'ثلاث خطوات، ويصبح متجرك جاهزاً.'**
  String get iosRegisterHelper;

  /// No description provided for @iosSupportTypeAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get iosSupportTypeAccount;

  /// Assistant consent sheet (App Store 5.1.2(i)): what goes to Google Gemini, asked before the first use.
  ///
  /// In ar, this message translates to:
  /// **'قبل أن تسأل المساعد'**
  String get asConsentTitle;

  /// No description provided for @asConsentLead.
  ///
  /// In ar, this message translates to:
  /// **'المساعد يعمل بخدمة Gemini من Google. عندما تستخدمه، ترسل حسبة إلى Google:'**
  String get asConsentLead;

  /// No description provided for @asConsentText.
  ///
  /// In ar, this message translates to:
  /// **'ما تكتبه أو تقوله للمساعد (يُرسل نصاً، والصوت لا يُرسل).'**
  String get asConsentText;

  /// No description provided for @asConsentShopData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات متجرك التي يحتاجها الجواب: أسماء الأصناف وأسعارها وكمياتها، ملخص المبيعات، أسماء الزبائن وأرقام جوالاتهم وديونهم، وأرصدة المورّدين.'**
  String get asConsentShopData;

  /// No description provided for @asConsentGoogle.
  ///
  /// In ar, this message translates to:
  /// **'تعالج Google هذه البيانات وفق شروط Gemini API، وقد تستخدمها لتحسين خدماتها. لا يُرسل شيء قبل موافقتك، ولا ينفّذ المساعد أي عملية إلا بعد تأكيدك، وبقية حسبة تعمل بدون المساعد.'**
  String get asConsentGoogle;

  /// No description provided for @asConsentPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get asConsentPrivacy;

  /// No description provided for @asConsentAgree.
  ///
  /// In ar, this message translates to:
  /// **'موافق، استخدم المساعد'**
  String get asConsentAgree;

  /// No description provided for @asConsentDecline.
  ///
  /// In ar, this message translates to:
  /// **'لا، شكراً'**
  String get asConsentDecline;

  /// No description provided for @asConsentWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب موافقتي على إرسال البيانات إلى Google'**
  String get asConsentWithdraw;

  /// No description provided for @asConsentWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'سُحبت الموافقة، ولن يُرسل شيء إلى Google. سنسألك من جديد إن فتحت المساعد.'**
  String get asConsentWithdrawn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
