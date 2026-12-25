import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/security/password_hasher.dart';
import '../data/pickup_plan_repository.dart';
import '../models/authorized_contact.dart';
import '../models/checklist_item.dart';
import '../models/child_profile.dart';
import '../models/code_word_vault.dart';
import '../models/community_resource.dart';
import '../models/handoff_log_entry.dart';
import '../models/one_time_pass.dart';
import '../models/pickup_plan_state.dart';
import '../models/pickup_site.dart';
import '../models/scenario_plan.dart';

class PickupPlanController extends ChangeNotifier {
  PickupPlanController(this._repository) : _state = _repository.loadOrSeed();

  final PickupPlanRepository _repository;
  PickupPlanState _state;

  PickupPlanState get state => _state;

  ThemeMode get themeMode => switch (_state.themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  CalmingTheme get calmingTheme => _state.calmingTheme;

  SafetyMode get safetyMode => _state.safetyMode;

  Future<void> _update(PickupPlanState next) async {
    _state = next;
    notifyListeners();
    await _repository.save(_state);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _update(_state.copyWith(themeMode: value));
  }

  Future<void> setCalmingTheme(CalmingTheme theme) async {
    await _update(_state.copyWith(calmingTheme: theme));
  }

  Future<void> setSafetyMode(SafetyMode mode) async {
    await _update(
      _state.copyWith(
        safetyMode: mode,
        incidentModeActive: mode == SafetyMode.incident,
      ),
    );
  }

  Future<void> setIncidentMode(bool active) async {
    await setSafetyMode(active ? SafetyMode.incident : SafetyMode.prepare);
  }

  Future<void> toggleIncidentMode() =>
      setIncidentMode(!_state.incidentModeActive);

  Future<void> upsertScenario(ScenarioPlan scenario) async {
    final list = [..._state.effectiveScenarios];
    final idx = list.indexWhere((s) => s.type == scenario.type);
    if (idx >= 0) {
      list[idx] = scenario;
    } else {
      list.add(scenario);
    }
    await _update(_state.copyWith(scenarios: list));
  }

  Future<void> updateCodeWordVault(CodeWordVault vault) async {
    await _update(_state.copyWith(codeWordVault: vault));
  }

  Future<void> markEmergencyCardSaved() async {
    if (_state.emergencyCardSaved) return;
    await _update(_state.copyWith(emergencyCardSaved: true));
  }

  Future<void> setSelectedRallyZone(String zoneName) async {
    await _update(_state.copyWith(selectedRallyZone: zoneName));
  }

  Future<void> saveReunionNotes(String notes) async {
    await _update(_state.copyWith(postIncidentNotes: notes.trim()));
  }

  Future<void> setAppLanguage(AppLanguage language) async {
    await _update(_state.copyWith(appLanguage: language));
  }

  Future<void> setPlainLanguageMode(bool enabled) async {
    await _update(_state.copyWith(plainLanguageMode: enabled));
  }

  Future<void> createOneTimePass(OneTimePass pass) async {
    await _update(_state.copyWith(
      oneTimePasses: [pass, ..._state.oneTimePasses],
    ));
  }

  Future<void> markOneTimePassUsed(String id) async {
    final now = DateTime.now();
    final updated = [
      for (final p in _state.oneTimePasses)
        if (p.id == id) p.copyWith(usedAt: now) else p,
    ];
    await _update(_state.copyWith(oneTimePasses: updated));
  }

  Future<void> revokeOneTimePass(String id) async {
    final updated = [
      for (final p in _state.oneTimePasses)
        if (p.id == id) p.copyWith(revoked: true) else p,
    ];
    await _update(_state.copyWith(oneTimePasses: updated));
  }

  Future<void> setFontScale(double scale) async {
    await _update(_state.copyWith(fontScale: scale.clamp(0.85, 1.45)));
  }

  Future<void> setReducedMotion(bool enabled) async {
    await _update(_state.copyWith(reducedMotion: enabled));
  }

  Future<void> setLowStimulusMode(bool enabled) async {
    await _update(_state.copyWith(lowStimulusMode: enabled));
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    await _update(_state.copyWith(biometricLockEnabled: enabled));
  }

  Future<void> setChildEditPin(String pin) async {
    if (pin.trim().isEmpty) {
      await _update(
        _state.copyWith(childEditPinHash: '', childEditPinSalt: ''),
      );
      return;
    }
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(pin.trim(), salt);
    await _update(
      _state.copyWith(childEditPinHash: hash, childEditPinSalt: salt),
    );
  }

  bool verifyChildEditPin(String pin) {
    if (!_state.hasChildEditPin) return true;
    return PasswordHasher.verifyPassword(
      pin.trim(),
      _state.childEditPinSalt,
      _state.childEditPinHash,
    );
  }

  Future<void> markSyncedNow() async {
    await _update(_state.copyWith(lastSyncedAt: DateTime.now()));
  }

  Future<void> upsertCommunityResource(CommunityResource resource) async {
    final list = [..._state.effectiveCommunityResources];
    final idx = list.indexWhere((r) => r.id == resource.id);
    if (idx >= 0) {
      list[idx] = resource;
    } else {
      list.add(resource);
    }
    await _update(_state.copyWith(communityResources: list));
  }

  /// Marks a live response step complete once (prevents duplicate completion).
  Future<void> completeResponseStep(
    String stepId, {
    String? assignedAdultName,
  }) async {
    final steps = _state.effectiveResponseSteps;
    final target = steps.where((s) => s.id == stepId).firstOrNull;
    if (target == null || target.isCompleted) return;
    final now = DateTime.now();
    final updated = [
      for (final step in steps)
        if (step.id == stepId)
          step.copyWith(
            completedAt: now,
            assignedAdultName: assignedAdultName,
          )
        else
          step,
    ];
    await _update(_state.copyWith(responseSteps: updated));
  }

  Future<void> resetResponseSteps() async {
    final reset = [
      for (final step in _state.effectiveResponseSteps)
        step.copyWith(clearCompletedAt: true),
    ];
    await _update(_state.copyWith(responseSteps: reset));
  }

  // --- Children ---
  Future<void> upsertChild(ChildProfile child) async {
    final list = [..._state.children];
    final idx = list.indexWhere((c) => c.id == child.id);
    if (idx >= 0) {
      list[idx] = child;
    } else {
      list.add(child);
    }
    await _update(_state.copyWith(children: list));
  }

  Future<void> deleteChild(String id) async {
    final list = _state.children.where((c) => c.id != id).toList();
    await _update(_state.copyWith(children: list));
  }

  // --- Authorized Contacts ---
  Future<void> upsertContact(AuthorizedContact contact) async {
    final list = [..._state.contacts];
    final idx = list.indexWhere((c) => c.id == contact.id);
    if (idx >= 0) {
      list[idx] = contact;
    } else {
      list.add(contact);
    }
    await _update(_state.copyWith(contacts: list));
  }

  Future<void> deleteContact(String id) async {
    final contacts = _state.contacts.where((c) => c.id != id).toList();
    final children = _state.children
        .map(
          (child) => child.copyWith(
            authorizedContactIds:
                child.authorizedContactIds.where((cid) => cid != id).toList(),
          ),
        )
        .toList();
    await _update(_state.copyWith(contacts: contacts, children: children));
  }

  // --- Checklists ---
  Future<void> toggleChecklistItem(String id) async {
    final now = DateTime.now();
    final items = _state.checklist.map((item) {
      if (item.id != id) return item;
      final nextDone = !item.isCompleted;
      return item.copyWith(
        isCompleted: nextDone,
        completedAt: nextDone ? now : null,
        clearCompletedAt: !nextDone,
      );
    }).toList();
    await _update(_state.copyWith(checklist: items));
  }

  Future<void> addChecklistItem(ChecklistItem item) async {
    await _update(_state.copyWith(checklist: [..._state.checklist, item]));
  }

  Future<void> deleteChecklistItem(String id) async {
    final items = _state.checklist.where((i) => i.id != id).toList();
    await _update(_state.copyWith(checklist: items));
  }

  Future<void> resetChecklistPhase(PlanPhase phase) async {
    final items = _state.checklist.map((item) {
      if (item.phase != phase) return item;
      return item.copyWith(isCompleted: false, clearCompletedAt: true);
    }).toList();
    await _update(_state.copyWith(checklist: items));
  }

  // --- Pickup Sites ---
  Future<void> upsertSite(PickupSite site) async {
    var list = [..._state.sites];
    final idx = list.indexWhere((s) => s.id == site.id);
    if (idx >= 0) {
      list[idx] = site;
    } else {
      list.add(site);
    }
    if (site.isPrimary) {
      list = list
          .map((s) => s.copyWith(isPrimary: s.id == site.id))
          .toList();
    } else if (!list.any((s) => s.isPrimary) && list.isNotEmpty) {
      list[0] = list[0].copyWith(isPrimary: true);
    }
    await _update(_state.copyWith(sites: list));
  }

  Future<void> setPrimarySite(String id) async {
    final list = _state.sites
        .map((s) => s.copyWith(isPrimary: s.id == id))
        .toList();
    await _update(_state.copyWith(sites: list));
  }

  Future<void> deleteSite(String id) async {
    var list = _state.sites.where((s) => s.id != id).toList();
    if (list.isNotEmpty && !list.any((s) => s.isPrimary)) {
      list[0] = list[0].copyWith(isPrimary: true);
    }
    await _update(_state.copyWith(sites: list));
  }

  // --- Logs ---
  Future<void> addLogEntry(HandoffLogEntry entry) async {
    final logs = [entry, ..._state.logs];
    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _update(_state.copyWith(logs: logs));
  }

  Future<void> deleteLogEntry(String id) async {
    final logs = _state.logs.where((l) => l.id != id).toList();
    await _update(_state.copyWith(logs: logs));
  }

  // --- Reset ---
  Future<void> resetToSampleData() async {
    _state = await _repository.resetToSample();
    notifyListeners();
  }
}
