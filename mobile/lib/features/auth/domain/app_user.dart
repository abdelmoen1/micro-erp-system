export 'business_type.dart';
import 'business_type.dart';

enum UserRole {
  owner,
  manager,
  employee;

  static UserRole parse(String? value) =>
      UserRole.values.firstWhere((r) => r.name == value, orElse: () => UserRole.employee);

  /// Role landing (US-1505): employees start on POS, owners and managers on Home.
  bool get landsOnPos => this == UserRole.employee;
}

/// The signed-in user as returned by `POST /login` and `GET /me` (docs/api/auth.http).
class AppUser {
  const AppUser({
    this.businessType = BusinessType.grocery,
    required this.id,
    required this.name,
    required this.role,
    required this.storeId,
    required this.storeName,
    required this.storeTimezone,
    this.phone,
    this.storePhone,
    this.storeAddress,
    this.hasAccess = true,
    this.freeNotebook = false,
    this.subscriptionState,
    this.trialEndsAt,
    this.isGuest = false,
    this.isPlatformAdmin = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final store = json['store'] is Map<String, dynamic> ? json['store'] as Map<String, dynamic> : const {};
    return AppUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      role: UserRole.parse(json['role'] as String?),
      storeId: (json['store_id'] as num?)?.toInt(),
      storeName: store['name'] as String? ?? '',
      storeTimezone: store['timezone'] as String? ?? 'Asia/Gaza',
      storePhone: store['phone'] as String?,
      storeAddress: store['address'] as String?,
      // Older servers and cached sessions do not send it; the server enforces access anyway.
      hasAccess: store['has_access'] as bool? ?? true,
      // Older servers do not send it: there an ended trial still means the renewal screen only.
      freeNotebook: store['free_notebook'] as bool? ?? false,
      subscriptionState: store['subscription_state'] as String?,
      trialEndsAt: DateTime.tryParse(store['trial_ends_at'] as String? ?? ''),
      isGuest: store['is_demo'] as bool? ?? false,
      isPlatformAdmin: json['is_platform_admin'] as bool? ?? false,
      businessType: BusinessType.parse(store['business_type']),
    );
  }

  final int id;
  final String name;

  /// The mobile number this account signs in with.
  final String? phone;
  final UserRole role;
  final int? storeId;
  final String storeName;
  final String storeTimezone;

  /// What the shop sells (2.0): switches the pharmacy and clothing screens on.
  final BusinessType businessType;

  /// Printed at the top of the receipt (M-06) when the owner entered them.
  final String? storePhone;
  final String? storeAddress;

  /// False once the store's trial or paid subscription has ended.
  final bool hasAccess;

  /// The server keeps the debt notebook free after the trial (customers, debts, repayments and the
  /// statement link); the till, stock, suppliers and reports wait for a subscription.
  final bool freeNotebook;

  /// No subscription, but the free debt notebook is open: the app shows the customers tab and
  /// locks the rest (owner's decision, 2026-12-14).
  bool get notebookOnly => !hasAccess && freeNotebook;

  /// Whole days left in a running trial (rounded up), or null outside a trial.
  int? trialDaysLeft(DateTime now) {
    final ends = trialEndsAt;
    if (subscriptionState != 'trial' || ends == null || !ends.isAfter(now)) return null;
    return (ends.difference(now).inSeconds / 86400).ceil();
  }

  /// The same user after the server said the store lost (or regained) access.
  AppUser withAccess({required bool hasAccess, bool? freeNotebook}) => AppUser(
    id: id,
    name: name,
    role: role,
    storeId: storeId,
    storeName: storeName,
    storeTimezone: storeTimezone,
    phone: phone,
    storePhone: storePhone,
    storeAddress: storeAddress,
    hasAccess: hasAccess,
    freeNotebook: freeNotebook ?? this.freeNotebook,
    subscriptionState: hasAccess ? subscriptionState : (subscriptionState == 'trial' ? 'inactive' : subscriptionState),
    trialEndsAt: trialEndsAt,
    isGuest: isGuest,
    isPlatformAdmin: isPlatformAdmin,
    businessType: businessType,
  );

  /// active | trial | expired | inactive, as the server computed it at sign-in.
  final String? subscriptionState;
  final DateTime? trialEndsAt;

  /// Guest mode: a sample store the visitor tries the app in (no phone, no password). It is deleted
  /// when the guest leaves or after three days; staff, sign-in settings and the subscription wait.
  final bool isGuest;

  /// The platform owner (Hisbah's own account). Without a shop of their own they work only in the
  /// website's /admin pages, so the app does not open for them.
  final bool isPlatformAdmin;

  bool get isPlatformOnly => isPlatformAdmin && storeId == null;

  /// D-26 / D-06: only an owner or manager may override a credit limit or void a sale.
  bool get canOverride => role != UserRole.employee;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'role': role.name,
    'store_id': storeId,
    'is_platform_admin': isPlatformAdmin,
    'store': {
      'name': storeName,
      'timezone': storeTimezone,
      'phone': storePhone,
      'address': storeAddress,
      'has_access': hasAccess,
      'free_notebook': freeNotebook,
      'subscription_state': subscriptionState,
      'trial_ends_at': trialEndsAt?.toIso8601String(),
      'is_demo': isGuest,
      'business_type': businessType.apiValue,
    },
  };
}

/// `GET /subscription`: the store's trial / paid subscription and the support contact.
class SubscriptionSummary {
  const SubscriptionSummary({
    required this.state,
    required this.hasAccess,
    this.trialEndsAt,
    this.subscriptionExpiresAt,
    this.supportWhatsapp,
  });

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) => SubscriptionSummary(
    state: json['state'] as String? ?? 'inactive',
    hasAccess: json['has_access'] as bool? ?? false,
    trialEndsAt: DateTime.tryParse(json['trial_ends_at'] as String? ?? ''),
    subscriptionExpiresAt: DateTime.tryParse(json['subscription_expires_at'] as String? ?? ''),
    supportWhatsapp: (json['support_whatsapp'] as String?)?.isNotEmpty == true ? json['support_whatsapp'] as String : null,
  );

  final String state;
  final bool hasAccess;
  final DateTime? trialEndsAt;
  final DateTime? subscriptionExpiresAt;
  final String? supportWhatsapp;

  /// A paid subscription that passed its expiry (vs. a trial that ended without one).
  bool get paidExpired => state == 'expired';
}
