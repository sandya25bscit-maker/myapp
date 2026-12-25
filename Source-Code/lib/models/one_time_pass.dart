/// Privacy-safe single-event backup pickup authorization.
///
/// Never exposes sensitive child details through public links or unprotected QR codes.
class OneTimePass {
  const OneTimePass({
    required this.id,
    required this.adultName,
    required this.adultPhone,
    required this.childId,
    required this.childLabel,
    required this.pickupDate,
    required this.expiresAt,
    this.isVerified = true,
    this.usedAt,
    this.revoked = false,
  });

  final String id;
  final String adultName;
  final String adultPhone;
  final String childId;

  /// First-name or non-sensitive reference only.
  final String childLabel;
  final DateTime pickupDate;
  final DateTime expiresAt;
  final bool isVerified;
  final DateTime? usedAt;
  final bool revoked;

  bool isExpiredAt([DateTime? now]) {
    final t = now ?? DateTime.now();
    return revoked || usedAt != null || t.isAfter(expiresAt);
  }

  String statusLabel([DateTime? now]) {
    if (revoked) return 'Revoked';
    if (usedAt != null) return 'Used (Expired)';
    if ((now ?? DateTime.now()).isAfter(expiresAt)) return 'Expired';
    return isVerified ? 'Active · Verified' : 'Pending Verification';
  }

  OneTimePass copyWith({
    String? id,
    String? adultName,
    String? adultPhone,
    String? childId,
    String? childLabel,
    DateTime? pickupDate,
    DateTime? expiresAt,
    bool? isVerified,
    DateTime? usedAt,
    bool? revoked,
  }) {
    return OneTimePass(
      id: id ?? this.id,
      adultName: adultName ?? this.adultName,
      adultPhone: adultPhone ?? this.adultPhone,
      childId: childId ?? this.childId,
      childLabel: childLabel ?? this.childLabel,
      pickupDate: pickupDate ?? this.pickupDate,
      expiresAt: expiresAt ?? this.expiresAt,
      isVerified: isVerified ?? this.isVerified,
      usedAt: usedAt ?? this.usedAt,
      revoked: revoked ?? this.revoked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'adultName': adultName,
        'adultPhone': adultPhone,
        'childId': childId,
        'childLabel': childLabel,
        'pickupDate': pickupDate.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'isVerified': isVerified,
        'usedAt': usedAt?.toIso8601String(),
        'revoked': revoked,
      };

  factory OneTimePass.fromJson(Map<String, dynamic> json) {
    return OneTimePass(
      id: json['id'] as String? ?? '',
      adultName: json['adultName'] as String? ?? '',
      adultPhone: json['adultPhone'] as String? ?? '',
      childId: json['childId'] as String? ?? '',
      childLabel: json['childLabel'] as String? ?? '',
      pickupDate: DateTime.tryParse(json['pickupDate'] as String? ?? '') ??
          DateTime.now(),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.now(),
      isVerified: json['isVerified'] as bool? ?? true,
      usedAt: DateTime.tryParse(json['usedAt'] as String? ?? ''),
      revoked: json['revoked'] as bool? ?? false,
    );
  }
}
