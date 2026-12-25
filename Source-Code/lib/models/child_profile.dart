class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.ageOrGrade,
    required this.schoolOrGroup,
    required this.roomOrGate,
    this.dismissalTime = '3:15 PM',
    this.medicalNotes = '',
    this.comfortItems = '',
    this.specialInstructions = '',
    this.primaryRallyPoint = '',
    this.backupRallyPoint = '',
    this.authorizedContactIds = const [],
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String ageOrGrade;
  final String schoolOrGroup;
  final String roomOrGate;
  final String dismissalTime;
  final String medicalNotes;
  final String comfortItems;
  final String specialInstructions;
  final String primaryRallyPoint;
  final String backupRallyPoint;
  final List<String> authorizedContactIds;
  final DateTime updatedAt;

  ChildProfile copyWith({
    String? id,
    String? name,
    String? ageOrGrade,
    String? schoolOrGroup,
    String? roomOrGate,
    String? dismissalTime,
    String? medicalNotes,
    String? comfortItems,
    String? specialInstructions,
    String? primaryRallyPoint,
    String? backupRallyPoint,
    List<String>? authorizedContactIds,
    DateTime? updatedAt,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      ageOrGrade: ageOrGrade ?? this.ageOrGrade,
      schoolOrGroup: schoolOrGroup ?? this.schoolOrGroup,
      roomOrGate: roomOrGate ?? this.roomOrGate,
      dismissalTime: dismissalTime ?? this.dismissalTime,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      comfortItems: comfortItems ?? this.comfortItems,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      primaryRallyPoint: primaryRallyPoint ?? this.primaryRallyPoint,
      backupRallyPoint: backupRallyPoint ?? this.backupRallyPoint,
      authorizedContactIds: authorizedContactIds ?? this.authorizedContactIds,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ageOrGrade': ageOrGrade,
        'schoolOrGroup': schoolOrGroup,
        'roomOrGate': roomOrGate,
        'dismissalTime': dismissalTime,
        'medicalNotes': medicalNotes,
        'comfortItems': comfortItems,
        'specialInstructions': specialInstructions,
        'primaryRallyPoint': primaryRallyPoint,
        'backupRallyPoint': backupRallyPoint,
        'authorizedContactIds': authorizedContactIds,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    final rawIds = json['authorizedContactIds'] as List<dynamic>? ?? const [];
    return ChildProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      ageOrGrade: json['ageOrGrade'] as String? ?? '',
      schoolOrGroup: json['schoolOrGroup'] as String? ?? '',
      roomOrGate: json['roomOrGate'] as String? ?? '',
      dismissalTime: json['dismissalTime'] as String? ?? '3:15 PM',
      medicalNotes: json['medicalNotes'] as String? ?? '',
      comfortItems: json['comfortItems'] as String? ?? '',
      specialInstructions: json['specialInstructions'] as String? ?? '',
      primaryRallyPoint: json['primaryRallyPoint'] as String? ?? '',
      backupRallyPoint: json['backupRallyPoint'] as String? ?? '',
      authorizedContactIds: rawIds.map((e) => e.toString()).toList(),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
