class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.ageOrGrade,
    required this.schoolOrGroup,
    required this.roomOrGate,
    this.medicalNotes = '',
    this.authorizedContactIds = const [],
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String ageOrGrade;
  final String schoolOrGroup;
  final String roomOrGate;
  final String medicalNotes;
  final List<String> authorizedContactIds;
  final DateTime updatedAt;

  ChildProfile copyWith({
    String? id,
    String? name,
    String? ageOrGrade,
    String? schoolOrGroup,
    String? roomOrGate,
    String? medicalNotes,
    List<String>? authorizedContactIds,
    DateTime? updatedAt,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      ageOrGrade: ageOrGrade ?? this.ageOrGrade,
      schoolOrGroup: schoolOrGroup ?? this.schoolOrGroup,
      roomOrGate: roomOrGate ?? this.roomOrGate,
      medicalNotes: medicalNotes ?? this.medicalNotes,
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
        'medicalNotes': medicalNotes,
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
      medicalNotes: json['medicalNotes'] as String? ?? '',
      authorizedContactIds: rawIds.whereType<String>().toList(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
