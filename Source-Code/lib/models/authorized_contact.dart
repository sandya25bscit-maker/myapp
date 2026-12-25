enum ContactCategory {
  parentGuardian('Parents & Guardians'),
  backupAdult('Backup Pickup Adults'),
  trustedNeighbor('Trusted Neighbors'),
  emergencyContact('Emergency Contacts');

  const ContactCategory(this.label);

  final String label;

  static ContactCategory fromName(String? value) {
    return ContactCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ContactCategory.backupAdult,
    );
  }
}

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
    this.category = ContactCategory.backupAdult,
    this.availability = 'Available on call',
    this.isAuthorized = true,
    this.requiresPhotoId = true,
    this.notes = '',
  });

  final String id;
  final String name;
  final String relationship;
  final String phone;
  final String verificationCode;
  final ContactPriority priority;
  final ContactCategory category;
  final String availability;
  final bool isAuthorized;
  final bool requiresPhotoId;
  final String notes;

  AuthorizedContact copyWith({
    String? id,
    String? name,
    String? relationship,
    String? phone,
    String? verificationCode,
    ContactPriority? priority,
    ContactCategory? category,
    String? availability,
    bool? isAuthorized,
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
      category: category ?? this.category,
      availability: availability ?? this.availability,
      isAuthorized: isAuthorized ?? this.isAuthorized,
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
        'category': category.name,
        'availability': availability,
        'isAuthorized': isAuthorized,
        'requiresPhotoId': requiresPhotoId,
        'notes': notes,
      };

  factory AuthorizedContact.fromJson(Map<String, dynamic> json) {
    final prio = ContactPriority.fromName(json['priority'] as String?);
    final rawCategory = json['category'] as String?;
    return AuthorizedContact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      relationship: json['relationship'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      verificationCode: json['verificationCode'] as String? ?? '',
      priority: prio,
      category: rawCategory != null
          ? ContactCategory.fromName(rawCategory)
          : (prio == ContactPriority.primary
              ? ContactCategory.parentGuardian
              : ContactCategory.backupAdult),
      availability: json['availability'] as String? ?? 'Available on call',
      isAuthorized: json['isAuthorized'] as bool? ?? true,
      requiresPhotoId: json['requiresPhotoId'] as bool? ?? true,
      notes: json['notes'] as String? ?? '',
    );
  }
}
