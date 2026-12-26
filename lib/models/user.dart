class User {
  final String id;
  final String username;
  final String phone;
  final String email;
  final List<String> roles;
  final List<UserRole> userRoles;
  final String? farmerId;

  /// Numeric farmer id for older endpoints (e.g. loans) that do not accept
  /// the UUID yet. Null for users without a farmer profile.
  final int? legacyFarmerId;
  final bool isPhoneVerified;
  final bool isEmailVerified;

  /// NOT part of the user JSON object — the login API returns this as a
  /// sibling of "user" under "response". AuthService attaches it after
  /// parsing the top-level response. Defaults to empty until then.
  List<ProfileStatus> profileStatus;

  User({
    required this.id,
    required this.username,
    required this.phone,
    required this.email,
    required this.roles,
    required this.userRoles,
    this.farmerId,
    this.legacyFarmerId,
    required this.isPhoneVerified,
    required this.isEmailVerified,
    this.profileStatus = const [],
  });

  /// The role this user should be treated as for profile-completion /
  /// dashboard purposes. Falls back to the first entry in [userRoles].
  String? get primaryRole =>
      roles.isNotEmpty ? roles.first : (userRoles.isNotEmpty ? userRoles.first.roleName : null);

  /// Stored logins from before roles were sent only have the farmer id.
  bool get isFarmer => roles.contains('FARMER') || legacyFarmerId != null;

  bool get isAdmin => roles.contains('ADMIN');

  /// Looks at crops that farmers want to have inspected.
  bool get isInspector => roles.contains('QUALITY_INSPECTOR');

  /// An inspector who does not trade has nothing to do in the other tabs.
  bool get isOnlyInspector =>
      isInspector && !isFarmer && !isAdmin && !roles.contains('BUYER');

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      phone: json['phone'],
      email: json['email'] ?? '',
      roles: List<String>.from(json['roles'] ?? []),
      userRoles: (json['userRoles'] as List<dynamic>? ?? [])
          .map((e) => UserRole.fromJson(e))
          .toList(),
      farmerId: json['farmerId'],
      legacyFarmerId: json['legacyFarmerId'],
      isPhoneVerified: json['isPhoneVerified'] ?? false,
      isEmailVerified: json['isEmailVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'phone': phone,
    'email': email,
    'roles': roles,
    'userRoles': userRoles.map((e) => e.toJson()).toList(),
    'farmerId': farmerId,
    'legacyFarmerId': legacyFarmerId,
    'isPhoneVerified': isPhoneVerified,
    'isEmailVerified': isEmailVerified,
    'profileStatus': profileStatus.map((e) => e.toJson()).toList(),
  };
}

class UserRole {
  final String userRoleId;
  final String roleId;
  final String roleName;

  UserRole({
    required this.userRoleId,
    required this.roleId,
    required this.roleName,
  });

  factory UserRole.fromJson(Map<String, dynamic> json) {
    return UserRole(
      userRoleId: json['userRoleId'],
      roleId: json['roleId'],
      roleName: json['roleName'],
    );
  }

  Map<String, dynamic> toJson() => {
    'userRoleId': userRoleId,
    'roleId': roleId,
    'roleName': roleName,
  };
}

class ProfileStatus {
  final String roleType;
  final bool profileComplete;
  final String? incompleteAction;

  ProfileStatus({
    required this.roleType,
    required this.profileComplete,
    this.incompleteAction,
  });

  factory ProfileStatus.fromJson(Map<String, dynamic> json) {
    return ProfileStatus(
      roleType: json['roleType'],
      profileComplete: json['profileComplete'] ?? false,
      incompleteAction: json['incompleteAction'],
    );
  }

  Map<String, dynamic> toJson() => {
    'roleType': roleType,
    'profileComplete': profileComplete,
    'incompleteAction': incompleteAction,
  };
}