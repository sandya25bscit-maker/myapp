enum ResourceCategory {
  assemblyPoint('School Assembly Points'),
  meetingLocation('Emergency Meeting Locations'),
  verifiedShelter('Verified Shelter Information'),
  helpline('Non-Emergency Helpline Numbers'),
  pickupRules('School Pickup Rules'),
  announcement('Community Announcements');

  const ResourceCategory(this.label);

  final String label;

  static ResourceCategory fromName(String? value) {
    return ResourceCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ResourceCategory.assemblyPoint,
    );
  }
}

class CommunityResource {
  const CommunityResource({
    required this.id,
    required this.category,
    required this.title,
    required this.details,
    required this.contactInfo,
    required this.lastVerifiedAt,
    this.verifiedBy = 'Site Coordinator',
  });

  final String id;
  final ResourceCategory category;
  final String title;
  final String details;
  final String contactInfo;
  final DateTime lastVerifiedAt;
  final String verifiedBy;

  CommunityResource copyWith({
    String? id,
    ResourceCategory? category,
    String? title,
    String? details,
    String? contactInfo,
    DateTime? lastVerifiedAt,
    String? verifiedBy,
  }) {
    return CommunityResource(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      details: details ?? this.details,
      contactInfo: contactInfo ?? this.contactInfo,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      verifiedBy: verifiedBy ?? this.verifiedBy,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'title': title,
        'details': details,
        'contactInfo': contactInfo,
        'lastVerifiedAt': lastVerifiedAt.toIso8601String(),
        'verifiedBy': verifiedBy,
      };

  factory CommunityResource.fromJson(Map<String, dynamic> json) {
    return CommunityResource(
      id: json['id'] as String? ?? '',
      category: ResourceCategory.fromName(json['category'] as String?),
      title: json['title'] as String? ?? '',
      details: json['details'] as String? ?? '',
      contactInfo: json['contactInfo'] as String? ?? '',
      lastVerifiedAt:
          DateTime.tryParse(json['lastVerifiedAt'] as String? ?? '') ??
              DateTime(2026, 12, 1),
      verifiedBy: json['verifiedBy'] as String? ?? 'Site Coordinator',
    );
  }

  static List<CommunityResource> defaults() => [
        CommunityResource(
          id: 'res_1',
          category: ResourceCategory.assemblyPoint,
          title: 'Oakridge East Lawn Assembly',
          details: 'Students line up by grade level along the east fence.',
          contactInfo: 'Gate Lead · Ext 104',
          lastVerifiedAt: DateTime(2026, 12, 15, 9, 30),
        ),
        CommunityResource(
          id: 'res_2',
          category: ResourceCategory.meetingLocation,
          title: 'Library Crosswalk Rally Corner',
          details: 'Approved walk-up zone for neighborhood pickup helpers.',
          contactInfo: 'Amber Zone · North Corner',
          lastVerifiedAt: DateTime(2026, 12, 15, 9, 30),
        ),
        CommunityResource(
          id: 'res_3',
          category: ResourceCategory.verifiedShelter,
          title: 'Greenfield Community Hall',
          details: 'Heated indoor shelter with backup power and restrooms.',
          contactInfo: '220 Oak Ave · (555) 014-8820',
          lastVerifiedAt: DateTime(2026, 12, 14, 16, 0),
        ),
        CommunityResource(
          id: 'res_4',
          category: ResourceCategory.helpline,
          title: 'District Family Support Line',
          details: 'Non-emergency transportation and reunification updates.',
          contactInfo: '(555) 019-2000',
          lastVerifiedAt: DateTime(2026, 12, 10, 11, 0),
        ),
        CommunityResource(
          id: 'res_5',
          category: ResourceCategory.pickupRules,
          title: 'Photo ID + Code Word Check',
          details: 'Bring government photo ID and confirm your family code word.',
          contactInfo: 'All Campus Gates',
          lastVerifiedAt: DateTime(2026, 12, 12, 14, 15),
        ),
        CommunityResource(
          id: 'res_6',
          category: ResourceCategory.announcement,
          title: 'Winter Practice Drill Reminder',
          details: '60-second community check-in scheduled this Friday at 4 PM.',
          contactInfo: 'Community Safety Team',
          lastVerifiedAt: DateTime(2026, 12, 18, 8, 0),
        ),
      ];
}
