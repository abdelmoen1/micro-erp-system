// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hisbah';

  @override
  String get loading => 'Loading…';

  @override
  String get guideTitle => 'User guide';

  @override
  String get guideCardTitle => 'New to Hisbah?';

  @override
  String get guideCardBody =>
      'Try it in two minutes: add a product by its barcode, then sell it on an invoice.';

  @override
  String get guideStart => 'Start the guide';

  @override
  String get guideLater => 'Later';

  @override
  String guideStep(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get guideWelcomeTitle => 'Welcome to Hisbah';

  @override
  String get guideWelcomeBody =>
      'Together we will try the two things a shop does most: adding a product by barcode and making an invoice by barcode. Everything here is real and saved in your store.';

  @override
  String get guideAddTitle => 'Add your first product by barcode';

  @override
  String get guideAdd1 =>
      'Tap «Scan a product now» and point the camera at the barcode of any product in your shop.';

  @override
  String get guideAdd2 =>
      'If the product is known we fill in its name; you type the price and the quantity on hand.';

  @override
  String get guideAdd3 => 'Tap «Save», then come back to continue the guide.';

  @override
  String get guideAddAction => 'Scan a product now';

  @override
  String get guideAddDone => 'You added your first product. Well done!';

  @override
  String get guideSaleTitle => 'Make your first invoice by barcode';

  @override
  String get guideSale1 =>
      'Tap «Open the sale screen», then scan the product; it goes straight into the cart.';

  @override
  String get guideSale2 =>
      'Scan it again to add one more, or scan other products.';

  @override
  String get guideSale3 =>
      'Tap «Complete sale», choose cash or credit to a customer, then save the invoice.';

  @override
  String get guideSaleAction => 'Open the sale screen';

  @override
  String get guideDoneTitle => 'Ready to work!';

  @override
  String get guideDoneBody =>
      'Invoices are under «Sales», debts under «Customers» and stock under «Products». Settings and support are under «More», where you can open this guide any time.';

  @override
  String get guideFinish => 'Start working';

  @override
  String get guideNext => 'Next';

  @override
  String get guideSkip => 'Skip this step';

  @override
  String get moreGuideSub =>
      'Try adding a product and making an invoice, step by step';

  @override
  String get moreSupport => 'Technical support';

  @override
  String get moreSupportSub =>
      'Send a complaint or a suggestion to the Hisbah team';

  @override
  String get supportType => 'Type of support';

  @override
  String get supportTypeTechnical => 'Technical problem';

  @override
  String get supportTypeAccount => 'Account and subscription';

  @override
  String get supportTypeSuggestion => 'Suggestion';

  @override
  String get supportTypeOther => 'Other';

  @override
  String get supportSubject => 'Subject';

  @override
  String get phSupportSubject =>
      'In a few words, e.g. the printer does not print';

  @override
  String get supportDetails => 'Details';

  @override
  String get phSupportDetails =>
      'What happened, where and when? The more you write, the faster we help';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSent =>
      'Your complaint reached the Hisbah team; we will reply here.';

  @override
  String get supportTypeRequired => 'Choose the type of support.';

  @override
  String get supportSubjectRequired => 'Write the subject.';

  @override
  String get supportDetailsRequired => 'Write the details.';

  @override
  String get supportMine => 'My complaints';

  @override
  String get supportNone => 'You have not sent any complaint yet.';

  @override
  String get supportStatusOpen => 'New';

  @override
  String get supportStatusInProgress => 'In progress';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String get supportReply => 'Reply from the Hisbah team';

  @override
  String get supportLoadError =>
      'Could not load the complaints. Check the connection and try again.';

  @override
  String get phBarcode => 'The number under the barcode bars on the pack';

  @override
  String get phOpeningStock => 'How many you have on the shelf now';

  @override
  String get phPackSize => 'Pieces in one carton';

  @override
  String get phPackPrice => 'Price of a whole carton to the customer';

  @override
  String get phAddQty => 'How much of these goods arrived';

  @override
  String get phReason => 'Why the stock changes, e.g. goods received';

  @override
  String get phAdjustQty => 'The quantity for the change chosen above';

  @override
  String get phStoreName => 'The name printed on top of the receipt';

  @override
  String get phAddress => 'Street or nearest landmark, printed on the receipt';

  @override
  String get phArea => 'City or area, e.g. Nablus';

  @override
  String get phCurrentPw => 'The password you sign in with now';

  @override
  String get phConfirmPw => 'Type the new password again';

  @override
  String get phLoginPw => 'Your account password';

  @override
  String get phRegStoreName => 'Your shop\'s name as customers know it';

  @override
  String get phOwnerName => 'Your full name';

  @override
  String get phStreet => 'Street or nearest landmark';

  @override
  String get phPhone => 'Your mobile number, e.g. 0599123456';

  @override
  String get phCustomerName => 'The customer\'s name as you call them';

  @override
  String get phPaidNow => 'How much the customer paid now, in shekels';

  @override
  String get phPayAmount => 'The amount the customer paid, in shekels';

  @override
  String get phVoidReason => 'Why this invoice is voided';

  @override
  String get splashTagline => 'Your shop ledger, in your pocket';

  @override
  String get splashSubline => 'Sales, debts and stock in one place';

  @override
  String get splashChecking => 'Checking your session';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginHelper => 'Enter your shop account details';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show';

  @override
  String get hidePassword => 'Hide';

  @override
  String get showPasswordA11y => 'Show password';

  @override
  String get hidePasswordA11y => 'Hide password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginSubmitting => 'Signing in…';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get invalidCredentials => 'The phone number or password is incorrect.';

  @override
  String get tooManyAttempts => 'Too many attempts. You can try again in';

  @override
  String loginButtonWait(String time) {
    return 'Wait $time';
  }

  @override
  String get networkError =>
      'Cannot reach the server. Check the internet connection and retry.';

  @override
  String get serverError => 'Server error. Please retry shortly.';

  @override
  String serverReference(String reference) {
    return 'Reference: $reference';
  }

  @override
  String get retry => 'Retry';

  @override
  String get sessionExpired => 'Your session has expired. Sign in to continue.';

  @override
  String get accountInactive =>
      'This account is deactivated. Ask the shop owner to reactivate it.';

  @override
  String get storeRequired =>
      'This account has no shop. Contact support to link it to a shop.';

  @override
  String get platformAdminOnWeb =>
      'This is the platform admin account and has no shop. Open the platform admin dashboard on the Hisbah website from a computer.';

  @override
  String get forbidden => 'You are not allowed to do this.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPos => 'Sell';

  @override
  String get tabCustomers => 'Customers';

  @override
  String get tabProducts => 'Warehouse';

  @override
  String get tabMore => 'More';

  @override
  String get sellA11y => 'Sell';

  @override
  String get sellCurrentA11y => 'Sell — you are on the sale screen';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get offlineBanner => 'No connection — sales need internet';

  @override
  String get placeholderHome => 'Today — owner and manager landing';

  @override
  String get placeholderCustomers => 'Customers list';

  @override
  String get placeholderProducts => 'Products and low stock';

  @override
  String get placeholderPos => 'Sale cart — employee landing';

  @override
  String get placeholderBody =>
      'This screen is designed in S4 (US-1508). Only the app frame is shown here: header, connection status and navigation.';

  @override
  String get placeholderPosBody =>
      'Scanning, cart and checkout are built in a later sprint (S5). Only the app frame is shown here.';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleEmployee => 'Employee';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out?';

  @override
  String get logoutConfirmBody =>
      'You will need your mobile number and password to sign in again.';

  @override
  String get stay => 'Stay';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeTodaySales => 'Today\'s sales';

  @override
  String homeInvoicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices',
      one: '1 invoice',
      zero: 'No invoices yet',
    );
    return '$_temp0';
  }

  @override
  String get homeCash => 'Cash';

  @override
  String get homeCredit => 'On credit';

  @override
  String get homeCollectedToday => 'Collected today';

  @override
  String get homeOutstandingDebts => 'Outstanding debts';

  @override
  String homeCustomersWithDebt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers owe',
      one: '1 customer owes',
      zero: 'No customers owe',
    );
    return '$_temp0';
  }

  @override
  String get homeShortcuts => 'Shortcuts';

  @override
  String get homeNewSale => 'New sale';

  @override
  String get homeRecentInvoices => 'Today\'s latest invoices';

  @override
  String get homeNoInvoices => 'No invoices yet today';

  @override
  String get homeNoInvoicesBody =>
      'Start the first sale from the Sell button below.';

  @override
  String get homeWalkIn => 'Walk-in customer';

  @override
  String get homeLoadError => 'Couldn\'t load today\'s dashboard.';

  @override
  String get currencySymbol => '₪';

  @override
  String get scanEntryTitle => 'View product details';

  @override
  String get scanEntryBody =>
      'Name, price and stock. View only, nothing is added to a sale.';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get scanCloseA11y => 'Close the scanner and return to the sale';

  @override
  String get scanTorchOnA11y => 'Turn the light on';

  @override
  String get scanTorchOffA11y => 'Turn the light off';

  @override
  String get scanInstruction => 'Point the barcode inside the frame';

  @override
  String get scanRead => 'Code read';

  @override
  String get scanPaused => 'Scanning paused';

  @override
  String get scanSearchingCode => 'Looking for a barcode…';

  @override
  String get scanSearchingProduct => 'Looking up the product…';

  @override
  String get scanHintTitle => 'Hard to read?';

  @override
  String get scanHintBody =>
      'Move the barcode closer slowly, tilt the product to avoid glare, and turn on the light. Or type it in.';

  @override
  String get scanManual => 'Enter barcode manually';

  @override
  String get scanFound => 'Product found';

  @override
  String get scanPrice => 'Selling price';

  @override
  String get scanStock => 'Current stock';

  @override
  String get scanBarcodeLabel => 'Barcode';

  @override
  String get scanAnother => 'Scan another product';

  @override
  String get scanBackToSale => 'Back to the sale';

  @override
  String get scanNotFoundTitle => 'No product has this barcode';

  @override
  String get scanNotFoundBody => 'Check the number or scan it again.';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanDeniedTitle => 'Scanning needs the camera';

  @override
  String get scanDeniedBody =>
      'Hisbah uses the camera only to read barcodes while scanning. Allow it now or type the number.';

  @override
  String get scanAllowCamera => 'Allow camera';

  @override
  String get scanBlockedBody =>
      'Camera permission is denied. Turn it on in the phone settings to read barcodes, or type the number.';

  @override
  String get scanBlockedPath => 'Settings → Apps → Hisbah → Permissions →';

  @override
  String get scanBlockedPathCamera => 'Camera';

  @override
  String get scanBlockedPathAllow => '→ Allow only while using the app';

  @override
  String get scanOpenSettings => 'Open settings';

  @override
  String get manualLabel => 'Barcode number';

  @override
  String get manualHint => 'The digits as shown under the barcode bars';

  @override
  String get manualHelper =>
      'Type the digits as they appear under the barcode lines.';

  @override
  String get manualEmpty => 'Enter the barcode number';

  @override
  String get manualSubmit => 'Show product';

  @override
  String get manualCancelA11y => 'Cancel manual entry';

  @override
  String get lookupFailedTitle => 'Couldn\'t show the product';

  @override
  String get lookupSavedForRetry => 'saved for retry.';

  @override
  String get cancel => 'Cancel';

  @override
  String get backWord => 'Back';

  @override
  String get searchByName => 'Search by name';

  @override
  String get scanShort => 'Scan';

  @override
  String get totalWord => 'Total';

  @override
  String get payButton => 'Checkout';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get scanLookingUp => 'Looking up the product…';

  @override
  String get barcodeWord => 'Barcode';

  @override
  String get scanAdded => 'Added to the cart';

  @override
  String scanIncremented(String name) {
    return '+1 · $name';
  }

  @override
  String scanQuantityNow(String quantity) {
    return 'Quantity now $quantity';
  }

  @override
  String get scanAddedWeighed => 'Added by weight';

  @override
  String get scanDuplicate => 'Repeat read, not added';

  @override
  String get scanDuplicateBody =>
      'Same barcode within 1.5 seconds. Scan again in a moment to add one.';

  @override
  String get scanUnknown => 'Unknown barcode';

  @override
  String get scanUnknownBody => 'No product in your store has this code:';

  @override
  String get scanLookupFailed => 'Couldn\'t look up the product';

  @override
  String get scanLookupFailedBody => 'Check the connection, then try again.';

  @override
  String get cartEmptyTitle => 'Scan a product to start';

  @override
  String get cartEmptyBody =>
      'Or search for it by name. Products sold by weight open the weight screen.';

  @override
  String get unitChipPiece => 'Piece';

  @override
  String get unitChipWeighed => 'By weight';

  @override
  String get pieceWord => 'piece';

  @override
  String get piecesWord => 'pieces';

  @override
  String get kgShort => 'kg';

  @override
  String get gramShort => 'g';

  @override
  String get justNew => 'New';

  @override
  String get justIncremented => '+1 now';

  @override
  String get justAddedWeighed => 'Just added';

  @override
  String editWeightOf(String name) {
    return 'Edit the weight of $name';
  }

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String decreaseItem(String name) {
    return 'One less $name';
  }

  @override
  String increaseItem(String name) {
    return 'One more $name';
  }

  @override
  String lineStockNote(String stock) {
    return 'Only $stock in recorded stock — lower the quantity or count the shelf before payment.';
  }

  @override
  String get stockWord => 'Stock';

  @override
  String get weightTitle => 'Enter the weight';

  @override
  String get weightTitleEdit => 'Edit the weight';

  @override
  String get perKg => 'per kg';

  @override
  String get unitKilogram => 'Kilograms';

  @override
  String get unitGram => 'Grams';

  @override
  String get priceWord => 'Price';

  @override
  String gramsEquals(String kg) {
    return '= $kg kg';
  }

  @override
  String get weightHintKg => 'Up to 3 decimals (1 g). Example: 0.750';

  @override
  String get weightHintGram => 'In grams, whole numbers only';

  @override
  String get weightErrorZero => 'Enter a weight above zero';

  @override
  String get weightErrorTooBig => 'The weight is above the allowed maximum';

  @override
  String get weightCtaEmpty => 'Enter the weight to add';

  @override
  String weightCtaAdd(String kg) {
    return 'Add $kg kg ·';
  }

  @override
  String weightCtaUpdate(String kg) {
    return 'Update · $kg kg ·';
  }

  @override
  String get removeFromCart => 'Remove from the cart';

  @override
  String get keyBackspace => 'Delete the last digit';

  @override
  String get keyDecimal => 'Decimal point';

  @override
  String get productSearchTitle => 'Find a product';

  @override
  String get productSearchHint => 'Search by product name or barcode';

  @override
  String get productSearchEmpty => 'No product with this name';

  @override
  String get productSearchEmptyBody =>
      'Check the spelling. Products are added from the web admin.';

  @override
  String get productSearchError => 'Couldn\'t load the products';

  @override
  String get listErrorBody =>
      'Check the connection. The current sale is kept as it is.';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutNotCreatedYet => 'The invoice isn\'t created yet';

  @override
  String get backToCart => 'Back to the cart';

  @override
  String get showItems => 'Show items';

  @override
  String get hideItems => 'Hide items';

  @override
  String get editCart => 'Edit the cart';

  @override
  String get saleModeLabel => 'Sale type';

  @override
  String get modeCash => 'Paid in full';

  @override
  String get modePartial => 'Partial';

  @override
  String get modeCredit => 'Credit';

  @override
  String get paidNowLabel => 'Amount paid now';

  @override
  String paidHint(String total) {
    return 'Above zero and below the total $total';
  }

  @override
  String get paidErrorInvalid =>
      'Enter an amount above zero, with at most 2 decimals.';

  @override
  String get paidErrorNotBelowTotal =>
      'The amount equals or exceeds the total. Choose «Full cash» instead of «Partial».';

  @override
  String get paymentMethodLabel => 'Payment method';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodCredit => 'From credit';

  @override
  String get methodJawwalPay => 'Jawwal Pay';

  @override
  String get methodPalPay => 'PalPay';

  @override
  String get methodBankOfPalestine => 'Bank of Palestine';

  @override
  String get methodNone => 'Nothing';

  @override
  String get customerLabel => 'Customer';

  @override
  String get optionalWord => 'Optional';

  @override
  String get requiredWord => 'Required';

  @override
  String get balanceWord => 'Balance';

  @override
  String get limitWord => 'Limit';

  @override
  String get noLimitLong => 'No credit limit';

  @override
  String get noLimitShort => 'No limit';

  @override
  String get changeWord => 'Change';

  @override
  String get pickCustomer => 'Choose the customer';

  @override
  String get addCustomerToInvoice => 'Add a customer to the invoice';

  @override
  String get customerRequiredPartial =>
      'Choose the customer: a partial sale is recorded as their debt';

  @override
  String get customerRequiredCredit =>
      'Choose the customer: a credit sale is recorded in their name';

  @override
  String get dueLabel => 'Due date';

  @override
  String get optionalParen => '(optional)';

  @override
  String get dueNone => 'No date';

  @override
  String get dueWeek => 'In 7 days';

  @override
  String get dueMonth => 'In 30 days';

  @override
  String get dueOn => 'Due:';

  @override
  String get negativeStockTitle =>
      'More than the stock — fix it before payment';

  @override
  String negativeStockRow(String stock, String quantity) {
    return 'Recorded $stock · sold $quantity';
  }

  @override
  String get negativeStockBody =>
      'The quantity is above the recorded stock. The sale goes through, the stock turns negative and the owner sees it in the stock review list.';

  @override
  String get limitBlockedTitle =>
      'Over the credit limit: you can\'t complete the sale';

  @override
  String limitBalanceNowOf(String name) {
    return '$name\'s balance now';
  }

  @override
  String get limitThisSaleDebt => 'Debt from this sale';

  @override
  String get limitCeiling => 'Credit limit';

  @override
  String get limitOverBy => 'Over the limit by';

  @override
  String limitServerBody(String name) {
    return 'The server refused the sale: $name\'s balance changed since the list loaded and the new debt is now over the limit. No invoice was created.';
  }

  @override
  String get limitBlockedHelp =>
      'Increase the amount paid so the debt stays within the limit, or ask the owner or a manager to complete the sale from their account.';

  @override
  String limitWarnTitle(String name) {
    return '$name\'s balance will go over the credit limit';
  }

  @override
  String limitWarnBody(String after, String limit, String over) {
    return 'Balance after the sale $after, limit $limit (over by $over).';
  }

  @override
  String get limitWarnHelp =>
      'You may override it. You\'ll be asked to confirm, and the override is recorded in your name.';

  @override
  String get submitOfflineTitle => 'No connection: the sale wasn\'t sent';

  @override
  String get submitOfflineBody =>
      'The request didn\'t reach the server. Check the internet, then try again. The sale won\'t be recorded twice.';

  @override
  String get submitUncertainTitle =>
      'Connection lost while saving: the result is uncertain';

  @override
  String get submitUncertainBody =>
      'The sale may or may not be recorded. Try again to check: the same request is sent with the same key, so the sale is never doubled. Editing is locked until it\'s confirmed.';

  @override
  String get submitServerTitle => 'Server error: the sale wasn\'t recorded';

  @override
  String get submitServerBody =>
      'Try again shortly. If it happens again, give the reference code to support.';

  @override
  String get submitRejectedTitle => 'The sale wasn\'t recorded';

  @override
  String get paidWord => 'Paid';

  @override
  String get remainingWord => 'Remaining';

  @override
  String get statusPaidFull => 'Paid in full';

  @override
  String get statusPartialDebt => 'Partial: the rest is debt';

  @override
  String get statusFullDebt => 'Full debt';

  @override
  String get barLimitBlocked =>
      'Can\'t continue: the debt is over the customer\'s limit';

  @override
  String get barPaidFull => 'Paid in full: no debt';

  @override
  String barDebtOn(String amount, String name) {
    return 'A debt of $amount will be recorded on $name';
  }

  @override
  String barDebtNoCustomer(String amount) {
    return '$amount stays as debt: choose the customer';
  }

  @override
  String get confirmSale => 'Confirm sale ·';

  @override
  String get savingSale => 'Saving the sale…';

  @override
  String get savingShort => 'Saving…';

  @override
  String get verifyAndRetry => 'Check and try again';

  @override
  String get continueOverLimit => 'Continue over the limit…';

  @override
  String get retrySale => 'Try again ·';

  @override
  String get overrideTitle => 'Confirm the credit-limit override';

  @override
  String get overrideBalanceNow => 'Current balance';

  @override
  String get overrideBalanceAfter => 'Balance after the sale';

  @override
  String overrideNote(String name, String role) {
    return 'Confirming creates the sale and records the override in the audit log under $name ($role). Closing this sheet doesn\'t complete the sale.';
  }

  @override
  String get overrideForbidden =>
      'The server refused the override: your account no longer has this permission. The sale wasn\'t recorded.';

  @override
  String get overrideBack => 'Back without completing';

  @override
  String get overrideConfirm => 'Approve the override and confirm the sale';

  @override
  String get pickerTitle => 'Choose the customer';

  @override
  String get pickerCancel => 'Cancel';

  @override
  String get pickerSearchHint => 'Search by name or phone number';

  @override
  String get pickerNeedsCustomer =>
      'A partial or credit sale needs a customer to record the debt against.';

  @override
  String get pickerLoading => 'Loading customers';

  @override
  String get pickerEmpty => 'No customer with this name or number';

  @override
  String get pickerEmptyBody =>
      'Check the spelling, or add them as a new customer.';

  @override
  String pickerAddNamed(String name) {
    return 'Add «$name» as a new customer';
  }

  @override
  String get pickerNewCustomer => 'New customer';

  @override
  String get pickerError => 'Couldn\'t load the customers';

  @override
  String get pickerErrorBody =>
      'Check the connection. The current sale is kept as it is.';

  @override
  String get pickerSkip => 'Continue without a customer';

  @override
  String get owesWord => 'Owes';

  @override
  String get noDebtWord => 'No debt';

  @override
  String get newCustomerTitle => 'New customer';

  @override
  String get newCustomerName => 'Customer name';

  @override
  String get newCustomerPhone => 'Phone number';

  @override
  String get newCustomerPhoneHint => 'The customer\'s mobile, 10 digits';

  @override
  String get newCustomerNameRequired => 'Enter the customer\'s name';

  @override
  String get newCustomerPhoneInvalid =>
      'The phone number has 10 digits and starts with 0';

  @override
  String get newCustomerSave => 'Save and choose the customer';

  @override
  String get newCustomerBack => 'Back to search';

  @override
  String get receiptDoneTitle => 'Sale complete';

  @override
  String get receiptPaidWord => 'Paid';

  @override
  String get receiptPaidTail => 'in full';

  @override
  String get receiptDebtWord => 'Debt recorded:';

  @override
  String receiptDebtTail(String name) {
    return 'on $name';
  }

  @override
  String get receiptVoidedTitle => 'Invoice voided';

  @override
  String get receiptInvoiceWord => 'Invoice';

  @override
  String get receiptVoidedTail => 'is kept in the records as «voided»';

  @override
  String get receiptNumber => 'Invoice number';

  @override
  String get receiptDate => 'Date';

  @override
  String get receiptSeller => 'Seller';

  @override
  String get remainingAsDebt => 'Remaining as debt';

  @override
  String get voidedStamp => 'Voided';

  @override
  String receiptNegativeNote(String names) {
    return '«$names» went below zero stock and was added to the owner\'s stock review list.';
  }

  @override
  String receiptOverrideNote(String customer, String user) {
    return '$customer\'s credit limit was overridden with $user\'s approval. The override is in the audit log.';
  }

  @override
  String get receiptReplayNote =>
      'Checked with the server: the sale is recorded only once despite the lost connection.';

  @override
  String receiptVoidedBy(String name, String time) {
    return 'Voided by $name · $time';
  }

  @override
  String receiptVoidReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get receiptVoidEffect =>
      'The stock was returned and the linked debt cancelled. The invoice stays in the records as «voided».';

  @override
  String get newSale => 'New sale';

  @override
  String get voidInvoiceEllipsis => 'Void the invoice…';

  @override
  String voidTitle(int id) {
    return 'Void invoice #$id';
  }

  @override
  String get voidEffectsTitle => 'Voiding will:';

  @override
  String get voidEffectStock => 'Return the items\' quantities to stock.';

  @override
  String voidEffectDebt(String amount, String name) {
    return 'Cancel the linked debt of $amount on $name.';
  }

  @override
  String get voidEffectKept =>
      'Keep the invoice in the records as «voided»; it isn\'t deleted.';

  @override
  String get voidEffectFinal => 'A void can\'t be undone.';

  @override
  String get voidReasonLabel => 'Reason for the void (required)';

  @override
  String get voidReasonRequired =>
      'Write the reason: it\'s saved in the audit log';

  @override
  String get voidBlocked =>
      'This invoice can\'t be voided: it has later payments or returns. Use «Return» from sales management on the web.';

  @override
  String get voidForbidden =>
      'You can\'t void invoices. Only the owner or a manager can.';

  @override
  String get voidNetwork =>
      'No connection: the invoice wasn\'t voided. Try again.';

  @override
  String get voiding => 'Voiding…';

  @override
  String get voidConfirm => 'Void the invoice permanently';

  @override
  String get custSearchHint => 'Search by name or phone';

  @override
  String get custAdd => '+ Customer';

  @override
  String get custSearchMin => 'Type 2 or more characters to search.';

  @override
  String get custEmptyTitle => 'No customers yet';

  @override
  String get custEmptyBody =>
      'Add the customers who buy on credit. A cash sale needs no customer.';

  @override
  String custNoResults(String query) {
    return 'No customer named “$query”';
  }

  @override
  String get custNoResultsBody => 'Add them now with a name and phone.';

  @override
  String custAddNamed(String name) {
    return 'Add “$name”';
  }

  @override
  String get custLoadError =>
      'Couldn\'t load customers. Check the connection and try again.';

  @override
  String get custOverdue => 'Overdue';

  @override
  String get custInactive => 'Inactive';

  @override
  String get custRemaining => 'Still owed';

  @override
  String custOverdueAmount(String amount) {
    return 'Overdue $amount';
  }

  @override
  String custLimit(String amount) {
    return 'Credit limit $amount';
  }

  @override
  String get custNoLimit => 'No credit limit';

  @override
  String get custRecordPayment => 'Record payment';

  @override
  String custCall(String phone) {
    return 'Call $phone';
  }

  @override
  String get custOpenDebts => 'Open debts';

  @override
  String get custNoOpenDebts => 'This customer has no open debts.';

  @override
  String get custRecentPayments => 'Latest payments';

  @override
  String get custNoPayments => 'No payments yet.';

  @override
  String custDebtSale(int id) {
    return 'Invoice #$id';
  }

  @override
  String get custDebtOpening => 'Old debt';

  @override
  String custDue(String date) {
    return 'Due $date';
  }

  @override
  String get custNoDue => 'No due date';

  @override
  String get custStatusOpen => 'Open';

  @override
  String get custReversed => 'Reversed';

  @override
  String get custDetailError => 'Couldn\'t load this customer.';

  @override
  String get custInactiveNote =>
      'This customer is inactive: hidden from new sales, payments are still accepted.';

  @override
  String get custStatementPreparing => 'Preparing the link…';

  @override
  String get custStatementError =>
      'Couldn\'t prepare the statement link. Try again.';

  @override
  String get custStatementMenu => 'Statement link';

  @override
  String get custStatementRenew => 'Renew statement link';

  @override
  String get custStatementRenewBody =>
      'The link you sent before stops at once; send the new link to the customer.';

  @override
  String get custStatementStop => 'Stop statement link';

  @override
  String get custStatementStopBody =>
      'The customer can no longer open the statement from the sent link. You can send a new link any time.';

  @override
  String get custStatementRenewed =>
      'Link renewed. Send it to the customer again.';

  @override
  String get custStatementStopped => 'Statement link stopped.';

  @override
  String get custStatementSendSms => 'Send the statement by SMS';

  @override
  String custStatementSmsText(
    String customer,
    String store,
    String total,
    String link,
  ) {
    return 'Hello $customer, your statement from $store: $total shekels due. Details: $link';
  }

  @override
  String get custStatementSmsHint =>
      'Opens your messages app with the text ready; you press Send.';

  @override
  String get custStatementSmsNoPhone =>
      'The customer\'s number cannot get SMS; type the number in the messages app.';

  @override
  String get custStatementSmsFailed =>
      'Could not open the messages app on this phone.';

  @override
  String get notebookTitle => 'The debt notebook stays free';

  @override
  String get notebookBody =>
      'You can add customers, record their debts and payments, and send them their statement. Selling, stock, suppliers and reports are not active for your store now.';

  @override
  String get notebookOpen => 'Open the debt notebook';

  @override
  String get notebookBanner =>
      'The free trial has ended; the debt notebook is still free for you.';

  @override
  String trialDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left in the free trial',
      one: '1 day left in the free trial',
    );
    return '$_temp0';
  }

  @override
  String trialEndsOn(String date) {
    return 'Ends on $date; after that the debt notebook stays free.';
  }

  @override
  String payTitle(String name) {
    return 'Payment from $name';
  }

  @override
  String get payAmount => 'Amount';

  @override
  String get payFull => 'Full balance';

  @override
  String get payOther => 'Other amount';

  @override
  String payRemainingNote(String amount) {
    return 'Owed $amount';
  }

  @override
  String get payMethod => 'Payment method';

  @override
  String get payNow => 'Owed now';

  @override
  String get payThis => 'This payment';

  @override
  String get payAfter => 'After payment';

  @override
  String get payOldestFirst => 'Applied to the oldest due debts first.';

  @override
  String payConfirm(String amount) {
    return 'Confirm receiving $amount';
  }

  @override
  String get paySaving => 'Recording payment…';

  @override
  String get payRetry => 'Try again';

  @override
  String get payUncertain =>
      'The server didn\'t answer, so we don\'t know if the payment was saved. Tap “Try again”: it is sent with the same key and can\'t be recorded twice.';

  @override
  String get payInvalid => 'Enter a valid amount with at most 2 decimals.';

  @override
  String payCreditNote(String amount) {
    return 'The extra $amount stays with you as the customer\'s credit and pays their next debt.';
  }

  @override
  String get payNoDebtNote =>
      'Owes nothing: the whole amount stays with you as their credit.';

  @override
  String get payCreditAfter => 'Their credit after';

  @override
  String payDoneCredit(String name, String amount) {
    return '$name now has $amount credit with you';
  }

  @override
  String get custCreditTitle => 'Their credit with you';

  @override
  String custCreditChip(String amount) {
    return 'Credit $amount';
  }

  @override
  String get custCreditHint => 'It pays their next debt by itself.';

  @override
  String get custListCredit => 'Credit';

  @override
  String get payNothing => 'This customer owes nothing.';

  @override
  String payDone(String amount) {
    return 'Received $amount';
  }

  @override
  String payDoneRemaining(String name, String amount) {
    return '$name now owes $amount';
  }

  @override
  String get payDoneButton => 'Done';

  @override
  String get prodSearchHint => 'Search by name or barcode';

  @override
  String get prodAdd => '+ Goods';

  @override
  String get prodFilterAll => 'All';

  @override
  String get prodFilterLow => 'Low';

  @override
  String get prodFilterNegative => 'Negative';

  @override
  String get prodEmptyTitle => 'No products yet';

  @override
  String get prodEmptyBody =>
      'Scan a product\'s code to add it quickly, or import your list on the web.';

  @override
  String get prodNoResults => 'No products match this search.';

  @override
  String get prodLoadError => 'Couldn\'t load products.';

  @override
  String get prodStockOk => 'In stock';

  @override
  String get prodStockLow => 'Low';

  @override
  String get prodStockOut => 'Out';

  @override
  String get prodStockNegative => 'Negative';

  @override
  String get prodPerPiece => 'piece';

  @override
  String get prodPerKg => 'kg';

  @override
  String get addTitle => 'Add product';

  @override
  String get addScan => 'Scan a QR code or barcode';

  @override
  String get addScanSub => 'We read what the code holds and fill the form';

  @override
  String get addManual => 'Enter manually';

  @override
  String get addManualSub => 'For products without a code, like weighed goods';

  @override
  String get addChecking => 'Checking the code…';

  @override
  String get addExistsTitle => 'Product already exists';

  @override
  String addExistsBody(String code) {
    return 'Barcode $code is already in your store. It won\'t be added twice.';
  }

  @override
  String get addScanAnother => 'Scan another code';

  @override
  String get addFromCode => 'From code';

  @override
  String get addBarcodeOnly =>
      'The code holds only the barcode. Add the name and price.';

  @override
  String addReadFields(String fields) {
    return 'Read from the code: $fields. Check them before saving.';
  }

  @override
  String get addFieldName => 'name';

  @override
  String get addFieldBarcode => 'barcode';

  @override
  String get addFieldPrice => 'price';

  @override
  String get addFieldUnit => 'unit';

  @override
  String get addUnreadable =>
      'This code holds no product data. Enter the product manually; its content won\'t be used.';

  @override
  String get addManualNote =>
      'Manual entry. Name and selling price are required.';

  @override
  String get addLookupFailed =>
      'Couldn\'t check for an existing product now; it is checked again on save.';

  @override
  String get addFromCatalog =>
      'Hisbah already knows this product, so its name and unit are filled in. Enter your store\'s selling price, cost and quantity.';

  @override
  String get formNewTitle => 'New product';

  @override
  String get formName => 'Product name';

  @override
  String get formNameHint => 'e.g. Medjool dates 1 kg';

  @override
  String get formBarcode => 'Barcode';

  @override
  String get formOptional => 'Optional';

  @override
  String get formSoldBy => 'Sold';

  @override
  String get formByPiece => 'By the piece';

  @override
  String get formByKg => 'By weight (kg)';

  @override
  String get formPrice => 'Price to the customer (selling price)';

  @override
  String get formCost => 'What it costs you (purchase price)';

  @override
  String get formStock => 'Stock now';

  @override
  String get formMin => 'Alert me when stock reaches';

  @override
  String get formNameRequired => 'Enter the product name.';

  @override
  String get formPriceInvalid => 'Enter a valid price.';

  @override
  String get formStockPiece => 'Whole number for a piece product.';

  @override
  String get formStockKg => 'Up to 3 decimals.';

  @override
  String get formSave => 'Save product';

  @override
  String get formSaving => 'Saving…';

  @override
  String get formNetwork =>
      'Couldn\'t save: no connection. Your entries are kept; try again.';

  @override
  String get formForbidden =>
      'Only an owner or manager can add products. Ask the owner to add it.';

  @override
  String get formFailed => 'Couldn\'t save. Please try again.';

  @override
  String savedTitle(String name) {
    return '“$name” added';
  }

  @override
  String get savedScanNext => 'Scan another product';

  @override
  String get savedBack => 'Back to products';

  @override
  String get homeAttention => 'Needs your attention';

  @override
  String homeOverdueAlert(int count) {
    return 'Overdue debts: $count';
  }

  @override
  String homeDueTodayAlert(int count) {
    return 'Due today: $count';
  }

  @override
  String homeLowStockAlert(int count) {
    return 'Products below minimum: $count';
  }

  @override
  String homeNegativeAlert(int count) {
    return 'Negative stock to review: $count';
  }

  @override
  String get homeAllClear => 'Nothing needs your attention right now.';

  @override
  String get homeCollections => 'Collections';

  @override
  String homeCollectionsSplit(String atSale, String repayments) {
    return 'At sale $atSale · debts $repayments';
  }

  @override
  String get loginNoAccount => 'No account yet?';

  @override
  String get loginCreateStore => 'Create a new store';

  @override
  String get storeSuspended =>
      'This store\'s account is suspended. Contact Hisbah to reactivate it.';

  @override
  String get registerTitle => 'Create a new store';

  @override
  String get registerHelper => 'Three steps, then a free 30-day trial.';

  @override
  String registerStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get registerStepStore => 'Store';

  @override
  String get registerStepStoreSub =>
      'Start with your store\'s name and its owner.';

  @override
  String get registerStepContact => 'Location and contact';

  @override
  String get registerStepContactSub =>
      'The phone and address appear on the customer\'s receipt.';

  @override
  String get registerStepAccount => 'Sign-in details';

  @override
  String get registerStepAccountSub =>
      'Choose the password you sign in to Hisbah with, together with your mobile number.';

  @override
  String get storeNameLabel => 'Store name';

  @override
  String get ownerNameLabel => 'Owner\'s name';

  @override
  String get storePhoneLabel => 'Phone number';

  @override
  String get cityLabel => 'City';

  @override
  String get cityHint => 'Choose the city';

  @override
  String get streetLabel => 'Address (street and area)';

  @override
  String get passwordConfirmLabel => 'Confirm password';

  @override
  String get passwordMinHint => 'A sign-in password, at least 8 characters';

  @override
  String get storeNameRequired => 'Enter the store name.';

  @override
  String get ownerNameRequired => 'Enter the owner\'s name.';

  @override
  String get phoneRequired => 'Enter your mobile number.';

  @override
  String get phoneInvalid =>
      'A mobile number has 10 digits and starts with 05, like 0599123456.';

  @override
  String get cityRequired => 'Choose the city.';

  @override
  String get streetRequired => 'Enter the store\'s address.';

  @override
  String get passwordTooShort => 'The password needs at least 8 characters.';

  @override
  String get passwordMismatch =>
      'The confirmation does not match the password.';

  @override
  String get phoneTaken =>
      'This number is already registered. Sign in, or use another number.';

  @override
  String get registerFailedTaken =>
      'The store was not created: the mobile number is in use.';

  @override
  String get registerFailedValidation =>
      'The store was not created. Check the marked fields.';

  @override
  String get registerNetworkError =>
      'Could not reach the server. Your details are still in the form; try again.';

  @override
  String get registerServerError =>
      'A server error stopped the store from being created. Try again shortly.';

  @override
  String get registerNext => 'Next';

  @override
  String get registerBack => 'Back';

  @override
  String get registerSubmit => 'Create the store';

  @override
  String get registerSubmitting => 'Creating the store…';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get registerSignIn => 'Sign in';

  @override
  String get subscriptionTrialEndedTitle => 'Your free trial has ended';

  @override
  String get subscriptionPaidEndedTitle =>
      'Your store\'s subscription has ended';

  @override
  String subscriptionEndedOn(String store, String date) {
    return '«$store», ended on $date';
  }

  @override
  String get subscriptionDataSafe =>
      'Your data is kept as it is: customers, debts, sales and products. Everything is back as soon as the subscription is activated.';

  @override
  String get subscriptionContactSupport => 'Contact support';

  @override
  String subscriptionSupportMessage(String store, String phone) {
    return 'Hello, I need help with «$store» on Hisbah.\nMobile: $phone';
  }

  @override
  String subscriptionWhatsappFailed(String number) {
    return 'Could not open WhatsApp. Support number: $number';
  }

  @override
  String get subscriptionCheckAgain => 'Check again';

  @override
  String get subscriptionChecking => 'Checking…';

  @override
  String get subscriptionStillInactive => 'The subscription is not active yet.';

  @override
  String get saleScanTitle => 'Scan products to sell';

  @override
  String get saleScanKeepGoing => 'Camera on: scan the next product';

  @override
  String get saleScanCloseA11y => 'Close the camera and go back to the cart';

  @override
  String get cartPanelTitle => 'Cart';

  @override
  String get saleScanEmptyBody =>
      'Point the camera at a product\'s barcode. It stays open so you can add products one after another.';

  @override
  String get completeSale => 'Complete sale';

  @override
  String methodRecordOnly(String method) {
    return 'Check the money reached $method before confirming; Hisbah only records the payment and does not verify it.';
  }

  @override
  String get invTitle => 'Add products by scanning';

  @override
  String get invInstruction =>
      'Scan a product\'s barcode to add it to your store. It never goes into the sale cart.';

  @override
  String get invWaiting => 'Finish or close the form to scan the next product';

  @override
  String get invCloseA11y => 'Close the camera and go back to products';

  @override
  String get invBackToScanning => 'Close and go back to scanning';

  @override
  String invStockNow(String stock) {
    return 'In stock now $stock';
  }

  @override
  String get invExistsNote =>
      'This product is already in your store, so it will not be added again. To record new goods for it, choose «Add quantity».';

  @override
  String get invAddStock => 'Add quantity';

  @override
  String invAddStockQty(String unit) {
    return 'Quantity received ($unit)';
  }

  @override
  String get invReason => 'Reason';

  @override
  String get invReasonDefault => 'Goods received';

  @override
  String get invReasonRequired => 'Write why the quantity is added.';

  @override
  String get invQtyPiece => 'Enter a whole number above zero.';

  @override
  String get invQtyKg => 'Enter a weight above zero, up to 3 decimals.';

  @override
  String get invAddStockSave => 'Add to stock';

  @override
  String invStockAdded(String name, String stock) {
    return 'Quantity added to «$name». In stock now $stock';
  }

  @override
  String get invStockForbidden =>
      'Only the owner or a manager can change stock.';

  @override
  String invOpeningStock(String unit) {
    return 'Quantity on hand now ($unit)';
  }

  @override
  String get invNetworkUncertain =>
      'The connection dropped before the server answered, so the save may have gone through. Your entries are kept; tap «Retry» and we will check without adding the product twice.';

  @override
  String get invFromCatalog =>
      'Known in Hisbah: name and unit are filled in. Add your store\'s prices and quantity.';

  @override
  String get packWord => 'carton';

  @override
  String unitChipPack(int size) {
    return 'Carton ×$size';
  }

  @override
  String packPer(int size) {
    return 'carton ($size pieces)';
  }

  @override
  String packEquals(String pieces) {
    return '= $pieces pieces';
  }

  @override
  String addPackLine(int size, String price) {
    return '+ carton ($size pieces) for $price';
  }

  @override
  String get packToggle => 'Also sold by the carton (wholesale)';

  @override
  String get packToggleSub =>
      'Stock stays in pieces; selling a carton takes all its pieces.';

  @override
  String get packSizeLabel => 'Pieces per carton';

  @override
  String get packPriceLabel => 'Price of a whole carton';

  @override
  String get packSizeInvalid => 'A whole number from 2 to 10000.';

  @override
  String get packPriceNotAbovePiece =>
      'The carton price must be higher than one piece. Did you type the piece price here?';

  @override
  String packPerPiece(String price) {
    return 'One piece inside the carton costs $price.';
  }

  @override
  String packPerPieceVs(String pack, String piece) {
    return 'One piece inside the carton costs $pack, against $piece on its own.';
  }

  @override
  String get invQtyPack => 'Enter a whole number of cartons above zero.';

  @override
  String get formPriceHelpPiece => 'What the customer pays for one piece.';

  @override
  String get formPriceHelpKg => 'What the customer pays for one kg.';

  @override
  String get formCostHelp =>
      'What you pay the supplier; customers never see it';

  @override
  String get formMinHelp => 'At this number or less it shows as low';

  @override
  String get formRequiredA11y => 'required';

  @override
  String get formFixErrors => 'Check the fields marked in red.';

  @override
  String get subscriptionHowTo =>
      'The store owner manages the store subscription. Once it is active, tap «Check again» to return to your store.';

  @override
  String get subscriptionDetails =>
      'Mention these details when you get in touch:';

  @override
  String subscriptionStoreLine(String store) {
    return 'Store: $store';
  }

  @override
  String subscriptionPhoneLine(String phone) {
    return 'Mobile: $phone';
  }

  @override
  String get subscriptionCopy => 'Copy details';

  @override
  String get subscriptionCopied => 'Details copied.';

  @override
  String get discardTitle => 'Discard what you typed?';

  @override
  String get discardBody =>
      'This product is not saved yet. Leaving now loses what you entered.';

  @override
  String get discardKeep => 'Keep editing';

  @override
  String get discardConfirm => 'Discard and leave';

  @override
  String get saleDetailError =>
      'Could not load the invoice. Check the connection and try again.';

  @override
  String saleReturnedNote(String amount) {
    return 'Goods worth $amount were returned from this invoice.';
  }

  @override
  String get moreSectionStore => 'Store';

  @override
  String get moreStaff => 'Staff';

  @override
  String get moreStaffSub => 'Invite, change roles, deactivate';

  @override
  String get moreStoreInfo => 'Store details';

  @override
  String get moreStoreInfoSub => 'Name, phone and address on receipts';

  @override
  String get moreSectionStock => 'Stock';

  @override
  String get moreLowStock => 'Running low';

  @override
  String get moreLowStockSub => 'At or below their alert level';

  @override
  String get moreNegative => 'Negative stock to review';

  @override
  String get moreNegativeSub => 'Sold beyond the recorded quantity';

  @override
  String get moreSectionSales => 'Sales';

  @override
  String get moreSalesHistory => 'Sales history';

  @override
  String get moreSalesHistorySub => 'Every invoice, each one in full';

  @override
  String get moreSectionSettings => 'Settings';

  @override
  String get morePassword => 'Change password';

  @override
  String get morePasswordSub => 'Other devices are signed out';

  @override
  String get moreSubscription => 'Subscription';

  @override
  String moreSubTrialUntil(String date) {
    return 'Free trial until $date';
  }

  @override
  String moreSubActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get moreSubActive => 'Active';

  @override
  String get moreSubContact => 'Contact the Hisbah team on WhatsApp';

  @override
  String moreSubWhatsappText(String store) {
    return 'Hello, about the Hisbah subscription of «$store».';
  }

  @override
  String get staffTitle => 'Staff';

  @override
  String get staffInvite => 'Invite staff';

  @override
  String get staffEmpty =>
      'No staff yet. Invite the first one with a link they open on their phone.';

  @override
  String get staffYou => 'You';

  @override
  String get staffInactive => 'Deactivated';

  @override
  String get staffMakeManager => 'Make manager';

  @override
  String get staffMakeEmployee => 'Make employee';

  @override
  String get staffDeactivate => 'Deactivate';

  @override
  String staffDeactivateTitle(String name) {
    return 'Deactivate $name?';
  }

  @override
  String get staffDeactivateBody =>
      'They are signed out everywhere at once and cannot sign in. Their sales and payments stay in their name.';

  @override
  String get staffRolesNote =>
      'Manager: everything except staff and store details. Employee: sales, customers and payments; no returns, voids, stock changes or credit-limit overrides.';

  @override
  String get staffLoadError =>
      'Could not load the staff. Check the connection and try again.';

  @override
  String get staffActionError =>
      'That did not go through. Check the connection and try again.';

  @override
  String get staffOwnerOnly => 'Only the owner manages staff.';

  @override
  String staffRoleChanged(String name, String role) {
    return '$name is now $role.';
  }

  @override
  String staffDeactivated(String name) {
    return '$name was deactivated.';
  }

  @override
  String get inviteRole => 'Role';

  @override
  String get inviteValid => 'Link valid for';

  @override
  String get invite24h => '24 hours';

  @override
  String get invite3d => '3 days';

  @override
  String get invite7d => '7 days';

  @override
  String get inviteCreate => 'Create invite link';

  @override
  String get inviteCreating => 'Creating…';

  @override
  String get inviteReady =>
      'The invite is ready. Send the link to your staff member; it is shown here only once.';

  @override
  String inviteExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get inviteHowTo =>
      'They open the link, enter their name, email and a password, then sign in to the Hisbah app.';

  @override
  String get inviteCopy => 'Copy link';

  @override
  String get inviteCopied => 'Link copied.';

  @override
  String get inviteWhatsapp => 'Send on WhatsApp';

  @override
  String inviteWhatsappText(String store, String role, String link) {
    return 'You are invited to join «$store» on Hisbah as $role. Open the link to create your account:\n$link';
  }

  @override
  String get inviteWhatsappFailed =>
      'Could not open WhatsApp. Copy the link and send it any way you like.';

  @override
  String get inviteDone => 'Done';

  @override
  String get storeTitle => 'Store details';

  @override
  String get storeName => 'Store name';

  @override
  String get storePhone => 'Store phone';

  @override
  String get storePhoneHint => 'Shown on the receipt, e.g. 0599123456';

  @override
  String get storeAddress => 'Address';

  @override
  String get storeArea => 'Area or city';

  @override
  String get storeReceiptNote =>
      'These details are printed at the top of every receipt.';

  @override
  String get storeSave => 'Save changes';

  @override
  String get storeSaved => 'Store details saved.';

  @override
  String get storeOwnerOnly => 'Only the owner edits the store details.';

  @override
  String get storeLoadError =>
      'Could not load the store details. Check the connection and try again.';

  @override
  String get pwTitle => 'Change password';

  @override
  String get pwCurrent => 'Current password';

  @override
  String get pwNew => 'New password';

  @override
  String get pwConfirm => 'Confirm the new password';

  @override
  String get pwHelp => 'At least 8 characters; other devices are signed out';

  @override
  String get pwSave => 'Change password';

  @override
  String get pwDone => 'Password changed; other devices were signed out.';

  @override
  String get pwCurrentRequired => 'Enter your current password.';

  @override
  String get pwShort => 'At least 8 characters.';

  @override
  String get pwMismatch => 'The confirmation does not match.';

  @override
  String get salesTitle => 'Sales history';

  @override
  String get salesToday => 'Today';

  @override
  String get sales7 => 'Last 7 days';

  @override
  String get sales30 => 'Last 30 days';

  @override
  String get salesAll => 'All';

  @override
  String get salesEmpty => 'No sales in this period.';

  @override
  String get salesLoadError =>
      'Could not load the sales. Check the connection and try again.';

  @override
  String get salesMore => 'Show more';

  @override
  String get salesMoreError => 'Could not load more. Tap to try again.';

  @override
  String get salesWalkIn => 'Walk-in';

  @override
  String salesItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get saleStatusPaid => 'Paid';

  @override
  String get saleStatusCredit => 'On credit';

  @override
  String get saleStatusPartial => 'Part paid';

  @override
  String get prodDetailError =>
      'Could not load the product. Check the connection and try again.';

  @override
  String get prodStockNowLabel => 'In stock';

  @override
  String prodMinimumLabel(String qty) {
    return 'Alert at $qty';
  }

  @override
  String prodCostLabel(String price) {
    return 'Cost $price';
  }

  @override
  String prodPackLabel(int size, String price) {
    return 'Carton of $size for $price';
  }

  @override
  String get prodEdit => 'Edit product';

  @override
  String get prodAdjust => 'Count or adjust stock';

  @override
  String get prodMovements => 'Stock movements';

  @override
  String get prodNoMovements => 'No movements yet.';

  @override
  String get prodDeactivate => 'Deactivate product';

  @override
  String prodDeactivateTitle(String name) {
    return 'Deactivate «$name»?';
  }

  @override
  String get prodDeactivateBody =>
      'It leaves the till and the product list. Its movements and past sales stay on record, and you can bring it back any time from «Stopped».';

  @override
  String prodDeactivated(String name) {
    return '«$name» was deactivated.';
  }

  @override
  String get prodInactiveNote =>
      'This product is deactivated: it is not sold and not listed.';

  @override
  String get prodFilterInactive => 'Stopped';

  @override
  String get prodReactivate => 'Bring the product back';

  @override
  String get prodReactivated =>
      'The product is back on sale and in the list, as it was.';

  @override
  String get invOpenProduct => 'Edit price and details';

  @override
  String get prodSaved => 'Changes saved.';

  @override
  String get prodViewOnly =>
      'Only the owner or a manager edits products and stock.';

  @override
  String get moveOpening => 'Opening stock';

  @override
  String get moveSale => 'Sale';

  @override
  String get moveVoid => 'Voided sale';

  @override
  String get moveReturn => 'Return';

  @override
  String get moveIn => 'Adjustment in';

  @override
  String get moveOut => 'Adjustment out';

  @override
  String moveAfter(String qty) {
    return 'then $qty';
  }

  @override
  String adjTitle(String name) {
    return 'Adjust «$name»';
  }

  @override
  String get adjCount => 'Shelf count';

  @override
  String get adjDelta => 'Add or remove';

  @override
  String get adjCartons => 'Receive cartons';

  @override
  String adjCountLabel(String unit) {
    return 'How many are there now? ($unit)';
  }

  @override
  String adjDeltaLabel(String unit) {
    return 'Quantity ($unit); negative to remove';
  }

  @override
  String adjCartonsLabel(int size) {
    return 'Cartons received ($size pieces each)';
  }

  @override
  String get adjReason => 'Reason';

  @override
  String get adjReasonCount => 'Shelf count';

  @override
  String get adjReasonDamaged => 'Damaged or expired';

  @override
  String get adjReasonReceived => 'Goods received';

  @override
  String get adjReasonFix => 'Fixing an entry mistake';

  @override
  String adjPreview(String from, String to) {
    return 'Recorded $from → after $to';
  }

  @override
  String get adjNoChange => 'That matches the record; nothing to change.';

  @override
  String get adjNegative => 'An adjustment cannot make the stock negative.';

  @override
  String get adjInvalidPiece => 'A whole number for a piece product.';

  @override
  String get adjInvalidKg => 'Up to 3 decimal places.';

  @override
  String get adjSave => 'Save adjustment';

  @override
  String adjDone(String stock) {
    return 'Stock adjusted. Now $stock';
  }

  @override
  String get lowTitle => 'Running low';

  @override
  String get lowEmpty => 'Every product is above its alert level.';

  @override
  String lowRow(String stock, String min) {
    return 'Stock $stock · alert at $min';
  }

  @override
  String get negTitle => 'Negative stock to review';

  @override
  String get negEmpty => 'No products below zero.';

  @override
  String get negHelp =>
      'These were sold beyond the recorded stock. Count the shelf, then correct the stock on the product page.';

  @override
  String negSale(int id, String qty) {
    return 'Invoice #$id · $qty';
  }

  @override
  String get listLoadError =>
      'Could not load. Check the connection and try again.';

  @override
  String get legacyAction => 'Record an old debt';

  @override
  String get custFilterAll => 'All';

  @override
  String get custFilterOwing => 'Owe money';

  @override
  String get custFilterOverdue => 'Overdue';

  @override
  String get custFilterNone => 'Nobody here right now.';

  @override
  String get legacyActionSub =>
      'A customer\'s debt from before Hisbah, from your old notebook';

  @override
  String get legacyTitle => 'Record an old debt';

  @override
  String get legacyIntro =>
      'Recorded as a debt on the customer only: not a sale, no stock change, no cash.';

  @override
  String get legacyCustomer => 'Customer';

  @override
  String get legacyPickCustomer => 'Choose the customer';

  @override
  String get legacyChange => 'Change';

  @override
  String get legacyAmount => 'Amount owed';

  @override
  String get legacyAmountHint => 'e.g. 150';

  @override
  String get legacyAmountInvalid =>
      'Enter an amount above zero with at most two decimals.';

  @override
  String get legacyAmountTooBig => 'The amount is above the limit.';

  @override
  String get legacyPartlyPaid =>
      'If the customer already paid part of it, enter only what is left.';

  @override
  String get legacyOrigin => 'Debt date';

  @override
  String get legacyOriginNone => 'Not set';

  @override
  String get legacyDue => 'Due date (optional)';

  @override
  String get legacyDueNone => 'No due date';

  @override
  String get legacyNote => 'Note (optional)';

  @override
  String get legacyNoteHint => 'e.g. from the old debt notebook';

  @override
  String get legacyClear => 'Clear';

  @override
  String get legacySave => 'Record the debt';

  @override
  String get legacySaving => 'Recording…';

  @override
  String get legacyRetry => 'Try again';

  @override
  String get legacyUncertain =>
      'The connection dropped before the server answered; the debt may be recorded. Tap «Try again»: it will not be recorded twice.';

  @override
  String get legacyConfirmTitle => 'Confirm the old debt';

  @override
  String legacyConfirmBody(String name, String amount) {
    return 'An old debt of $amount will be recorded on $name. You can edit or delete it later on the web.';
  }

  @override
  String get legacyConfirmOk => 'Yes, record it';

  @override
  String get legacyBack => 'Back';

  @override
  String get legacyDone => 'Old debt recorded';

  @override
  String legacyDoneBody(String name, String amount) {
    return '$name now has an old debt of $amount.';
  }

  @override
  String get legacyDoneButton => 'Done';

  @override
  String get legacyForbidden =>
      'Only the owner or a manager can record old debts.';

  @override
  String legacySince(String date) {
    return 'Since $date';
  }

  @override
  String get offlineSavedBanner =>
      'Offline — sales and payments are saved on the phone and sent when the internet is back';

  @override
  String offlineSavedBannerCount(int count) {
    return 'Offline — $count saved on the phone, waiting to be sent';
  }

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String syncPending(int count) {
    return 'Waiting to sync ($count)';
  }

  @override
  String syncOfflinePending(int count) {
    return 'Offline · $count';
  }

  @override
  String syncNeedsReview(int count) {
    return 'Needs review ($count)';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncTitle => 'Sync';

  @override
  String syncOfflineTitle(int count) {
    return 'Offline · $count waiting to be sent';
  }

  @override
  String get syncAllSent => 'Everything has reached the server';

  @override
  String syncStuck(int count) {
    return '$count could not be sent after many tries. Contact support if this continues.';
  }

  @override
  String syncHeldTitle(int count) {
    return 'Held by the server for review ($count)';
  }

  @override
  String get syncHeldHelp =>
      'Nothing was deleted. The owner or a manager reviews them on the Hisbah website.';

  @override
  String get syncHeldPayment =>
      'The payment is more than the customer owes on the server now.';

  @override
  String get syncHeldClock =>
      'The time of this operation is out of range. Check the phone clock.';

  @override
  String get syncPendingTitle => 'Waiting to be sent';

  @override
  String get syncNothingPending => 'Nothing is waiting.';

  @override
  String get syncItemSale => 'Sale';

  @override
  String get syncItemCreditSale => 'Credit sale';

  @override
  String get syncItemPayment => 'Payment';

  @override
  String get syncItemPurchase => 'Goods from a supplier';

  @override
  String syncItemStuck(int count) {
    return 'Failed $count times';
  }

  @override
  String queueWarnBody(int count, int limit) {
    return '$count of $limit operations are waiting. Connect and sync now.';
  }

  @override
  String get queueFullTitle =>
      'The queue is full — no new sale or payment can be saved offline';

  @override
  String get queueFullBody =>
      '1000 operations on this phone have not been sent yet. Connect to send them, then continue. Searching and viewing still work.';

  @override
  String get receiptPendingNote =>
      'Saved on the phone. It is sent automatically when the internet is back.';

  @override
  String get receiptLocalRef => 'Temporary no.';

  @override
  String payPendingNote(String ref) {
    return 'Saved on the phone ($ref); sent when the internet is back.';
  }

  @override
  String logoutPendingTitle(int count) {
    return '$count operations not sent yet';
  }

  @override
  String get logoutPendingBody =>
      'You cannot sign out until they are sent, so none is lost or credited to another account.';

  @override
  String get formByCarton => 'By the carton';

  @override
  String get cartonsLabel => 'Cartons you have';

  @override
  String get cartonsHint => 'How many on the shelf';

  @override
  String get looseLabel => 'Extra pieces';

  @override
  String get looseHint => 'From an opened carton';

  @override
  String get cartonPriceLabel => 'Carton price (wholesale)';

  @override
  String get piecePriceLabel => 'Price of one piece';

  @override
  String cartonTotal(int total) {
    return 'Total: $total pieces';
  }

  @override
  String get cartonsInvalid => 'Enter a whole number, 0 or more.';

  @override
  String looseTooMany(int size) {
    return 'Extra pieces must be fewer than $size; otherwise it is a full carton.';
  }

  @override
  String get prodColName => 'Product';

  @override
  String get prodColCartons => 'Cartons';

  @override
  String get prodColPieces => 'Pieces';

  @override
  String get prodColPrice => 'Piece price';

  @override
  String cartonsCell(int count) {
    return '$count cartons';
  }

  @override
  String cartonsCellLoose(int count, int pieces) {
    return '$count cartons + $pieces';
  }

  @override
  String get loginPhoneLabel => 'Mobile number';

  @override
  String get phLoginPhone => 'e.g. 0599123456';

  @override
  String get loginForgot => 'Forgot the password?';

  @override
  String get ownerPhoneLabel => 'Your mobile number (you sign in with it)';

  @override
  String get otpTitle => 'Confirmation code';

  @override
  String otpSentTo(String phone) {
    return 'We sent a 6-digit code by SMS to $phone.';
  }

  @override
  String get otpCodeLabel => 'Code';

  @override
  String get phOtpCode => '6 digits';

  @override
  String get otpCodeInvalid => 'The code has 6 digits.';

  @override
  String get otpResend => 'Send a new code';

  @override
  String otpResendIn(int seconds) {
    return 'New code in ${seconds}s';
  }

  @override
  String get otpChangeNumber => 'Change the number';

  @override
  String get otpSend => 'Send the code';

  @override
  String get otpDailyLimit =>
      'Code messages are paused for today. Try tomorrow or contact support.';

  @override
  String get otpSendFailed =>
      'The message could not be sent. Try again shortly.';

  @override
  String get otpUnavailable => 'Code messages are not available now.';

  @override
  String get registerConfirmCode => 'Confirm the code and create the store';

  @override
  String get resetTitle => 'Reset the password';

  @override
  String get resetHelper =>
      'Enter your mobile number and we will text you a code to choose a new password.';

  @override
  String get resetSave => 'Save the new password';

  @override
  String get resetDone =>
      'Password changed. Sign in with your number and the new password.';

  @override
  String get morePhone => 'Sign-in mobile number';

  @override
  String get morePhoneAdd => 'Add your number to sign in with it';

  @override
  String get phoneTitle => 'Sign-in mobile number';

  @override
  String get phoneHelper => 'You sign in with this number and your password.';

  @override
  String get phoneNewLabel => 'Mobile number';

  @override
  String get phoneSave => 'Save the number';

  @override
  String get phoneDone => 'Number saved. Sign in with it from now on.';

  @override
  String get goodsTitle => 'Receive goods';

  @override
  String get goodsStepItems => 'Goods';

  @override
  String get goodsStepSupplier => 'Supplier';

  @override
  String get goodsScan => 'Scan barcode';

  @override
  String get goodsManual => 'Add by hand';

  @override
  String get goodsEmpty => 'Scan the first item';

  @override
  String get goodsNextSupplier => 'Next: supplier';

  @override
  String get goodsItemEdit => 'Item';

  @override
  String get goodsScanned => 'Scanned';

  @override
  String get goodsKindCarton => 'Carton';

  @override
  String get goodsKindWeight => 'Weight';

  @override
  String get goodsName => 'Name';

  @override
  String get goodsByCase => 'Comes in cases';

  @override
  String get goodsByCaseSub => 'A case holds cartons, each carton holds pieces';

  @override
  String get goodsCases => 'Cases';

  @override
  String get goodsCaseSize => 'Cartons per case';

  @override
  String get goodsCartonsOutside => 'Cartons outside a case';

  @override
  String get goodsCaseSizeRequired => 'Enter how many cartons are in a case';

  @override
  String get goodsBuyCase => 'Price per case';

  @override
  String goodsCasesValue(String cases, String cartons, String pieces) {
    return '$cases cases, $cartons cartons, $pieces pieces';
  }

  @override
  String purchaseCases(String count) {
    return '$count cases';
  }

  @override
  String get goodsCartons => 'Cartons';

  @override
  String get goodsPackSize => 'Pieces per carton';

  @override
  String get goodsQuantity => 'Quantity';

  @override
  String get goodsKilos => 'Quantity (kg)';

  @override
  String get goodsSellPiece => 'Piece selling price';

  @override
  String get goodsSellKilo => 'Kilo selling price';

  @override
  String get goodsAddToList => 'Add to list';

  @override
  String get goodsSaveLine => 'Save';

  @override
  String get goodsNumberRequired => 'Enter a number';

  @override
  String get goodsRemove => 'Remove';

  @override
  String get goodsSupplierName => 'Supplier name';

  @override
  String get goodsSupplierRequired => 'Enter the supplier';

  @override
  String get goodsBuyCarton => 'Buying price';

  @override
  String get goodsBuyKilo => 'Buying price per kilo';

  @override
  String get goodsBuyRequired => 'Required';

  @override
  String get goodsLineTotal => 'Subtotal';

  @override
  String get goodsTotal => 'Total';

  @override
  String get goodsSave => 'Record goods';

  @override
  String get goodsFinish => 'Done';

  @override
  String get goodsQueued =>
      'Saved on the phone without internet. New items can be sold now; the invoice is sent by itself when the internet is back.';

  @override
  String get suppliersTitle => 'Suppliers';

  @override
  String get suppliersSub => 'Invoices and payments';

  @override
  String get suppliersEmpty => 'No suppliers yet';

  @override
  String get supplierOwed => 'You owe the supplier';

  @override
  String get supplierPay => 'Record payment';

  @override
  String get supplierPayTitle => 'Pay the supplier';

  @override
  String get supplierOwes => 'You owe';

  @override
  String get supplierAmount => 'Amount';

  @override
  String get supplierStillOwed => 'Still owed';

  @override
  String get supplierPaySave => 'Save payment';

  @override
  String get supplierPayTooMuch => 'More than you owe';

  @override
  String get coachSkip => 'Skip';

  @override
  String get coachWelcomeBody =>
      'Try it: record goods, then make your first sale.';

  @override
  String get coachProductsTitle => 'Tap Goods';

  @override
  String get coachProductsBody => 'Record what you bought here.';

  @override
  String get coachAddTitle => 'Tap + Goods';

  @override
  String get coachAddBody => 'Start recording goods here.';

  @override
  String get coachScanTitle => 'Scan any item';

  @override
  String get coachScanBody => 'Try it now on a box in front of you.';

  @override
  String get coachNextTitle => 'Go on to the supplier';

  @override
  String get coachNextBody => 'Then enter the buying and selling prices.';

  @override
  String get coachSellTitle => 'Tap Sell';

  @override
  String get coachSellBody => 'Make the customer invoice here.';

  @override
  String get otpNoSmsTitle => 'No SMS?';

  @override
  String get otpNoSmsBody => 'Message us on WhatsApp for the code.';

  @override
  String get otpNoSmsAction => 'Ask on WhatsApp';

  @override
  String goodsPieces(String count) {
    return '$count pieces';
  }

  @override
  String goodsKilosValue(String kilos) {
    return '$kilos kg';
  }

  @override
  String goodsCartonsValue(String cartons, String pieces) {
    return '$cartons cartons, $pieces pieces';
  }

  @override
  String goodsPieceCost(String price) {
    return 'Piece $price';
  }

  @override
  String otpWhatsappText(String phone) {
    return 'I need a Hisbah code for $phone';
  }

  @override
  String get goodsInvoiceTitle => 'Goods invoice';

  @override
  String get goodsBarcode => 'Barcode';

  @override
  String get goodsBarcodeRequired => 'Enter the barcode';

  @override
  String get goodsSellCarton => 'Carton selling price';

  @override
  String get goodsCartonPriceLow => 'Above the piece price';

  @override
  String get supplierProducts => 'Items';

  @override
  String get supplierInvoices => 'Supplier invoices';

  @override
  String get supplierPayments => 'Payments';

  @override
  String get supplierNoPayments => 'No payments yet';

  @override
  String get supplierTime => 'Time';

  @override
  String get supplierPieces => 'Pieces';

  @override
  String get supplierBy => 'Recorded by';

  @override
  String get supplierFinalPrice => 'Final price';

  @override
  String get supplierPaymentDetail => 'Payment details';

  @override
  String get supplierMethod => 'Method';

  @override
  String get moreWeb => 'Web dashboard';

  @override
  String get moreWebSub => 'Open in the browser';

  @override
  String supplierInvoiceNumber(String number) {
    return 'Invoice $number';
  }

  @override
  String get printAction => 'Print';

  @override
  String get printPrinter => 'Printer';

  @override
  String get printPaper => 'Paper width';

  @override
  String get printPaper58 => '58 mm';

  @override
  String get printPaper80 => '80 mm';

  @override
  String get printNeedsPermission =>
      'Allow Bluetooth so the app can reach the printer.';

  @override
  String get printBluetoothOff =>
      'Bluetooth is off. Turn it on, then press Try again.';

  @override
  String get printNoPrinters =>
      'No paired printer. Pair it in the phone\'s Bluetooth settings, then press Try again.';

  @override
  String get printRetry => 'Try again';

  @override
  String get printNow => 'Print';

  @override
  String get printing => 'Printing…';

  @override
  String get printDone => 'Sent to the printer.';

  @override
  String get printFailed =>
      'Could not print. Check the printer is on and nearby, then try again.';

  @override
  String get printOther => 'Another printer or a PDF';

  @override
  String get docSale => 'Sales invoice';

  @override
  String get docSaleReturn => 'Sales return';

  @override
  String get docPurchase => 'Purchase invoice';

  @override
  String get docPurchaseReturn => 'Purchase return';

  @override
  String get docThanks => 'Thank you';

  @override
  String get docSupplier => 'Supplier';

  @override
  String get docForInvoice => 'For invoice';

  @override
  String get docReturned => 'Returned';

  @override
  String get docToDebt => 'Off the debt';

  @override
  String get docToCredit => 'Back to the customer\'s credit';

  @override
  String get docToBalance => 'Off the supplier balance';

  @override
  String get docRefunded => 'Refund to the customer';

  @override
  String get docRefundFromSupplier => 'Refund from the supplier';

  @override
  String get docDamaged => 'Damaged';

  @override
  String get docOffShelf => 'Off the shelf';

  @override
  String get retHelp => 'Type the quantity going back for each item.';

  @override
  String get retQuantity => 'Quantity returned';

  @override
  String get retDamaged => 'Damaged: does not go back to the warehouse';

  @override
  String get retOffShelf =>
      'Not in the warehouse: a customer returned it damaged';

  @override
  String get retReason => 'Reason';

  @override
  String get retReasonDamaged => 'Damaged';

  @override
  String get retReasonExpired => 'Expired';

  @override
  String get retReasonWrong => 'Wrong item';

  @override
  String get retReasonDispute => 'Dispute';

  @override
  String get retReasonRequired => 'Type the reason.';

  @override
  String get retChooseLine => 'Type a quantity for at least one item.';

  @override
  String get retValue => 'Return value';

  @override
  String get retConfirm => 'Record the return';

  @override
  String get retDoneTitle => 'Return recorded';

  @override
  String get retClose => 'Done';

  @override
  String get retAction => 'Return';

  @override
  String get retToSupplier => 'Return to supplier';

  @override
  String get returnsTitle => 'Returns';

  @override
  String get returnsSub => 'From customers and to suppliers';

  @override
  String get returnsSales => 'From customers';

  @override
  String get returnsPurchases => 'To suppliers';

  @override
  String get returnsEmpty => 'No returns in this period.';

  @override
  String get returnsEmptySalesHow =>
      'To take goods back from a customer, open their invoice in Sales and tap Return.';

  @override
  String get returnsEmptyPurchasesHow =>
      'To send goods back, open the invoice in Purchases and tap Return to supplier.';

  @override
  String get purchasesTitle => 'Purchases';

  @override
  String get purchasesSub => 'Supplier invoices';

  @override
  String get purchasesEmpty => 'No purchases in this period.';

  @override
  String get purchasesAdd => '+ Invoice';

  @override
  String get homePurchasesToday => 'Purchases today';

  @override
  String get homeReturnsToday => 'Returns today';

  @override
  String salesNetOfReturns(String returns, String gross) {
    return 'After $returns in returns, from $gross';
  }

  @override
  String get collectionsAtSale => 'At the sale';

  @override
  String get collectionsRepayments => 'Debt repayments';

  @override
  String get collectionsRefunded => 'Cash refunded';

  @override
  String get collectionsNet => 'Net in the till';

  @override
  String get collectionsEmpty => 'No debt repayments today.';

  @override
  String get debtorsEmpty => 'No open debts.';

  @override
  String get movePurchase => 'Purchase';

  @override
  String get movePurchaseReturn => 'Purchase return';

  @override
  String get moreSectionPurchases => 'Purchases and suppliers';

  @override
  String printTitle(String title, String number) {
    return 'Print $title $number';
  }

  @override
  String docReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String retTitleSale(String id) {
    return 'Return from invoice #$id';
  }

  @override
  String retTitlePurchase(String id) {
    return 'Return from invoice #$id';
  }

  @override
  String retAvailable(String quantity) {
    return 'Can go back: $quantity';
  }

  @override
  String retTooMuch(String max) {
    return 'At most $max';
  }

  @override
  String purchaseReturned(String amount) {
    return 'Returned $amount';
  }

  @override
  String purchasePieces(String quantity) {
    return '$quantity pieces';
  }

  @override
  String purchaseLineReturned(String quantity) {
    return '$quantity returned';
  }

  @override
  String homeOwedSuppliers(String amount) {
    return 'Owed $amount';
  }

  @override
  String homeReturnsCount(int count) {
    return '$count returns';
  }

  @override
  String debtorsOpen(int count) {
    return 'Open debts: $count';
  }

  @override
  String get subtotalWord => 'Subtotal';

  @override
  String get discountWord => 'Discount';

  @override
  String get addDiscount => 'Discount on the invoice';

  @override
  String get removeDiscount => 'No discount';

  @override
  String get discountLabel => 'Discount amount';

  @override
  String get phDiscount => 'e.g. 1';

  @override
  String discountMakeIt(String amount) {
    return 'Make it $amount';
  }

  @override
  String discountHint(String subtotal, String total) {
    return 'Subtotal $subtotal · after discount $total';
  }

  @override
  String get discountErrorInvalid =>
      'Type the discount in digits, like 1 or 0.50.';

  @override
  String get discountErrorTooBig =>
      'The discount must be less than the invoice subtotal.';

  @override
  String get invItem => 'Item';

  @override
  String get invQty => 'Qty';

  @override
  String get invPrice => 'Price';

  @override
  String get invAmount => 'Amount';

  @override
  String get invPayment => 'Payment';

  @override
  String invItemsCount(int count) {
    return 'Items: $count';
  }

  @override
  String get goodsLoose => 'Extra pieces (opened carton)';

  @override
  String get goodsLooseTooMany =>
      'That is a carton or more; add a carton instead.';

  @override
  String goodsCartonsLooseValue(String cartons, String loose, String pieces) {
    return '$cartons cartons + $loose pieces, $pieces pieces';
  }

  @override
  String purchaseCartonsLoose(String cartons, String loose) {
    return '$cartons cartons + $loose pieces';
  }

  @override
  String get goodsLooseFact => 'Extra pieces';

  @override
  String get priceOfPiece => 'Price per piece';

  @override
  String get priceOfPack => 'Price per carton';

  @override
  String get priceOfKg => 'Price per kg';

  @override
  String priceDecrease(String name) {
    return 'Lower the price of $name';
  }

  @override
  String priceIncrease(String name) {
    return 'Raise the price of $name';
  }

  @override
  String priceType(String name) {
    return 'Type the price of $name';
  }

  @override
  String priceEditedNote(String price) {
    return 'Changed price · was $price';
  }

  @override
  String get priceRestore => 'Back to the usual price';

  @override
  String priceBelowCost(String cost) {
    return 'Below the cost price ($cost)';
  }

  @override
  String priceSheetTitle(String name) {
    return 'Price of $name';
  }

  @override
  String priceSheetOriginal(String price) {
    return 'Usual price $price';
  }

  @override
  String priceSheetCost(String cost) {
    return 'cost $cost';
  }

  @override
  String get priceSheetField => 'Price for this sale';

  @override
  String priceSheetNote(String price) {
    return 'This sale only. The product keeps its price of $price in the store room; the new price shows on the invoice.';
  }

  @override
  String priceSheetConfirm(String price) {
    return 'Use $price';
  }

  @override
  String get priceErrorZero => 'The price must be above zero.';

  @override
  String get stockValueTitle => 'Value of the goods in stock';

  @override
  String get stockValueAtCost => 'at cost';

  @override
  String get stockValueAtSelling => 'If all sold at selling prices';

  @override
  String stockValueMissingCost(String count) {
    return 'Products without a cost price: $count, not counted';
  }

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get moreDeleteAccountSub =>
      'Delete your account or close the store for good';

  @override
  String get morePrivacy => 'Privacy policy';

  @override
  String get morePrivacySub => 'How your data is collected and kept';

  @override
  String get deleteAccountStaffBody =>
      'Your name, mobile number and password are removed and you are signed out everywhere. The store\'s records you made (sales, payments) stay, under «Deleted account». This cannot be undone.';

  @override
  String deleteAccountOwnerBody(String store, int days) {
    return 'You own the store «$store». Deleting your account closes the store: every member is signed out now, and the store with all its data (products, customers, sales, debts, suppliers) is deleted after $days days. You can cancel before then on the Hisbah website.';
  }

  @override
  String deleteAccountStoreLabel(String store) {
    return 'Type the store name «$store» to confirm';
  }

  @override
  String get deleteAccountPasswordRequired => 'Enter your password to confirm.';

  @override
  String get deleteAccountStoreRequired => 'Type the store name to confirm.';

  @override
  String get deleteAccountPending =>
      'This phone has sales or payments not sent yet. Send them from «Sync» first, then delete the account.';

  @override
  String get deleteAccountStaffConfirm => 'Delete my account';

  @override
  String get deleteAccountOwnerConfirm => 'Close and delete the store';

  @override
  String get deleteAccountDoneTitle => 'Deletion request received';

  @override
  String get deleteAccountDone =>
      'Your account was deleted and you are signed out.';

  @override
  String deleteAccountScheduled(String date) {
    return 'The store and all its data will be deleted on $date. Everyone was signed out; you can cancel before then on the Hisbah website.';
  }

  @override
  String get deleteAccountAlreadyScheduled =>
      'You already asked to delete this store. You can cancel on the Hisbah website before the date.';

  @override
  String get deleteAccountOk => 'OK';

  @override
  String get cancelReturnAction => 'Cancel return';

  @override
  String cancelReturnTitle(int id) {
    return 'Cancel the return on invoice #$id';
  }

  @override
  String get cancelReturnEffectsTitle => 'What cancelling does:';

  @override
  String get cancelSaleReturnStock =>
      'The returned items leave the stock again.';

  @override
  String cancelSaleReturnDebt(String amount, String name) {
    return '$amount goes back on $name\'s debt.';
  }

  @override
  String cancelSaleReturnCredit(String amount, String name) {
    return '$amount comes back out of $name\'s credit, or onto their debt if the credit is short.';
  }

  @override
  String cancelSaleReturnRefund(String amount) {
    return '$amount was refunded in cash: collect it back.';
  }

  @override
  String get cancelPurchaseReturnStock => 'The items come back into stock.';

  @override
  String cancelPurchaseReturnBalance(String amount, String name) {
    return '$amount goes back on $name\'s balance.';
  }

  @override
  String cancelPurchaseReturnRefund(String amount) {
    return 'The supplier refunded $amount: give it back.';
  }

  @override
  String get cancelReturnKept =>
      'The return stays in the records, marked cancelled with the reason.';

  @override
  String get cancelReasonLabel => 'Reason for cancelling';

  @override
  String get cancelReasonRequired =>
      'Write the reason. It is kept in the audit log.';

  @override
  String get cancelForbidden => 'Only the owner or a manager can cancel.';

  @override
  String get cancelNetwork =>
      'No connection: nothing was cancelled. Try again.';

  @override
  String get cancelDone => 'Return cancelled.';

  @override
  String get returnVoidedBadge => 'Cancelled';

  @override
  String returnVoidedNote(String reason) {
    return 'This return was cancelled: $reason';
  }

  @override
  String get productDelete => 'Delete product';

  @override
  String productDeleteTitle(String name) {
    return 'Delete «$name» for good?';
  }

  @override
  String get productDeleteBody =>
      'This product was never sold, bought or adjusted, so it is removed as if never added. This can\'t be undone. To only hide it, stop it instead.';

  @override
  String get productDeleted => 'Product deleted.';

  @override
  String get moveReturnVoid => 'Return cancelled';

  @override
  String get movePurchaseVoid => 'Supplier invoice voided';

  @override
  String get movePurchaseReturnVoid => 'Supplier return cancelled';

  @override
  String get moveAdjustmentReversal => 'Adjustment taken back';

  @override
  String stockOutTitle(String name) {
    return '$name is out of stock';
  }

  @override
  String stockOutLeft(String quantity) {
    return 'Only $quantity left — no selling past the stock.';
  }

  @override
  String get stockOutEmpty =>
      'No selling below zero. If some is on the shelf, count it now and carry on.';

  @override
  String get stockOutEmployee =>
      'No selling below zero. Ask the owner or a manager to count it.';

  @override
  String get stockCountAction => 'Count';

  @override
  String get quickAddTitle => 'New item — add it and sell';

  @override
  String get quickAddBody =>
      'This barcode is not in the store yet. Type its name, price and how many are on the shelf: it goes into the stock and onto this sale at once.';

  @override
  String get quickAddShelf => 'On the shelf';

  @override
  String get quickAddShelfInvalid => 'Type a quantity above zero to sell it';

  @override
  String get quickAddSave => 'Add and sell';

  @override
  String quickAddDone(String name) {
    return '$name added to the stock and the sale';
  }

  @override
  String get holdCart => 'Hold';

  @override
  String get holdTitle => 'Hold this customer’s cart';

  @override
  String get holdBody =>
      'It stays on this phone until you come back to it, even if the app closes. Nothing is sold or taken from stock before payment.';

  @override
  String get holdLabel => 'Customer name or a note';

  @override
  String get holdLabelHint => 'e.g. Abu Ahmad';

  @override
  String get holdConfirm => 'Hold and serve the next';

  @override
  String holdDone(String label) {
    return '$label’s cart is on hold';
  }

  @override
  String get heldTitle => 'Held carts';

  @override
  String heldUnnamed(int count) {
    return 'Customer $count';
  }

  @override
  String get heldSwapTitle => 'The current customer’s cart is open';

  @override
  String heldSwapBody(String label) {
    return 'The open cart goes on hold and $label’s cart opens to finish.';
  }

  @override
  String get heldSwapConfirm => 'Hold current and open';

  @override
  String heldOpened(String label) {
    return '$label’s cart is open';
  }

  @override
  String get heldDiscard => 'Delete';

  @override
  String heldDiscardTitle(String label) {
    return 'Delete $label’s held cart?';
  }

  @override
  String get heldDiscardBody =>
      'Nothing was sold from it, so no stock or debt changes.';

  @override
  String get heldStockChanged =>
      'Stock changed since the hold — check the marked lines before payment.';

  @override
  String transfersPending(int count) {
    return 'Awaiting transfer · $count';
  }

  @override
  String get homeHideAmounts => 'Hide amounts';

  @override
  String get homeShowAmounts => 'Show amounts';

  @override
  String get salesThisWeek => 'This week';

  @override
  String get salesThisMonth => 'This month';

  @override
  String get salesTotalTitle => 'Total sales';

  @override
  String get salesTotalCash => 'Total cash sales';

  @override
  String get salesTotalCredit => 'Total credit sales';

  @override
  String get salesTotalAllTime => 'Pick a period to see its total';

  @override
  String get salesTotalNote => 'Voided sales left out';

  @override
  String get rxLabel => 'Receiving account';

  @override
  String get rxPick => 'Pick the account the transfer reached';

  @override
  String rxTitle(String provider) {
    return '$provider account';
  }

  @override
  String get rxAdd => 'Add a new account';

  @override
  String get rxName => 'Account name';

  @override
  String get rxNameHint => 'e.g. Shop wallet';

  @override
  String get rxIdentifier => 'Account or phone number';

  @override
  String get rxIdentifierHint => 'The number the customer sends to';

  @override
  String get rxSave => 'Save and use it';

  @override
  String get rxRequired =>
      'Choose the account the money was sent to before completing the sale.';

  @override
  String rxEmpty(String provider) {
    return 'No $provider account yet. Add it here once and it stays for next time.';
  }

  @override
  String rxEmptyEmployee(String provider) {
    return 'No $provider account yet. Ask the owner or a manager to add it.';
  }

  @override
  String get rxManage => 'Edit or archive accounts';

  @override
  String get rxLoadError =>
      'Could not load the accounts. Check the connection and try again.';

  @override
  String get rxSaveError => 'Could not save the account. Try again.';

  @override
  String get homeNetProfit => 'Today\'s net profit';

  @override
  String get homeNetProfitNote => 'After costs and obligations';

  @override
  String get homeNetLossNote => 'A loss after costs and obligations';

  @override
  String get profitTitle => 'Today\'s net profit';

  @override
  String get profitIntro =>
      'What the shop earned today, apart from the money in stock and the fixed costs.';

  @override
  String get profitSales => 'Profit on sales';

  @override
  String get profitSalesHint => 'Selling price minus cost, for each item sold';

  @override
  String get profitDiscounts => 'Discounts';

  @override
  String get profitReturns => 'Profit on returns';

  @override
  String get profitObligations => 'Today\'s share of obligations';

  @override
  String get profitNet => 'Net';

  @override
  String profitUncosted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items sold today have no cost price, so they are left out.',
      one: 'One item sold today has no cost price, so it is left out.',
    );
    return '$_temp0';
  }

  @override
  String get profitUncostedHint =>
      'Add the cost price on the product\'s page to count it.';

  @override
  String get profitManageObligations => 'Obligations';

  @override
  String get profitNoObligations =>
      'No obligations yet, such as rent, electricity and salaries.';

  @override
  String get obTitle => 'Obligations';

  @override
  String get obMoreSub => 'Rent, electricity, salaries and other fixed costs';

  @override
  String get obIntro => 'Each day\'s share comes off the net profit on Home.';

  @override
  String get obEmptyTitle => 'No obligations yet';

  @override
  String get obEmptyBody =>
      'Add the shop’s fixed costs, such as rent, electricity and salaries.';

  @override
  String get obAdd => 'Add obligation';

  @override
  String get obEdit => 'Edit obligation';

  @override
  String get obName => 'Name';

  @override
  String get obNameHint => 'e.g. Shop rent';

  @override
  String get obAmount => 'Amount';

  @override
  String get obFrequency => 'How often it is paid';

  @override
  String get obDaily => 'Daily';

  @override
  String get obWeekly => 'Weekly';

  @override
  String get obMonthly => 'Monthly';

  @override
  String get obYearly => 'Yearly';

  @override
  String obPerDay(String amount) {
    return '$amount a day';
  }

  @override
  String get obDailyTotal => 'Taken off each day’s profit';

  @override
  String get obPaused => 'Paused';

  @override
  String get obActive => 'Counted in the profit';

  @override
  String get obDelete => 'Delete obligation';

  @override
  String obDeleteBody(String name) {
    return 'Delete “$name”? It will no longer come off the profit.';
  }

  @override
  String get obDeleteAction => 'Delete';

  @override
  String get obSave => 'Save obligation';

  @override
  String get obSaved => 'Obligation saved';

  @override
  String get obDeleted => 'Obligation deleted';

  @override
  String get obNameRequired => 'Enter a name.';

  @override
  String get obAmountInvalid => 'Enter an amount above zero.';

  @override
  String get obLoadError =>
      'Could not load the obligations. Check the connection and try again.';

  @override
  String get obSaveError => 'Could not save the obligation. Try again.';

  @override
  String get payAccount => 'Account the transfer arrived on';

  @override
  String get payAccountPick => 'Choose the account (optional)';

  @override
  String get payAccountChange => 'Change';

  @override
  String get payAccountRequired => 'Choose the account (required)';

  @override
  String get payAccountMissing =>
      'Choose the account the transfer arrived on before confirming.';

  @override
  String get homeByAccount => 'Money in by account';

  @override
  String homeByAccountNote(String sales, String debts) {
    return 'Sales $sales · debts $debts';
  }

  @override
  String get homeByAccountNone => 'Nothing collected yet today.';

  @override
  String get homeAccountUnknown => 'No account named';

  @override
  String get noticeChannelName => 'Store alerts';

  @override
  String get noticeChannelDescription =>
      'Morning summary, debts, suppliers and stock';

  @override
  String get noticeMorningTitle => 'Morning summary';

  @override
  String noticeMorningDebts(String total, int count) {
    return 'Customer debts: $total · customers: $count';
  }

  @override
  String noticeMorningDebtsChange(String change) {
    return 'Debts changed yesterday: $change';
  }

  @override
  String noticeMorningSales(String total, int count) {
    return 'Yesterday\'s sales: $total · invoices: $count';
  }

  @override
  String noticeMorningSuppliers(String amount) {
    return 'You owe suppliers: $amount';
  }

  @override
  String get noticeDebtsTitle => 'Debts due';

  @override
  String noticeDebtsDueToday(int count, String amount) {
    return 'Due today: $count · $amount';
  }

  @override
  String noticeDebtsOverdue(int customers, String amount) {
    return 'Overdue customers: $customers · $amount';
  }

  @override
  String get noticeSuppliersTitle => 'Unpaid supplier invoices';

  @override
  String noticeSupplierLine(String name, String amount, int days) {
    return '$name: $amount · $days days';
  }

  @override
  String noticeSuppliersMore(int count) {
    return 'and $count more suppliers';
  }

  @override
  String get noticeLowStockTitle => 'Stock running low';

  @override
  String noticeLowStockNew(int count) {
    return 'Products now under their minimum: $count';
  }

  @override
  String noticeLowStockTotals(int low, int out) {
    return 'Under minimum: $low · out of stock: $out';
  }

  @override
  String get noticeSubscriptionTitle => 'Subscription ending soon';

  @override
  String noticeSubscriptionBody(int days) {
    return 'Days left in the store\'s subscription: $days. Renew it to keep the store running.';
  }

  @override
  String get noticeUnsyncedTitle => 'Sales not sent yet';

  @override
  String noticeUnsyncedBody(int count, int hours) {
    return 'Operations kept on this phone: $count, the oldest $hours hours ago. Open the app while online to send them.';
  }

  @override
  String get noticeHeldTitle => 'Held carts';

  @override
  String noticeHeldBody(int count) {
    return 'Carts still held at the till: $count. Finish or remove them before closing.';
  }

  @override
  String get noticeEveningTitle => 'Today\'s summary';

  @override
  String noticeEveningSales(String total, int count) {
    return 'Today\'s sales: $total · invoices: $count';
  }

  @override
  String noticeEveningProfit(String amount) {
    return 'Net profit: $amount';
  }

  @override
  String noticeEveningCollected(String amount) {
    return 'Collected today: $amount';
  }

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get alertsDebtsTotal => 'Customer debts';

  @override
  String get alertsOwedSuppliers => 'Owed to suppliers';

  @override
  String get alertsSuppliersSection => 'Suppliers waiting to be paid';

  @override
  String alertsSupplierSince(int days) {
    return 'Oldest invoice $days days ago';
  }

  @override
  String get alertsNeedsAttention => 'Needs your attention';

  @override
  String alertsOutOfStock(int count) {
    return 'Out of stock: $count';
  }

  @override
  String alertsSubscription(int days) {
    return 'Days left in the subscription: $days';
  }

  @override
  String alertsUnsynced(int count) {
    return 'Not sent yet: $count';
  }

  @override
  String alertsHeld(int count) {
    return 'Held carts: $count';
  }

  @override
  String get alertsLoadError => 'Could not load the alerts.';

  @override
  String get alertsPermissionOff =>
      'Notifications are off on this phone, so alerts will not reach you.';

  @override
  String get alertsPermissionAllow => 'Allow notifications';

  @override
  String get noticeSettingsTitle => 'Notification settings';

  @override
  String get noticeSettingsMorning => 'Morning';

  @override
  String get noticeSettingsEvening => 'Evening';

  @override
  String get noticeSettingsAnytime => 'Any time';

  @override
  String get noticeSettingsTime => 'Time';

  @override
  String get noticeSettingsNote =>
      'Notices arrive even with the app closed. Battery saving may delay them on some phones; they arrive when the app is opened.';

  @override
  String get noticeKindMorning => 'Morning summary';

  @override
  String get noticeKindMorningSub =>
      'Customer debts, yesterday\'s sales and what you owe suppliers';

  @override
  String get noticeKindDebtsDue => 'Debts due and overdue';

  @override
  String get noticeKindDebtsDueSub => 'Customers due today and overdue';

  @override
  String get noticeKindSuppliers => 'Supplier invoices';

  @override
  String get noticeKindSuppliersSub =>
      'Each supplier unpaid for a week, once a week';

  @override
  String get noticeKindLowStock => 'Stock running low';

  @override
  String get noticeKindLowStockSub => 'When a product goes under its minimum';

  @override
  String get noticeKindSubscription => 'Subscription ending';

  @override
  String get noticeKindSubscriptionSub => 'In the last days before it ends';

  @override
  String get noticeKindUnsynced => 'Unsent sales';

  @override
  String get noticeKindUnsyncedSub => 'When kept on the phone for over 3 hours';

  @override
  String get noticeKindHeldCarts => 'Held carts';

  @override
  String get noticeKindHeldCartsSub =>
      'When carts are still held in the evening';

  @override
  String get noticeKindEvening => 'End of day summary';

  @override
  String get noticeKindEveningSub =>
      'Today\'s sales, net profit and money taken';

  @override
  String get moreNotifications => 'Notifications';

  @override
  String get moreNotificationsSub => 'Morning summary, debts, suppliers, stock';

  @override
  String get guideHubIntro =>
      'Pick a chapter. Each takes a minute or two and lights up the real button to press.';

  @override
  String get guideChapterDone => 'Done';

  @override
  String guideChapterSteps(int count) {
    return '$count steps';
  }

  @override
  String guideNextChapter(String title) {
    return 'Next chapter: $title';
  }

  @override
  String get guideBackToHub => 'Back to the guide';

  @override
  String guideChapterDoneTitle(String title) {
    return 'You finished “$title”';
  }

  @override
  String get guideAllDone =>
      'All chapters done. Open them again from More → User guide.';

  @override
  String get guideEnd => 'End the guide';

  @override
  String get guideNotHere =>
      'This button is not on the screen right now. Continue with Next.';

  @override
  String get guideCardTitleGuest => 'Welcome to the sample shop';

  @override
  String get guideCardBodyGuest =>
      'Everything here is sample data: a month of products, customers and invoices. Open the guide to learn the app step by step.';

  @override
  String get moreGuideSubAll => 'Short chapters on everything in the app';

  @override
  String get guideWelcomeBodyNew =>
      'Start with the first thing a shop does: record the goods you have, then sell. Everything you do here is real and saved in your store.';

  @override
  String get gHomeTitle => 'Home and today’s numbers';

  @override
  String get gHomeSub => 'Sales, net profit, debts and money received';

  @override
  String get gHomeDone =>
      'Every number on Home opens its details when you tap it.';

  @override
  String get gSellTitle => 'Selling';

  @override
  String get gSellSub =>
      'Scan, search, hold a sale, and take cash, transfer or credit';

  @override
  String get gSellDone =>
      'A sale is saved even offline and is sent when the connection is back.';

  @override
  String get gCustTitle => 'Customers and debts';

  @override
  String get gCustSub => 'New customer, statement and repayments';

  @override
  String get gCustDone =>
      'Customers with overdue debts show up in the morning notification.';

  @override
  String get gGoodsTitle => 'Goods and supplier invoices';

  @override
  String get gGoodsSub =>
      'Receiving goods, the supplier invoice and paying suppliers';

  @override
  String get gGoodsDone =>
      'Each delivery becomes a supplier invoice under Purchases, where you return damaged goods or void a mistake.';

  @override
  String get gStockTitle => 'Stock and prices';

  @override
  String get gStockSub => 'Stock value, prices and each product’s movements';

  @override
  String get gStockDone =>
      'Products running low are under More → Low stock, and in the notifications.';

  @override
  String get gInvTitle => 'Invoices and returns';

  @override
  String get gInvSub => 'Sales history, printing, returns and voiding';

  @override
  String get gInvDone =>
      'Voiding puts the goods back and cancels the debt; the invoice stays, marked voided.';

  @override
  String get gSetTitle => 'Costs and settings';

  @override
  String get gSetSub => 'Running costs, shop details, staff and notifications';

  @override
  String get gSetDone =>
      'You now know the whole app. Questions? More → Support.';

  @override
  String get gHomeTabT => 'Tap “Home”';

  @override
  String get gHomeTabB => 'Your shop’s day at a glance.';

  @override
  String get gHomeTodayT => 'Today’s sales';

  @override
  String get gHomeTodayB =>
      'Everything sold today, cash and credit. The eye hides the numbers.';

  @override
  String get gHomeProfitT => 'Today’s net profit';

  @override
  String get gHomeProfitB =>
      'Profit past cost, minus discounts, returns and today’s share of rent and power.';

  @override
  String get gHomeDebtT => 'Outstanding debts';

  @override
  String get gHomeDebtB => 'What customers owe. Tap to see who owes what.';

  @override
  String get gHomeMoneyT => 'Money received';

  @override
  String get gHomeMoneyB =>
      'Cash in hand, and what arrived on each transfer account.';

  @override
  String get gHomeBellT => 'The bell';

  @override
  String get gHomeBellB =>
      'Shop alerts: overdue debts, suppliers to pay, products running low.';

  @override
  String get gSellTabT => 'Tap “Sell”';

  @override
  String get gSellTabB => 'This is where you make a sale.';

  @override
  String get gSellScanT => 'Scan the barcode';

  @override
  String get gSellScanB =>
      'Each product you scan joins the sale. Scan it again to add one more.';

  @override
  String get gSellSearchT => 'Or search by name';

  @override
  String get gSellSearchB =>
      'For products without a barcode, or sold by weight.';

  @override
  String get gSellPayT => 'Pay';

  @override
  String get gSellPayB =>
      'Cash, a transfer to one of your accounts, or credit on a customer. Discounts too.';

  @override
  String get gSellHoldT => 'Hold a sale';

  @override
  String get gSellHoldB =>
      'Customer forgot something? Tap “Hold”, serve the next one, and come back to it.';

  @override
  String get gCustTabT => 'Tap “Customers”';

  @override
  String get gCustTabB => 'Your customers and their debts.';

  @override
  String get gCustAddT => 'New customer';

  @override
  String get gCustAddB =>
      'Name and mobile, and a credit limit if you want one.';

  @override
  String get gCustListT => 'Find a customer';

  @override
  String get gCustListB =>
      'Each one shows what they owe. Tap for their statement.';

  @override
  String get gCustPayT => 'Repayments';

  @override
  String get gCustPayB =>
      'On the customer’s page tap “Pay”: cash or transfer; the oldest debt is paid first.';

  @override
  String get gGoodsMoreT => 'Tap “More”';

  @override
  String get gGoodsMoreB => 'Suppliers and purchases live here.';

  @override
  String get gGoodsSuppliersT => 'Suppliers';

  @override
  String get gGoodsSuppliersB =>
      'What you owe each supplier. Open one to see invoices and pay.';

  @override
  String get gGoodsPurchasesT => 'Purchases';

  @override
  String get gGoodsPurchasesB =>
      'Every supplier invoice; return damaged goods from here.';

  @override
  String get gGoodsTabT => 'Tap “Stock”';

  @override
  String get gGoodsTabB => 'Record goods you received from here.';

  @override
  String get gGoodsAddT => 'Tap “+ Goods”';

  @override
  String get gGoodsAddB => 'A delivery starts here.';

  @override
  String get gGoodsScanT => 'Scan each product';

  @override
  String get gGoodsScanB =>
      'Known products fill their name. You enter cartons, pieces, cost and price.';

  @override
  String get gGoodsNextT => 'On to the supplier';

  @override
  String get gGoodsNextB =>
      'Pick the supplier and what you paid; the rest is owed to them.';

  @override
  String get gStockTabT => 'Tap “Stock”';

  @override
  String get gStockTabB => 'All your products.';

  @override
  String get gStockValueT => 'Stock value';

  @override
  String get gStockValueB =>
      'Your goods at cost, and what they bring if all sold.';

  @override
  String get gStockListT => 'Find a product';

  @override
  String get gStockListB =>
      'Tap a product to change its price and see every movement.';

  @override
  String get gInvMoreT => 'Tap “More”';

  @override
  String get gInvMoreB => 'Sales history and returns live here.';

  @override
  String get gInvReturnsT => 'Returns';

  @override
  String get gInvReturnsB =>
      'What customers returned and what you sent back to suppliers.';

  @override
  String get gInvSalesT => 'Tap “Sales”';

  @override
  String get gInvSalesB => 'All your invoices, day by day.';

  @override
  String get gInvDetailT => 'Open any invoice';

  @override
  String get gInvDetailB =>
      'Print it, return a product, or void it if it was a mistake.';

  @override
  String get gSetMoreT => 'Tap “More”';

  @override
  String get gSetMoreB => 'Your shop’s settings.';

  @override
  String get gSetObT => 'Running costs';

  @override
  String get gSetObB =>
      'Rent, power, salaries. Each day’s share comes off net profit.';

  @override
  String get gSetStoreT => 'Shop details';

  @override
  String get gSetStoreB => 'Name, phone and address, printed on receipts.';

  @override
  String get gSetStaffT => 'Staff';

  @override
  String get gSetStaffB => 'Add an employee who sells from their phone.';

  @override
  String get gSetNoticeT => 'Notifications';

  @override
  String get gSetNoticeB =>
      'Morning and evening summaries, debt, supplier and stock alerts.';

  @override
  String get gSetGuideT => 'User guide';

  @override
  String get gSetGuideB => 'Come back to these chapters any time.';

  @override
  String get guestTry => 'Try the app in a sample shop';

  @override
  String get guestTryNote =>
      'Products, customers and invoices ready. No sign-up.';

  @override
  String get guestPreparing => 'Preparing the sample shop…';

  @override
  String get guestOr => 'or';

  @override
  String get guestBanner => 'Sample shop: the numbers are not real';

  @override
  String get guestCreate => 'Create my store';

  @override
  String get guestLeaveTitle => 'Ready for your real shop?';

  @override
  String get guestLeaveBody =>
      'The sample shop and all its data are deleted, and you register your store fresh and empty. Scanned barcodes fill product names for you.';

  @override
  String get guestLeaveConfirm => 'Delete the sample and create my store';

  @override
  String get guestLeaveStay => 'Keep trying';

  @override
  String get guestExit => 'End the trial';

  @override
  String get guestExitTitle => 'Leave the trial?';

  @override
  String get guestExitBody =>
      'The sample shop is deleted and you return to sign-in.';

  @override
  String get guestProfile => 'Guest · sample shop';

  @override
  String get guestDaysLeft => 'The sample shop deletes itself after 3 days.';

  @override
  String get cntMoreTitle => 'Shop count';

  @override
  String get cntMoreSub =>
      'After a break or now and then: count the shelves, fix the stock';

  @override
  String get cntTitle => 'Back after a break';

  @override
  String get cntIntroTitle => 'Back after a break?';

  @override
  String get cntIntroBody =>
      'If you sold for a while without the app, its stock no longer matches your shelves. Put it right in four steps; the shop keeps selling while you count.';

  @override
  String cntIdle(int days, String date) {
    return 'Your last sale in the app was $days days ago ($date).';
  }

  @override
  String get cntStart => 'Start';

  @override
  String get cntStartRoutine => 'Just a routine count';

  @override
  String get cntStep1 => 'Goods you received';

  @override
  String get cntStep1Body =>
      'Enter the paper supplier invoices that arrived during the break. Do it before counting so nothing is counted twice.';

  @override
  String get cntStep1Action => 'Record goods received';

  @override
  String get cntGoodsFirst =>
      'Did you record the goods that arrived during the break? If not, do it before counting, or they are counted twice: once on the shelf, once by the invoice.';

  @override
  String get cntGoodsNone => 'Nothing arrived, start counting';

  @override
  String get cntStep2 => 'Count the shelves';

  @override
  String get cntStep2Body =>
      'Enter what is on the shelf for each product; the app works out the difference. Products you skip stay as they are.';

  @override
  String get cntStep2Start => 'Start counting';

  @override
  String get cntStep2Action => 'Continue counting';

  @override
  String get cntStep3 => 'Debts from the notebook';

  @override
  String get cntStep3Body =>
      'Someone took goods on credit during the break? Add it as an earlier debt on their page. Someone paid? Record the payment.';

  @override
  String get cntStep3Action => 'Open customers';

  @override
  String get cntStep4 => 'Close the count';

  @override
  String get cntStep4Body =>
      'Review the shortage and choose: sold during the break, or lost.';

  @override
  String get cntStep4Action => 'Review and close';

  @override
  String get cntMarkDone => 'Done';

  @override
  String get cntStepDone => 'Done';

  @override
  String get cntUndo => 'Undo';

  @override
  String cntProgress(int counted, int total) {
    return '$counted of $total counted';
  }

  @override
  String get cntShort => 'Short';

  @override
  String get cntOver => 'Extra';

  @override
  String get cntFilterPending => 'Not yet';

  @override
  String get cntFilterCounted => 'Counted';

  @override
  String get cntFilterDiff => 'Changed';

  @override
  String get cntSearch => 'Search by name or barcode';

  @override
  String get cntScan => 'Scan a barcode';

  @override
  String cntInApp(String stock) {
    return 'In the app: $stock';
  }

  @override
  String cntRowCounted(String counted, String before) {
    return 'Counted $counted · was $before';
  }

  @override
  String cntRowShort(String quantity) {
    return '$quantity short';
  }

  @override
  String cntRowOver(String quantity) {
    return '$quantity extra';
  }

  @override
  String get cntRowSame => 'Matches';

  @override
  String get cntEmptyPending => 'Every product is counted.';

  @override
  String get cntEmptyCounted => 'Nothing counted yet.';

  @override
  String get cntEmptyDiff => 'No differences so far.';

  @override
  String get cntEmptySearch => 'No product with that name or barcode.';

  @override
  String cntSheetSub(String stock) {
    return 'In the app now: $stock';
  }

  @override
  String cntShelfLabel(String unit) {
    return 'On the shelf ($unit)';
  }

  @override
  String get cntCartons => 'Full cartons';

  @override
  String get cntLoose => 'Loose pieces';

  @override
  String cntCartonHint(int size) {
    return '$size pieces a carton';
  }

  @override
  String cntPreviewShort(String quantity, String value) {
    return '$quantity short · $value';
  }

  @override
  String cntPreviewOver(String quantity, String value) {
    return '$quantity extra · $value';
  }

  @override
  String get cntPreviewSame => 'Matches the app';

  @override
  String get cntSave => 'Save count';

  @override
  String cntSaved(String name) {
    return '$name counted';
  }

  @override
  String get cntClosed => 'This count is closed.';

  @override
  String get cntShortValue => 'Shortage at selling price';

  @override
  String cntShortCost(String cost) {
    return 'Cost $cost';
  }

  @override
  String get cntOverValue => 'Extra at selling price';

  @override
  String cntUncounted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products were not counted and stay as they are.',
      one: 'One product was not counted and stays as it is.',
    );
    return '$_temp0';
  }

  @override
  String get cntNoDiff =>
      'No shortage and nothing extra: the stock matches the shelves.';

  @override
  String get cntHowTitle => 'What happened to the shortage?';

  @override
  String get cntHowSales => 'Sold during the break';

  @override
  String get cntHowLoss => 'Lost (damaged or missing)';

  @override
  String cntHowSalesBody(String date) {
    return 'One cash invoice dated $date at today\'s selling prices, counted in sales and profit.';
  }

  @override
  String get cntHowLossBody =>
      'No sale is recorded; the shortage stays a stock correction.';

  @override
  String get cntLinesHint =>
      'Tap a product that was damaged or missing rather than sold.';

  @override
  String get cntLineSold => 'Sold';

  @override
  String get cntLineLost => 'Lost';

  @override
  String cntToBook(String value) {
    return 'An invoice of $value will be recorded';
  }

  @override
  String get cntCloseAction => 'Close the count';

  @override
  String get cntConfirmTitle => 'Close the count?';

  @override
  String get cntConfirmBody =>
      'Once closed it cannot be changed. To fix a product later, correct it from the product\'s page.';

  @override
  String get cntDoneTitle => 'Count closed';

  @override
  String cntDoneSales(int id, String value) {
    return 'Invoice #$id of $value records the sales of the break, and the stock matches the shelves.';
  }

  @override
  String get cntDoneLoss => 'The stock matches the shelves.';

  @override
  String get cntOpenInvoice => 'View the invoice';

  @override
  String get cntFinish => 'OK';

  @override
  String get cntOverTitle => 'More than recorded';

  @override
  String get cntOverHelp =>
      'Usually goods that arrived without being recorded. Only the stock goes up.';

  @override
  String get cntHomeOpen => 'You have an open count';

  @override
  String cntHomeIdle(int days) {
    return 'No sale recorded for $days days';
  }

  @override
  String get cntHomeIdleSub =>
      'Back? Put the stock and debts of the break in order.';

  @override
  String get accTitle => 'Accounts';

  @override
  String get accAll => 'All accounts';

  @override
  String get accBalance => 'Balance';

  @override
  String get accBalanceNow => 'Balance now';

  @override
  String get accIn => 'In';

  @override
  String get accOut => 'Out';

  @override
  String get accToday => 'Today';

  @override
  String get accWeek => 'Week';

  @override
  String get accMonth => 'Month';

  @override
  String get accEmpty =>
      'No transfer accounts yet. Add them from More → Receiving accounts.';

  @override
  String get accNoMovements => 'Nothing moved on this account in this period.';

  @override
  String accSale(int id) {
    return 'Sale · invoice #$id';
  }

  @override
  String get accRepayment => 'Debt repayment';

  @override
  String get accSupplierPayment => 'Supplier payment';

  @override
  String accOpening(String amount) {
    return 'Starting balance $amount';
  }

  @override
  String get accHint =>
      'Balance = starting balance + sales and repayments in − supplier payments out.';

  @override
  String get accPickOut => 'Pick the account the payment left';

  @override
  String get payFromAccount => 'Paid from account';

  @override
  String get payFromAccountPick => 'Pick the account';

  @override
  String get payFromAccountMissing => 'Pick the account the payment left.';

  @override
  String get payAccountAfter => 'Account balance after';

  @override
  String get payAccountShort =>
      'The payment is more than the account balance in the app. Check the account.';

  @override
  String get supplierAccount => 'Account';

  @override
  String get flavourChoiceTitle => 'New barcode';

  @override
  String get flavourChoiceNew => 'A new product';

  @override
  String get flavourChoiceNewBody => 'Receive goods: name, price and quantity';

  @override
  String get flavourChoiceAttach => 'Another flavour of a product you have';

  @override
  String get flavourChoiceAttachBody =>
      'Rings up with the same name, price and stock';

  @override
  String get flavourPickTitle => 'Which product is this barcode a flavour of?';

  @override
  String flavourAttached(String name) {
    return 'This barcode now rings up «$name»';
  }

  @override
  String get flavourNeedsInternet =>
      'Linking a barcode needs the internet. Try again when you are back online.';

  @override
  String get flavourFailed => 'The barcode was not linked. Please try again.';

  @override
  String get barcodesTitle => 'Flavours sold as this product';

  @override
  String get barcodesEmpty =>
      'If this product comes in flavours with their own barcodes, add them here: they all ring up as this product.';

  @override
  String get barcodesAdd => 'Add a flavour by camera';

  @override
  String get barcodesRemove => 'Remove barcode';

  @override
  String barcodesRemoveTitle(String code) {
    return 'Remove barcode $code?';
  }

  @override
  String get barcodesRemoveBody =>
      'This barcode will no longer ring up this product. Past sales and invoices stay as they are.';

  @override
  String get goodsAttachFlavour => 'Another flavour of a product you have?';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeStart => 'Get started';

  @override
  String welcomeProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get welcome1Title => 'Faster selling at the till';

  @override
  String get welcome1Body =>
      'Scan the barcode with the phone camera and the invoice is ready in seconds: cash, app payment or on credit.';

  @override
  String get welcome2Title => 'Your debt book on your phone';

  @override
  String get welcome2Body =>
      'Every customer and what they owe, who is overdue, and a statement sent by text.';

  @override
  String get welcome3Title => 'Your stock in sight';

  @override
  String get welcome3Body =>
      'Goods that came in, what is running low, and the stock value at cost.';

  @override
  String get welcome4Title => 'Keeps going when the internet drops';

  @override
  String get welcome4Body =>
      'Keep selling while the connection is down; Hisbah syncs everything when it is back.';

  @override
  String get guidePrevious => 'Back';

  @override
  String get guideEndShort => 'Finish';

  @override
  String get bizTitle => 'Type of shop';

  @override
  String get bizHint =>
      'We set the app up for your trade. You can change it later in the store settings.';

  @override
  String get bizGrocery => 'Grocery & supermarket';

  @override
  String get bizPharmacy => 'Pharmacy';

  @override
  String get bizClothing => 'Clothes & shoes';

  @override
  String get bizCosmetics => 'Perfume & cosmetics';

  @override
  String get bizElectronics => 'Phones & electronics';

  @override
  String get bizStationery => 'Books & stationery';

  @override
  String get bizProduce => 'Fruit & vegetables';

  @override
  String get bizOther => 'Other';

  @override
  String get bizPharmacyNote => 'Expiry dates & active ingredient';

  @override
  String get bizClothingNote => 'Sizes & colours';

  @override
  String get bizCosmeticsNote => 'Expiry dates';

  @override
  String bizSaved(String type) {
    return 'Shop type is now: $type';
  }

  @override
  String get prodGenericName => 'Active ingredient';

  @override
  String get prodGenericHint => 'e.g. paracetamol';

  @override
  String get prodSize => 'Size';

  @override
  String get prodColor => 'Colour';

  @override
  String get varTitle => 'Sizes & colours';

  @override
  String get varAdd => 'Add sizes & colours';

  @override
  String get varSizes => 'Sizes';

  @override
  String get varColors => 'Colours';

  @override
  String get varCustomHint => 'Not in the list? Type it here';

  @override
  String get varAddChip => 'Add';

  @override
  String varCreate(int count) {
    return 'Create items ($count)';
  }

  @override
  String get varEmpty => 'This item has no sizes or colours yet.';

  @override
  String get varNote =>
      'Each size and colour becomes its own item with its own barcode and stock. New ones start at zero stock and the same price.';

  @override
  String get varNeedOne => 'Pick at least one size or colour';

  @override
  String get varDone => 'Sizes and colours are ready';

  @override
  String varPieces(String count) {
    return '$count pcs';
  }

  @override
  String get expTitle => 'Expiry dates';

  @override
  String get expAdd => 'Add an expiry date';

  @override
  String get expDate => 'Expiry date';

  @override
  String get expPickDate => 'Pick the date';

  @override
  String get expQuantity => 'Quantity with this date';

  @override
  String get expEmpty => 'No expiry dates recorded for this item.';

  @override
  String expLeft(String left, String total) {
    return '$left of $total left';
  }

  @override
  String expDaysLeft(int days) {
    return 'in $days days';
  }

  @override
  String get expExpired => 'Expired';

  @override
  String get expToday => 'Expires today';

  @override
  String get expSaved => 'Expiry date saved';

  @override
  String get expRemoveTitle => 'Remove this expiry date?';

  @override
  String get expListTitle => 'Expiring soon';

  @override
  String expListEmpty(int days) {
    return 'Nothing expires within $days days.';
  }

  @override
  String expWithin(int days) {
    return 'Within $days days';
  }

  @override
  String get expNote => 'Sales count from the earliest expiry first.';

  @override
  String get goodsExpiry => 'Expiry date (optional)';

  @override
  String get asTitle => 'Smart assistant';

  @override
  String get asHint => 'Type or say what you need…';

  @override
  String get asWelcome =>
      'Hi! I am the Hisbah assistant. Ask me about stock, sales and debts, or tell me: \"sell 2 Pepsi\", \"set sugar to 5\", \"add 20 to Abu Ahmad\'s debt\". I prepare every change and you confirm it.';

  @override
  String get asSuggestLow => 'What is running low?';

  @override
  String get asSuggestToday => 'How much did we sell today?';

  @override
  String get asSuggestDebts => 'Who owes money?';

  @override
  String get asSuggestExpiring => 'What expires soon?';

  @override
  String get asConfirm => 'Confirm';

  @override
  String get asCancel => 'Cancel';

  @override
  String get asDone => 'Done';

  @override
  String get asCancelled => 'Cancelled';

  @override
  String asFailed(String reason) {
    return 'Failed: $reason';
  }

  @override
  String get asNewChat => 'New chat';

  @override
  String get asListening => 'Listening… speak';

  @override
  String get asMic => 'Speak';

  @override
  String get asStopMic => 'Stop';

  @override
  String get asSpeakOn => 'Read replies aloud: on';

  @override
  String get asSpeakOff => 'Read replies aloud: off';

  @override
  String get asNoSpeech =>
      'Speech recognition is not available on this phone. Type, or use the keyboard microphone.';

  @override
  String get asMicDenied => 'Allow the microphone to talk to the assistant.';

  @override
  String get asOff => 'The assistant is not switched on yet.';

  @override
  String asRemaining(int count) {
    return '$count messages left today';
  }

  @override
  String get asSaleInCart => 'The items are in the cart. Finish the payment.';

  @override
  String get asThinking => 'Thinking…';

  @override
  String get asEntry => 'Smart assistant';

  @override
  String get asSend => 'Send';

  @override
  String get asSendA11y => 'Send the message';

  @override
  String get asMicA11y => 'Say your request';

  @override
  String asCustomerAtCheckout(String name) {
    return 'Pick the customer $name on the payment screen.';
  }

  @override
  String get goodsAddBarcodes =>
      'Some items have no barcode. Tap an item to type or scan it.';

  @override
  String get goodsLineNoBarcode => 'Barcode missing';

  @override
  String get asGoodsSaved => 'The delivery is saved on the supplier’s account.';

  @override
  String get asSayConfirm => 'Or say “confirm” or “cancel”';

  @override
  String get asHandsFree => 'Voice conversation';

  @override
  String get asHandsFreeOn =>
      'Voice conversation is on: say your request, and “confirm” or “cancel” for a card.';

  @override
  String get asHandsFreeStop => 'Stop';

  @override
  String get asHandsFreeEnded => 'Voice conversation stopped.';

  @override
  String asVoiceDone(String detail) {
    return 'Done. $detail';
  }

  @override
  String get asVoiceCancelled => 'Cancelled.';

  @override
  String asVoiceFailed(String reason) {
    return 'It didn’t work. $reason';
  }

  @override
  String get asNothingToConfirm => 'No card is waiting for confirmation.';

  @override
  String get haseebIdle => 'Haseeb is ready';

  @override
  String get haseebBored => 'Haseeb is waiting for you';

  @override
  String get haseebThinking => 'Haseeb is thinking';

  @override
  String get haseebTalking => 'Haseeb is talking';

  @override
  String get cloPickSize => 'Pick the size and colour';

  @override
  String get cloOut => 'Out';

  @override
  String cloPiecesInShop(int count) {
    return '$count pieces in the shop';
  }

  @override
  String get cloReceiveTitle => 'Receive a model';

  @override
  String get cloNewModel => 'New model';

  @override
  String get cloExistingModel => 'Existing model';

  @override
  String get cloNeedsInternet =>
      'This needs the internet. Try again in a moment.';

  @override
  String get cloNeedNamePrice => 'Enter the model name and selling price';

  @override
  String get cloPickModelFirst => 'Pick the model first';

  @override
  String get cloNeedQuantity => 'Enter how many came in for at least one size';

  @override
  String cloAddToDelivery(int count) {
    return 'Add $count pieces to the delivery';
  }

  @override
  String get cloModelName => 'Model name';

  @override
  String get cloModelNameHint => 'e.g. Slim jeans';

  @override
  String get cloSellPrice => 'Selling price';

  @override
  String get cloCategory => 'Section';

  @override
  String get cloSeason => 'Season';

  @override
  String get cloCostPerPiece => 'Cost per piece';

  @override
  String get cloChangeModel => 'Change model';

  @override
  String get cloHowMany => 'How many came in of each size?';

  @override
  String get cloHowManyNote => 'Leave a box empty if none came';

  @override
  String cloTotalPieces(int count) {
    return 'Total: $count pieces';
  }

  @override
  String get cloReceiveButton => 'Model with sizes';

  @override
  String get cloPrintLabelsForDelivery => 'Print tags for this delivery';

  @override
  String get cloCatMen => 'Men';

  @override
  String get cloCatWomen => 'Women';

  @override
  String get cloCatKids => 'Kids';

  @override
  String get cloCatShoes => 'Shoes';

  @override
  String get cloCatAccessories => 'Accessories';

  @override
  String get cloSeasonSummer => 'Summer';

  @override
  String get cloSeasonWinter => 'Winter';

  @override
  String get cloSeasonAll => 'All seasons';

  @override
  String get cloLabelsHeader => 'Price tags';

  @override
  String get cloLabelsNote =>
      'One tag per piece. Change the counts if you like.';

  @override
  String cloLabelsPrint(int count) {
    return 'Print $count tags';
  }

  @override
  String cloLabelsTitle(int count) {
    return 'Printing $count tags';
  }

  @override
  String get cloLabelsJob => 'Tags';

  @override
  String get cloLess => 'Fewer';

  @override
  String get cloMore => 'More';

  @override
  String get cloNoBarcodes => 'This model\'s sizes have no barcode';

  @override
  String get cloModelSaved => 'Model saved for every size';

  @override
  String get cloPrintLabels => 'Print tags';

  @override
  String get cloEditModel => 'Edit model';

  @override
  String get cloEditModelNote => 'Changes apply to every size and colour';

  @override
  String get cloOnSale => 'On sale';

  @override
  String get cloMarkdown => 'Sale';

  @override
  String get cloSave => 'Save';

  @override
  String get cloPriceLockedOnSale =>
      'On sale. End the sale first to change the price.';

  @override
  String get cloMarkdownTitle => 'Sale';

  @override
  String get cloMarkdownNote =>
      'Lower the price by a percentage. The regular price is kept and comes back in one tap.';

  @override
  String get cloMarkdownApply => 'Apply the sale';

  @override
  String get cloMarkdownEnd => 'End the sale, restore the price';

  @override
  String get cloMarkdownOn => 'Sale on';

  @override
  String get cloThisModel => 'This model';

  @override
  String get cloPercent => 'Discount %';

  @override
  String get cloPercentRange => 'Between 1 and 90';

  @override
  String get cloNewPrice => 'New price';

  @override
  String cloMarkdownDone(int count) {
    return 'Price lowered on $count items';
  }

  @override
  String cloMarkdownEnded(int count) {
    return 'Price restored on $count items';
  }

  @override
  String get cloReportTitle => 'Clothing report';

  @override
  String get cloReportSub => 'Slow stock, sold-out sizes, best sellers';

  @override
  String get cloSlowTitle => 'Slow stock';

  @override
  String get cloSlowNote =>
      'Models in the shop that haven\'t sold for a while. Candidates for a sale.';

  @override
  String cloDaysNoSale(int days) {
    return '$days days';
  }

  @override
  String cloSlowEmpty(int days) {
    return 'No model has stood still for more than $days days';
  }

  @override
  String cloSlowTied(int count) {
    return '$count slow models, at cost';
  }

  @override
  String cloSlowRow(int pieces, int days) {
    return '$pieces pieces · no sale for $days days';
  }

  @override
  String get cloBrokenTitle => 'Sizes sold out';

  @override
  String get cloBrokenNote =>
      'Models that sell but ran out of a size. Re-order before the customer walks.';

  @override
  String get cloBrokenEmpty => 'No selling model is missing a size';

  @override
  String cloOutLabel(String label) {
    return '$label out';
  }

  @override
  String cloSoldIn30(int count) {
    return '$count sold in the last 30 days';
  }

  @override
  String get cloTopTitle => 'Best sellers (30 days)';

  @override
  String get cloTopEmpty => 'Nothing sold in the last 30 days';

  @override
  String get cloExchange => 'Exchange';

  @override
  String cloExchangeCredit(int id, String amount) {
    return 'Exchange from invoice $id: customer is owed $amount';
  }

  @override
  String get cloExchangePick => 'Add the new item to the bill';

  @override
  String cloExchangeTake(String amount) {
    return 'Difference: take $amount from the customer';
  }

  @override
  String cloExchangeGiveBack(String amount) {
    return 'Difference: give the customer $amount';
  }

  @override
  String get cloExchangeHow =>
      'In the app: the return is recorded, so record the new bill as paid in full. In hand: take or give back only the difference.';

  @override
  String get cloExchangeDone => 'Exchange done';

  @override
  String get haseebDockOpen => 'Open Haseeb';

  @override
  String get haseebDockHelp => 'Need help with this step?';

  @override
  String get haseebDockHide => 'Hide';

  @override
  String get cloAllSections => 'All sections';

  @override
  String get cloCodeNewBody =>
      'Receive a model in its sizes; this barcode goes on one of them';

  @override
  String get cloCodeExisting => 'A size of a model you have';

  @override
  String get cloCodeExistingBody =>
      'Pick the model and size; it rings up from now on';

  @override
  String get cloCodeWhichModel => 'Which model is this barcode?';

  @override
  String get cloCodeWhichSize => 'Pick the size and colour of this barcode';

  @override
  String get cloFactoryTitle => 'Factory barcodes';

  @override
  String get cloFactoryNote =>
      'Do the pieces have barcodes? Scan one per size and it rings up at the till. Pieces without get a printed label.';

  @override
  String get cloFactoryScan => 'Scan';

  @override
  String get cloFactoryPending => 'Which size is the barcode you scanned?';

  @override
  String get cloFactoryThis => 'This one';

  @override
  String get cloFactoryPickPending =>
      'Pick the size of the barcode you scanned';

  @override
  String cloFactoryTaken(String name) {
    return 'This barcode is «$name» in your shop';
  }

  @override
  String get cloFactoryTwice =>
      'This barcode is already scanned for another size';

  @override
  String get cloFactoryNeedQty =>
      'Type the quantities first, then scan the barcodes';

  @override
  String get cloFactoryRemove => 'Remove the barcode';

  @override
  String cloFactoryFailed(String label, String reason) {
    return 'The barcode of $label was not saved: $reason';
  }

  @override
  String get iosStoreInactiveTitle => 'Store sections are not active now';

  @override
  String get iosDataSafe =>
      'Your data is kept as it is: customers, debts, sales and products.';

  @override
  String get iosHowTo =>
      'Once your store is active, tap «Check again» to return to it.';

  @override
  String get iosStillInactive => 'The store is not active yet.';

  @override
  String get iosNotebookBanner => 'The debt notebook is open for you, free.';

  @override
  String get iosRegisterHelper => 'Three steps, and your store is ready.';

  @override
  String get iosSupportTypeAccount => 'Account';

  @override
  String get asConsentTitle => 'Before you ask the assistant';

  @override
  String get asConsentLead =>
      'The assistant runs on Google Gemini. When you use it, Hisbah sends Google:';

  @override
  String get asConsentText =>
      'What you type or say to the assistant (sent as text; your voice is not sent).';

  @override
  String get asConsentShopData =>
      'The shop data a reply needs: item names, prices and quantities, a sales summary, customer names, phone numbers and debts, and supplier balances.';

  @override
  String get asConsentGoogle =>
      'Google processes this data under the Gemini API terms and may use it to improve its services. Nothing is sent before you agree, the assistant does nothing until you confirm it, and the rest of Hisbah works without the assistant.';

  @override
  String get asConsentPrivacy => 'Privacy policy';

  @override
  String get asConsentAgree => 'Agree, use the assistant';

  @override
  String get asConsentDecline => 'No, thanks';

  @override
  String get asConsentWithdraw =>
      'Withdraw my consent to sending data to Google';

  @override
  String get asConsentWithdrawn =>
      'Consent withdrawn; nothing is sent to Google. You will be asked again if you open the assistant.';
}
