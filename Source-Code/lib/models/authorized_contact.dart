enum ContactPriority {
  primary,
  backup,
  emergencyOnly;

  String get label => switch (this) {
        ContactPriority.primary => 'Primary',
        ContactPriority.backup => 'Backup',
        ContactPriority.emergencyOnly => 'Emergency Only',
      };

  static ContactPriority fromName(String? value) {
    return ContactPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ContactPriority.backup,
    );
  }
}

class AuthorizedContact {
  const AuthorizedContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    required this.verificationCode,
    required this.priority,
    this.requiresPhotoId = true,
    this.notes = '',
  });

  final String id;
  final String name;
  final String relationship;
  final String phone;
  final String verificationCode;
  final ContactPriority priority;
  final bool requiresPhotoId;
  final String notes;

  AuthorizedContact copyWith({
    String? id,
    String? name,
    String? relationship,
    String? phone,
    String? verificationCode,
    ContactPriority? priority,
    bool? requiresPhotoId,
    String? notes,
  }) {
    return AuthorizedContact(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
      verificationCode: verificationCode ?? this.verificationCode,
      priority: priority ?? this.priority,
      requiresPhotoId: requiresPhotoId ?? this.requiresPhotoId,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relationship': relationship,
        'phone': phone,
        'verificationCode': verificationCode,
        'priority': priority.name,
        'requiresPhotoId': requiresPhotoId,
        'notes': notes,
      };

  factory AuthorizedContact.fromJson(Map<String, dynamic> json) {
    return AuthorizedContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      relationship: json['relationship'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      verificationCode: json['verificationCode'] as String? ?? '',
      priority: ContactPriority.fromName(json['priority'] as String?),
      requiresPhotoId: json['requiresPhotoId'] as bool? ?? true,
      notes: json['notes'] as String? ?? '',
    );
  }
}
