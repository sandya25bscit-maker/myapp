class HandoffLogEntry {
  const HandoffLogEntry({
    required this.id,
    required this.childId,
    required this.childName,
    this.contactId,
    required this.pickedUpByName,
    required this.siteName,
    this.codeVerified = false,
    this.idVerified = false,
    this.isDrill = false,
    required this.timestamp,
    this.notes = '',
  });

  final String id;
  final String childId;
  final String childName;
  final String? contactId;
  final String pickedUpByName;
  final String siteName;
  final bool codeVerified;
  final bool idVerified;
  final bool isDrill;
  final DateTime timestamp;
  final String notes;

  HandoffLogEntry copyWith({
    String? id,
    String? childId,
    String? childName,
    String? contactId,
    String? pickedUpByName,
    String? siteName,
    bool? codeVerified,
    bool? idVerified,
    bool? isDrill,
    DateTime? timestamp,
    String? notes,
  }) {
    return HandoffLogEntry(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      contactId: contactId ?? this.contactId,
      pickedUpByName: pickedUpByName ?? this.pickedUpByName,
      siteName: siteName ?? this.siteName,
      codeVerified: codeVerified ?? this.codeVerified,
      idVerified: idVerified ?? this.idVerified,
      isDrill: isDrill ?? this.isDrill,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'childName': childName,
        'contactId': contactId,
        'pickedUpByName': pickedUpByName,
        'siteName': siteName,
        'codeVerified': codeVerified,
        'idVerified': idVerified,
        'isDrill': isDrill,
        'timestamp': timestamp.toIso8601String(),
        'notes': notes,
      };

  factory HandoffLogEntry.fromJson(Map<String, dynamic> json) {
    return HandoffLogEntry(
      id: json['id'] as String? ?? '',
      childId: json['childId'] as String? ?? '',
      childName: json['childName'] as String? ?? '',
      contactId: json['contactId'] as String?,
      pickedUpByName: json['pickedUpByName'] as String? ?? '',
      siteName: json['siteName'] as String? ?? '',
      codeVerified: json['codeVerified'] as bool? ?? false,
      idVerified: json['idVerified'] as bool? ?? false,
      isDrill: json['isDrill'] as bool? ?? false,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      notes: json['notes'] as String? ?? '',
    );
  }
}
