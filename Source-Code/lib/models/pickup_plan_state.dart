import '../core/l10n/app_strings.dart';
import 'authorized_contact.dart';
import 'checklist_item.dart';
import 'child_profile.dart';
import 'code_word_vault.dart';
import 'community_resource.dart';
import 'handoff_log_entry.dart';
import 'one_time_pass.dart';
import 'pickup_site.dart';
import 'response_step.dart';
import 'scenario_plan.dart';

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

enum CalmingTheme {
  sunrisePeach(
    'Sunrise Peach',
    'Warm peach & horizon glow',
  ),
  seaGlassCalm(
    'Sea-Glass Calm',
    'Cool aqua & coastal mist',
  ),
  twilightSafe(
    'Twilight Safe',
    'Deep indigo & soft amber',
  ),
  goldenSage(
    'Golden Sage',
    'Earthy sage & terracotta',
  );

  const CalmingTheme(this.label, this.description);

  final String label;
  final String description;

  static CalmingTheme fromName(String? value) {
    return CalmingTheme.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CalmingTheme.sunrisePeach,
    );
  }
}

enum SafetyMode {
  prepare('Prepare Mode'),
  incident('Active Incident Mode'),
  allClear('All Clear · Reunited');

  const SafetyMode(this.label);

  final String label;

  static SafetyMode fromName(String? value, {bool fallbackIncident = false}) {
    if (value != null) {
      for (final mode in SafetyMode.values) {
        if (mode.name == value) return mode;
      }
    }
    return fallbackIncident ? SafetyMode.incident : SafetyMode.prepare;
  }
}

class PickupPlanState {
  const PickupPlanState({
    this.schemaVersion = 1,
    this.themeMode = 'system',
    this.calmingTheme = CalmingTheme.sunrisePeach,
    this.safetyMode = SafetyMode.prepare,
    this.incidentModeActive = false,
    this.emergencyCardSaved = false,
    this.selectedRallyZone = 'Amber Gate',
    this.postIncidentNotes = '',
    this.appLanguage = AppLanguage.english,
    this.plainLanguageMode = false,
    this.fontScale = 1.0,
    this.reducedMotion = false,
    this.lowStimulusMode = false,
    this.biometricLockEnabled = false,
    this.childEditPinHash = '',
    this.childEditPinSalt = '',
    this.lastSyncedAt,
    this.nextDrillDate,
    this.children = const [],
    this.contacts = const [],
    this.checklist = const [],
    this.sites = const [],
    this.logs = const [],
    this.scenarios = const [],
    this.responseSteps = const [],
    this.oneTimePasses = const [],
    this.communityResources = const [],
    this.codeWordVault,
  });

  final int schemaVersion;
  final String themeMode; // 'system' | 'light' | 'dark'
  final CalmingTheme calmingTheme;
  final SafetyMode safetyMode;
  final bool incidentModeActive;
  final bool emergencyCardSaved;
  final String selectedRallyZone;
  final String postIncidentNotes;
  final AppLanguage appLanguage;
  final bool plainLanguageMode;
  final double fontScale;
  final bool reducedMotion;
  final bool lowStimulusMode;
  final bool biometricLockEnabled;
  final String childEditPinHash;
  final String childEditPinSalt;
  final DateTime? lastSyncedAt;
  final DateTime? nextDrillDate;
  final List<ChildProfile> children;
  final List<AuthorizedContact> contacts;
  final List<ChecklistItem> checklist;
  final List<PickupSite> sites;
  final List<HandoffLogEntry> logs;
  final List<ScenarioPlan> scenarios;
  final List<ResponseStep> responseSteps;
  final List<OneTimePass> oneTimePasses;
  final List<CommunityResource> communityResources;
  final CodeWordVault? codeWordVault;

  bool get hasChildEditPin =>
      childEditPinHash.isNotEmpty && childEditPinSalt.isNotEmpty;

