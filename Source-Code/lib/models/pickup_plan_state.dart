import 'authorized_contact.dart';
import 'checklist_item.dart';
import 'child_profile.dart';
import 'handoff_log_entry.dart';
import 'pickup_site.dart';

class ReadinessBreakdown {
  const ReadinessBreakdown({
    required this.peopleScore,
    required this.sitesScore,
    required this.checklistScore,
    required this.drillScore,
    required this.totalScore,
    required this.beforeCompleted,
    required this.beforeTotal,
    required this.duringCompleted,
    required this.duringTotal,
  });

  final int peopleScore; // out of 30
  final int sitesScore; // out of 20
  final int checklistScore; // out of 35
  final int drillScore; // out of 15
  final int totalScore; // out of 100
  final int beforeCompleted;
  final int beforeTotal;
  final int duringCompleted;
  final int duringTotal;
}

class PickupPlanState {
  const PickupPlanState({
    this.schemaVersion = 1,
    this.themeMode = 'system',
    this.incidentModeActive = false,
    this.nextDrillDate,
    this.children = const [],
    this.contacts = const [],
    this.checklist = const [],
    this.sites = const [],
    this.logs = const [],
  });

  final int schemaVersion;
  final String themeMode; // 'system' | 'light' | 'dark'
  final bool incidentModeActive;
  final DateTime? nextDrillDate;
  final List<ChildProfile> children;
  final List<AuthorizedContact> contacts;
  final List<ChecklistItem> checklist;
  final List<PickupSite> sites;
  final List<HandoffLogEntry> logs;

  PickupSite? get primarySite {
    if (sites.isEmpty) return null;
    return sites.firstWhere((s) => s.isPrimary, orElse: () => sites.first);
  }

  List<ChecklistItem> checklistFor(PlanPhase phase) {
    final items = checklist.where((i) => i.phase == phase).toList();
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  ReadinessBreakdown get readiness {
    // People & verification codewords (30 points)
    final hasChild = children.isNotEmpty;
    final contactsWithCode =
        contacts.where((c) => c.verificationCode.trim().isNotEmpty).length;
    var peopleScore = 0;
    if (hasChild) peopleScore += 10;
    if (contactsWithCode >= 2) {
      peopleScore += 20;
    } else if (contactsWithCode == 1) {
      peopleScore += 10;
    }

    // Pickup sites (20 points)
    final hasPrimary = sites.any((s) => s.isPrimary);
    final hasBackup = sites.length >= 2;
    var sitesScore = 0;
    if (hasPrimary) sitesScore += 10;
    if (hasBackup) sitesScore += 10;

    // Before-incident checklist completion (35 points)
    final beforeItems = checklist.where((i) => i.phase == PlanPhase.before);
    final beforeTotal = beforeItems.length;
    final beforeCompleted = beforeItems.where((i) => i.isCompleted).length;
    final checklistScore = beforeTotal == 0
        ? 0
        : ((beforeCompleted / beforeTotal) * 35).round();

    final duringItems = checklist.where((i) => i.phase == PlanPhase.during);
    final duringTotal = duringItems.length;
    final duringCompleted = duringItems.where((i) => i.isCompleted).length;

    // Recent drill / handoff log (15 points)
    final drillScore = logs.isNotEmpty ? 15 : 0;

    final totalScore =
        (peopleScore + sitesScore + checklistScore + drillScore).clamp(0, 100);

    return ReadinessBreakdown(
      peopleScore: peopleScore,
      sitesScore: sitesScore,
      checklistScore: checklistScore,
      drillScore: drillScore,
      totalScore: totalScore,
      beforeCompleted: beforeCompleted,
      beforeTotal: beforeTotal,
      duringCompleted: duringCompleted,
      duringTotal: duringTotal,
    );
  }

  PickupPlanState copyWith({
    int? schemaVersion,
    String? themeMode,
    bool? incidentModeActive,
    DateTime? nextDrillDate,
    bool clearNextDrillDate = false,
    List<ChildProfile>? children,
    List<AuthorizedContact>? contacts,
    List<ChecklistItem>? checklist,
    List<PickupSite>? sites,
    List<HandoffLogEntry>? logs,
  }) {
    return PickupPlanState(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      themeMode: themeMode ?? this.themeMode,
      incidentModeActive: incidentModeActive ?? this.incidentModeActive,
      nextDrillDate:
          clearNextDrillDate ? null : (nextDrillDate ?? this.nextDrillDate),
      children: children ?? this.children,
      contacts: contacts ?? this.contacts,
      checklist: checklist ?? this.checklist,
      sites: sites ?? this.sites,
      logs: logs ?? this.logs,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'themeMode': themeMode,
        'incidentModeActive': incidentModeActive,
        'nextDrillDate': nextDrillDate?.toIso8601String(),
        'children': children.map((c) => c.toJson()).toList(),
        'contacts': contacts.map((c) => c.toJson()).toList(),
        'checklist': checklist.map((i) => i.toJson()).toList(),
        'sites': sites.map((s) => s.toJson()).toList(),
        'logs': logs.map((l) => l.toJson()).toList(),
      };

  factory PickupPlanState.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>? ?? const [];
    final rawContacts = json['contacts'] as List<dynamic>? ?? const [];
    final rawChecklist = json['checklist'] as List<dynamic>? ?? const [];
    final rawSites = json['sites'] as List<dynamic>? ?? const [];
    final rawLogs = json['logs'] as List<dynamic>? ?? const [];
    final nextDrillRaw = json['nextDrillDate'] as String?;

    return PickupPlanState(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      themeMode: json['themeMode'] as String? ?? 'system',
      incidentModeActive: json['incidentModeActive'] as bool? ?? false,
      nextDrillDate:
          nextDrillRaw != null ? DateTime.tryParse(nextDrillRaw) : null,
      children: rawChildren
          .whereType<Map<String, dynamic>>()
          .map(ChildProfile.fromJson)
          .toList(),
      contacts: rawContacts
          .whereType<Map<String, dynamic>>()
          .map(AuthorizedContact.fromJson)
          .toList(),
      checklist: rawChecklist
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItem.fromJson)
          .toList(),
      sites: rawSites
          .whereType<Map<String, dynamic>>()
          .map(PickupSite.fromJson)
          .toList(),
      logs: rawLogs
          .whereType<Map<String, dynamic>>()
          .map(HandoffLogEntry.fromJson)
          .toList(),
    );
  }
}
