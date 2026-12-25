enum UserRole {
  parentGuardian(
    'Parent/Guardian',
    'Manage children, backup contacts, codewords, and reunification sites.',
  ),
  backupPickupAdult(
    'Backup Pickup Adult',
    'Pre-authorized relative or caregiver ready for verified emergency handoff.',
  ),
  neighborHelper(
    'Neighbor Helper',
    'Trusted nearby adult supporting quick local pickup and safe shelter.',
  ),
  siteCoordinator(
    'Site Coordinator',
    'School or rally-zone lead verifying guardian identity and logging handoffs.',
  );

  const UserRole(this.label, this.summary);

  final String label;
  final String summary;

  static UserRole fromName(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.parentGuardian,
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String mobile;
  final UserRole role;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  AuthUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? mobile,
    UserRole? role,
    String? passwordHash,
    String? salt,
    DateTime? createdAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      role: role ?? this.role,
      passwordHash: passwordHash ?? this.passwordHash,
      salt: salt ?? this.salt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'mobile': mobile,
        'role': role.name,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      role: UserRole.fromName(json['role'] as String?),
      passwordHash: json['passwordHash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.token,
    required this.issuedAt,
    required this.expiresAt,
    required this.rememberMe,
    this.needsOnboarding = false,
  });

  final String userId;
  final String token;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final bool rememberMe;
  final bool needsOnboarding;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  AuthSession copyWith({
    String? userId,
    String? token,
    DateTime? issuedAt,
    DateTime? expiresAt,
    bool? rememberMe,
    bool? needsOnboarding,
  }) {
    return AuthSession(
      userId: userId ?? this.userId,
      token: token ?? this.token,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rememberMe: rememberMe ?? this.rememberMe,
      needsOnboarding: needsOnboarding ?? this.needsOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'token': token,
        'issuedAt': issuedAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'rememberMe': rememberMe,
        'needsOnboarding': needsOnboarding,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      userId: json['userId'] as String? ?? '',
      token: json['token'] as String? ?? '',
      issuedAt: DateTime.tryParse(json['issuedAt'] as String? ?? '') ??
          DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.now(),
      rememberMe: json['rememberMe'] as bool? ?? false,
      needsOnboarding: json['needsOnboarding'] as bool? ?? false,
    );
  }
}
