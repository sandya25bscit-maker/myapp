enum PlanPhase {
  before,
  during;

  String get label => switch (this) {
        PlanPhase.before => 'Before Incident',
        PlanPhase.during => 'During Incident',
      };

  static PlanPhase fromName(String? value) {
    return PlanPhase.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PlanPhase.before,
    );
  }
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.phase,
    required this.title,
    required this.guidance,
    required this.category,
    this.isCompleted = false,
    this.isCustom = false,
    required this.order,
    this.completedAt,
  });

  final String id;
  final PlanPhase phase;
  final String title;
  final String guidance;
  final String category;
  final bool isCompleted;
  final bool isCustom;
  final int order;
  final DateTime? completedAt;

  ChecklistItem copyWith({
    String? id,
    PlanPhase? phase,
    String? title,
    String? guidance,
    String? category,
    bool? isCompleted,
    bool? isCustom,
    int? order,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      phase: phase ?? this.phase,
      title: title ?? this.title,
      guidance: guidance ?? this.guidance,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      isCustom: isCustom ?? this.isCustom,
      order: order ?? this.order,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phase': phase.name,
        'title': title,
        'guidance': guidance,
        'category': category,
        'isCompleted': isCompleted,
        'isCustom': isCustom,
        'order': order,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final completedRaw = json['completedAt'] as String?;
    return ChecklistItem(
      id: json['id'] as String? ?? '',
      phase: PlanPhase.fromName(json['phase'] as String?),
      title: json['title'] as String? ?? '',
      guidance: json['guidance'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCustom: json['isCustom'] as bool? ?? false,
      order: (json['order'] as num?)?.toInt() ?? 0,
      completedAt:
          completedRaw != null ? DateTime.tryParse(completedRaw) : null,
    );
  }
}
