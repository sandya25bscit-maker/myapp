import 'package:material_ui/material_ui.dart';

import '../data/pickup_plan_repository.dart';
import '../models/authorized_contact.dart';
import '../models/checklist_item.dart';
import '../models/child_profile.dart';
import '../models/handoff_log_entry.dart';
import '../models/pickup_plan_state.dart';
import '../models/pickup_site.dart';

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

  Future<void> setIncidentMode(bool active) async {
    await _update(_state.copyWith(incidentModeActive: active));
  }

  Future<void> toggleIncidentMode() =>
      setIncidentMode(!_state.incidentModeActive);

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