  List<CommunityResource> get effectiveCommunityResources =>
      communityResources.isEmpty
          ? CommunityResource.defaults()
          : communityResources;

  List<ScenarioPlan> get effectiveScenarios =>
      scenarios.isEmpty ? ScenarioPlan.defaults() : scenarios;

  List<ResponseStep> get effectiveResponseSteps =>
      responseSteps.isEmpty ? ResponseStep.defaults() : responseSteps;

  CodeWordVault get effectiveVault => codeWordVault ?? CodeWordVault();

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
    CalmingTheme? calmingTheme,
    SafetyMode? safetyMode,
    bool? incidentModeActive,
    bool? emergencyCardSaved,
    String? selectedRallyZone,
    String? postIncidentNotes,
    AppLanguage? appLanguage,
    bool? plainLanguageMode,
    double? fontScale,
    bool? reducedMotion,
    bool? lowStimulusMode,
    bool? biometricLockEnabled,
    String? childEditPinHash,
    String? childEditPinSalt,
    DateTime? lastSyncedAt,
    DateTime? nextDrillDate,
    bool clearNextDrillDate = false,
    List<ChildProfile>? children,
    List<AuthorizedContact>? contacts,
    List<ChecklistItem>? checklist,
    List<PickupSite>? sites,
    List<HandoffLogEntry>? logs,
    List<ScenarioPlan>? scenarios,
    List<ResponseStep>? responseSteps,
    List<OneTimePass>? oneTimePasses,
    List<CommunityResource>? communityResources,
    CodeWordVault? codeWordVault,
  }) {
    return PickupPlanState(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      themeMode: themeMode ?? this.themeMode,
      calmingTheme: calmingTheme ?? this.calmingTheme,
      safetyMode: safetyMode ?? this.safetyMode,
      incidentModeActive: incidentModeActive ?? this.incidentModeActive,
      emergencyCardSaved: emergencyCardSaved ?? this.emergencyCardSaved,
      selectedRallyZone: selectedRallyZone ?? this.selectedRallyZone,
      postIncidentNotes: postIncidentNotes ?? this.postIncidentNotes,
      appLanguage: appLanguage ?? this.appLanguage,
      plainLanguageMode: plainLanguageMode ?? this.plainLanguageMode,
      fontScale: fontScale ?? this.fontScale,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      lowStimulusMode: lowStimulusMode ?? this.lowStimulusMode,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      childEditPinHash: childEditPinHash ?? this.childEditPinHash,
      childEditPinSalt: childEditPinSalt ?? this.childEditPinSalt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      nextDrillDate:
          clearNextDrillDate ? null : (nextDrillDate ?? this.nextDrillDate),
      children: children ?? this.children,
      contacts: contacts ?? this.contacts,
      checklist: checklist ?? this.checklist,
      sites: sites ?? this.sites,
      logs: logs ?? this.logs,
      scenarios: scenarios ?? this.scenarios,
      responseSteps: responseSteps ?? this.responseSteps,
      oneTimePasses: oneTimePasses ?? this.oneTimePasses,
      communityResources: communityResources ?? this.communityResources,
      codeWordVault: codeWordVault ?? this.codeWordVault,
    );
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'themeMode': themeMode,
        'calmingTheme': calmingTheme.name,
        'safetyMode': safetyMode.name,
        'incidentModeActive': incidentModeActive,
        'emergencyCardSaved': emergencyCardSaved,
        'selectedRallyZone': selectedRallyZone,
        'postIncidentNotes': postIncidentNotes,
        'appLanguage': appLanguage.name,
        'plainLanguageMode': plainLanguageMode,
        'fontScale': fontScale,
        'reducedMotion': reducedMotion,
        'lowStimulusMode': lowStimulusMode,
        'biometricLockEnabled': biometricLockEnabled,
        'childEditPinHash': childEditPinHash,
        'childEditPinSalt': childEditPinSalt,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
        'nextDrillDate': nextDrillDate?.toIso8601String(),
        'children': children.map((c) => c.toJson()).toList(),
        'contacts': contacts.map((c) => c.toJson()).toList(),
        'checklist': checklist.map((i) => i.toJson()).toList(),
        'sites': sites.map((s) => s.toJson()).toList(),
        'logs': logs.map((l) => l.toJson()).toList(),
        'scenarios': scenarios.map((s) => s.toJson()).toList(),
        'responseSteps': responseSteps.map((r) => r.toJson()).toList(),
        'oneTimePasses': oneTimePasses.map((p) => p.toJson()).toList(),
        'communityResources':
            communityResources.map((r) => r.toJson()).toList(),
        if (codeWordVault != null) 'codeWordVault': codeWordVault!.toJson(),
      };

  factory PickupPlanState.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>? ?? const [];
    final rawContacts = json['contacts'] as List<dynamic>? ?? const [];
    final rawChecklist = json['checklist'] as List<dynamic>? ?? const [];
    final rawSites = json['sites'] as List<dynamic>? ?? const [];
    final rawLogs = json['logs'] as List<dynamic>? ?? const [];
    final rawScenarios = json['scenarios'] as List<dynamic>? ?? const [];
    final rawResponseSteps = json['responseSteps'] as List<dynamic>? ?? const [];
    final rawPasses = json['oneTimePasses'] as List<dynamic>? ?? const [];
    final rawResources =
        json['communityResources'] as List<dynamic>? ?? const [];
    final vaultJson = json['codeWordVault'] as Map<String, dynamic>?;
    final nextDrillRaw = json['nextDrillDate'] as String?;
    final syncedRaw = json['lastSyncedAt'] as String?;

    final incidentActive = json['incidentModeActive'] as bool? ?? false;
    return PickupPlanState(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      themeMode: json['themeMode'] as String? ?? 'system',
      calmingTheme: CalmingTheme.fromName(json['calmingTheme'] as String?),
      safetyMode: SafetyMode.fromName(
        json['safetyMode'] as String?,
        fallbackIncident: incidentActive,
      ),
      incidentModeActive: incidentActive,
      emergencyCardSaved: json['emergencyCardSaved'] as bool? ?? false,
      selectedRallyZone:
          json['selectedRallyZone'] as String? ?? 'Amber Gate',
      postIncidentNotes: json['postIncidentNotes'] as String? ?? '',
      appLanguage: AppLanguage.fromName(json['appLanguage'] as String?),
      plainLanguageMode: json['plainLanguageMode'] as bool? ?? false,
      fontScale: (json['fontScale'] as num?)?.toDouble() ?? 1.0,
      reducedMotion: json['reducedMotion'] as bool? ?? false,
      lowStimulusMode: json['lowStimulusMode'] as bool? ?? false,
      biometricLockEnabled: json['biometricLockEnabled'] as bool? ?? false,
      childEditPinHash: json['childEditPinHash'] as String? ?? '',
      childEditPinSalt: json['childEditPinSalt'] as String? ?? '',
      lastSyncedAt: syncedRaw != null ? DateTime.tryParse(syncedRaw) : null,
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
      scenarios: rawScenarios
          .whereType<Map<String, dynamic>>()
          .map(ScenarioPlan.fromJson)
          .toList(),
      responseSteps: rawResponseSteps
          .whereType<Map<String, dynamic>>()
          .map(ResponseStep.fromJson)
          .toList(),
      oneTimePasses: rawPasses
          .whereType<Map<String, dynamic>>()
          .map(OneTimePass.fromJson)
          .toList(),
      communityResources: rawResources
          .whereType<Map<String, dynamic>>()
          .map(CommunityResource.fromJson)
          .toList(),
      codeWordVault:
          vaultJson != null ? CodeWordVault.fromJson(vaultJson) : null,
    );
  }
}
