import '../../models/checklist_item.dart';
import '../../models/pickup_plan_state.dart';
import 'date_formatters.dart';

abstract final class PlanExporter {
  static String toPlainText(PickupPlanState state) {
    final buf = StringBuffer();
    final breakdown = state.readiness;

    buf.writeln('=== PICKUPSAFE EMERGENCY CHILD PICKUP PLAN ===');
    buf.writeln('Readiness Score: ${breakdown.totalScore}%');
    buf.writeln(
      'Generated: ${DateFormatters.dateTime(DateTime.now())}',
    );
    buf.writeln();

    buf.writeln('--- CHILDREN (${state.children.length}) ---');
    if (state.children.isEmpty) {
      buf.writeln('(None added)');
    } else {
      for (final child in state.children) {
        buf.writeln(
          '• ${child.name} — ${child.ageOrGrade} | ${child.schoolOrGroup} | ${child.roomOrGate}',
        );
        if (child.medicalNotes.trim().isNotEmpty) {
          buf.writeln('  Medical/Notes: ${child.medicalNotes}');
        }
      }
    }
    buf.writeln();

    buf.writeln('--- AUTHORIZED PICKUP ADULTS (${state.contacts.length}) ---');
    if (state.contacts.isEmpty) {
      buf.writeln('(None added)');
    } else {
      for (final c in state.contacts) {
        buf.writeln(
          '• ${c.name} (${c.relationship}) [${c.priority.label}] — ${c.phone} | Codeword: ${c.verificationCode}${c.requiresPhotoId ? ' | Photo ID required' : ''}',
        );
      }
    }
    buf.writeln();

    buf.writeln('--- PICKUP & REUNIFICATION SITES (${state.sites.length}) ---');
    if (state.sites.isEmpty) {
      buf.writeln('(None added)');
    } else {
      for (final s in state.sites) {
        buf.writeln(
          '• ${s.isPrimary ? '[PRIMARY] ' : ''}${s.name} (${s.type.label}) — ${s.address}',
        );
        buf.writeln('  Directions: ${s.directions}');
        if (s.contactPhone.trim().isNotEmpty) {
          buf.writeln('  Phone: ${s.contactPhone}');
        }
      }
    }
    buf.writeln();

    buf.writeln('--- BEFORE INCIDENT CHECKLIST ---');
    for (final item in state.checklistFor(PlanPhase.before)) {
      buf.writeln('[${item.isCompleted ? 'x' : ' '}] ${item.title}');
    }
    buf.writeln();

    buf.writeln('--- DURING INCIDENT STEPS ---');
    for (final item in state.checklistFor(PlanPhase.during)) {
      buf.writeln(
        '[${item.isCompleted ? 'x' : ' '}] ${item.order}. ${item.title}',
      );
    }
    buf.writeln();

    buf.writeln('--- RECENT HANDOFF & DRILL LOGS (${state.logs.length}) ---');
    for (final log in state.logs.take(5)) {
      buf.writeln(
        '• ${DateFormatters.dateTime(log.timestamp)} | ${log.isDrill ? 'Drill' : 'Incident'}: ${log.childName} → ${log.pickedUpByName} at ${log.siteName}',
      );
    }

    return buf.toString().trimRight();
  }
}
