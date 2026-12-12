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
      subscriptionState: store['subscription_state'] as String?,
      trialEndsAt: DateTime.tryParse(store['trial_ends_at'] as String? ?? ''),
      isGuest: store['is_demo'] as bool? ?? false,
      isPlatformAdmin: json['is_platform_admin'] as bool? ?? false,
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

  /// Printed at the top of the receipt (M-06) when the owner entered them.
  final String? storePhone;
  final String? storeAddress;

  /// False once the store's trial or paid subscription has ended (renewal screen only).
  final bool hasAccess;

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
      'subscription_state': subscriptionState,
      'trial_ends_at': trialEndsAt?.toIso8601String(),
      'is_demo': isGuest,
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
