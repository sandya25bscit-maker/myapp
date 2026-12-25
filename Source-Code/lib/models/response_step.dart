class ResponseStep {
  const ResponseStep({
    required this.id,
    required this.order,
    required this.title,
    required this.subtitle,
    this.completedAt,
    this.assignedAdultName,
  });

  final String id;
  final int order;
  final String title;
  final String subtitle;
  final DateTime? completedAt;
  final String? assignedAdultName;

  bool get isCompleted => completedAt != null;

  ResponseStep copyWith({
    String? id,
    int? order,
    String? title,
    String? subtitle,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? assignedAdultName,
  }) {
    return ResponseStep(
      id: id ?? this.id,
      order: order ?? this.order,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      assignedAdultName: assignedAdultName ?? this.assignedAdultName,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'order': order,
        'title': title,
        'subtitle': subtitle,
        'completedAt': completedAt?.toIso8601String(),
        'assignedAdultName': assignedAdultName,
      };

  factory ResponseStep.fromJson(Map<String, dynamic> json) {
    return ResponseStep(
      id: json['id'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
      assignedAdultName: json['assignedAdultName'] as String?,
    );
  }

  static List<ResponseStep> defaults() => const [
        ResponseStep(
          id: 'resp_1',
          order: 1,
          title: 'Confirm child location using verified information',
          subtitle:
              'Check school/program notice and confirm classroom or rally gate.',
        ),
        ResponseStep(
          id: 'resp_2',
          order: 2,
          title: 'Assign an authorized pickup adult',
          subtitle:
              'Select who is heading to the gate with photo ID and code word.',
        ),
        ResponseStep(
          id: 'resp_3',
          order: 3,
          title: 'Display the Guardian Handoff Pass',
          subtitle:
              'Present the verification pass and rally zone details to staff.',
        ),
        ResponseStep(
          id: 'resp_4',
          order: 4,
          title: 'Confirm that the child has been reunited',
          subtitle:
              'Verify safe handoff and record the reunion timestamp.',
        ),
        ResponseStep(
          id: 'resp_5',
          order: 5,
          title: 'Notify the trusted circle',
          subtitle:
              'Send an All-Clear update to family and backup pickup adults.',
        ),
      ];
}
