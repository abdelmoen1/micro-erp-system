import 'package:flutter/foundation.dart';

/// What the store a build is sold through allows the app to say about the paid plans.
///
/// The Google Play build already avoids any price, payment or renewal wording (consumption-only).
/// Apple's App Store Guideline 3.1.1 goes further: an app may not mention a subscription bought
/// outside the App Store, nor point to the place it is bought (a website, a WhatsApp number, «contact
/// us to renew»). Hisbah's plans are sold by hand, outside the app, so on iOS the app never says
/// «subscription», «trial», when it ends, or how to renew; it only says whether a part of the store is
/// active, and the free debt notebook keeps working as on Android.
///
/// [defaultTargetPlatform] (not `dart:io` Platform) so widget tests can run as iOS with
/// `variant: TargetPlatformVariant.only(TargetPlatform.iOS)`.
abstract final class StoreRules {
  /// True on iPhone and iPad builds: no subscription status, trial countdown, renewal path, support
  /// contact about the account, or link to the web back office (it sells the plans).
  static bool get appleReviewSafe => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
}
