import 'package:material_ui/material_ui.dart';

import '../../state/plan_scope.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class OfflineStatusBadge extends StatelessWidget {
  const OfflineStatusBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final state = PlanScope.of(context).state;
    final colors = context.pickupColors;
    final syncedAt = state.lastSyncedAt;
    final syncLabel = syncedAt != null
        ? 'Synced ${DateFormatters.shortDate(syncedAt)}'
        : 'Local-only mode';

    if (compact) {
      return Tooltip(
        message: 'Saved Offline · $syncLabel',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: colors.readyContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.offline_pin_rounded,
                size: 14,
                color: colors.onReadyContainer,
              ),
              const SizedBox(width: 4),
              Text(
                'Saved Offline',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: colors.onReadyContainer,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.readyContainer,
          foregroundColor: colors.onReadyContainer,
          child: const Icon(Icons.offline_pin_rounded),
        ),
        title: const Text(
          'Saved Offline · Ready Without Internet',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          'All profiles, contacts, code words, rally zones & passes are stored on-device. $syncLabel',
        ),
      ),
    );
  }
}
