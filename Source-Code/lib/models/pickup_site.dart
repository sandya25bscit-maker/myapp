enum SiteType {
  primaryGate,
  backupReunification,
  neighborhoodSafeSpot,
  medicalShelter;

  String get label => switch (this) {
        SiteType.primaryGate => 'Primary Gate',
        SiteType.backupReunification => 'Backup Reunification',
        SiteType.neighborhoodSafeSpot => 'Safe Spot',
        SiteType.medicalShelter => 'Shelter / Medical',
      };

  static SiteType fromName(String? value) {
    return SiteType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SiteType.backupReunification,
    );
  }
}

class PickupSite {
  const PickupSite({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.directions,
    this.contactPhone = '',
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final SiteType type;
  final String address;
  final String directions;
  final String contactPhone;
  final bool isPrimary;

  PickupSite copyWith({
    String? id,
    String? name,
    SiteType? type,
    String? address,
    String? directions,
    String? contactPhone,
    bool? isPrimary,
  }) {
    return PickupSite(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      address: address ?? this.address,
      directions: directions ?? this.directions,
      contactPhone: contactPhone ?? this.contactPhone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'address': address,
        'directions': directions,
        'contactPhone': contactPhone,
        'isPrimary': isPrimary,
      };

  factory PickupSite.fromJson(Map<String, dynamic> json) {
    return PickupSite(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: SiteType.fromName(json['type'] as String?),
      address: json['address'] as String? ?? '',
      directions: json['directions'] as String? ?? '',
      contactPhone: json['contactPhone'] as String? ?? '',
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }
}
