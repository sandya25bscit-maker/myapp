import 'dart:convert';

import '../models/pickup_plan_state.dart';
import 'local_storage_service.dart';
import 'sample_seed_data.dart';

class PickupPlanRepository {
  PickupPlanRepository(this._storage);

  final LocalStorageService _storage;

  PickupPlanState loadOrSeed() {
    final raw = _storage.readStateJson();
    if (raw == null || raw.isEmpty) {
      return SampleSeedData.build();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PickupPlanState.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to sample seed data if stored JSON is corrupted.
    }
    return SampleSeedData.build();
  }

  Future<void> save(PickupPlanState state) async {
    await _storage.writeStateJson(jsonEncode(state.toJson()));
  }

  Future<PickupPlanState> resetToSample() async {
    final sample = SampleSeedData.build();
    await save(sample);
    return sample;
  }
}
