import '../models/authorized_contact.dart';
import '../models/checklist_item.dart';
import '../models/child_profile.dart';
import '../models/handoff_log_entry.dart';
import '../models/pickup_plan_state.dart';
import '../models/pickup_site.dart';

abstract final class SampleSeedData {
  static PickupPlanState build({DateTime? now}) {
    final base = now ?? DateTime.now();

    final contacts = [
      const AuthorizedContact(
        id: 'cnt-1',
        name: 'Maya Patel',
        relationship: 'Mother',
        phone: '+91 98765 43210',
        verificationCode: 'CEDAR-74',
        priority: ContactPriority.primary,
        requiresPhotoId: true,
        notes: 'Usually available within 15 minutes from North Office.',
      ),
      const AuthorizedContact(
        id: 'cnt-2',
        name: 'Arjun Patel',
        relationship: 'Father',
        phone: '+91 98765 43211',
        verificationCode: 'MAPLE-29',
        priority: ContactPriority.primary,
        requiresPhotoId: true,
        notes: 'Primary backup if Maya is in transit.',
      ),
      const AuthorizedContact(
        id: 'cnt-3',
        name: 'Priya Nair',
        relationship: 'Aunt / Neighbor',
        phone: '+91 98765 43212',
        verificationCode: 'RIVER-58',
        priority: ContactPriority.backup,
        requiresPhotoId: true,
        notes: 'Lives 2 blocks east of the school; has spare booster seat.',
      ),
    ];

    final children = [
      ChildProfile(
        id: 'ch-1',
        name: 'Aarav Patel',
        ageOrGrade: 'Grade 4 (Age 9)',
        schoolOrGroup: 'Oakridge Community School',
        roomOrGate: 'Room 204 · East Gate',
        medicalNotes: 'Mild peanut allergy — carries Epinephrine auto-injector in office.',
        authorizedContactIds: const ['cnt-1', 'cnt-2', 'cnt-3'],
        updatedAt: base.subtract(const Duration(days: 5)),
      ),
      ChildProfile(
        id: 'ch-2',
        name: 'Diya Patel',
        ageOrGrade: 'Grade 1 (Age 6)',
        schoolOrGroup: 'Oakridge Community School',
        roomOrGate: 'Room 108 · South Courtyard',
        medicalNotes: 'None reported. Comfort item: blue backpack tag.',
        authorizedContactIds: const ['cnt-1', 'cnt-2'],
        updatedAt: base.subtract(const Duration(days: 5)),
      ),
    ];

    final sites = [
      const PickupSite(
        id: 'site-1',
        name: 'Oakridge East Gate',
        type: SiteType.primaryGate,
        address: '14 Lakeview Road, Sector 4',
        directions:
            'Enter from Lakeview Road lane 2. Line up beside the shaded flag pole and keep vehicle hazard lights on.',
        contactPhone: '+91 80 4123 0001',
        isPrimary: true,
      ),
      const PickupSite(
        id: 'site-2',
        name: 'Greenfield Community Hall',
        type: SiteType.backupReunification,
        address: '28 Park Avenue (0.8 km west)',
        directions:
            'Used if school grounds are restricted. Check in at the front desk table A–M / N–Z with photo ID.',
        contactPhone: '+91 80 4123 0088',
        isPrimary: false,
      ),
      const PickupSite(
        id: 'site-3',
        name: 'Neighborhood Safe Spot (Nair Home)',
        type: SiteType.neighborhoodSafeSpot,
        address: '9 Banyan Street, Apartment 2B',
        directions:
            'Short-term waiting spot if primary roads are blocked. Spare water, flashlight, and printed roster inside.',
        contactPhone: '+91 98765 43212',
        isPrimary: false,
      ),
    ];

    final checklist = [
      // Before incident (8 steps)
      ChecklistItem(
        id: 'chk-b1',
        phase: PlanPhase.before,
        title: 'Confirm school authorized pickup list',
        guidance:
            'Verify every primary and backup adult on this app also matches the school office form.',
        category: 'People',
        isCompleted: true,
        order: 1,
        completedAt: base.subtract(const Duration(days: 6)),
      ),
      ChecklistItem(
        id: 'chk-b2',
        phase: PlanPhase.before,
        title: 'Share family verification codewords',
        guidance:
            'Practice the codeword quietly with each child and backup adult. Never post codewords publicly.',
        category: 'Security',
        isCompleted: true,
        order: 2,
        completedAt: base.subtract(const Duration(days: 6)),
      ),
      ChecklistItem(
        id: 'chk-b3',
        phase: PlanPhase.before,
        title: 'Save primary and backup pickup gates',
        guidance:
            'Drive both routes once and note traffic choke points, gates, and check-in tables.',
        category: 'Sites',
        isCompleted: true,
        order: 3,
        completedAt: base.subtract(const Duration(days: 4)),
      ),
      ChecklistItem(
        id: 'chk-b4',
        phase: PlanPhase.before,
        title: 'Pack a car go-bag and printed copy',
        guidance:
            'Include bottled water, spare snacks, phone power bank, copy of IDs, and this printed plan.',
        category: 'Kit',
        isCompleted: true,
        order: 4,
        completedAt: base.subtract(const Duration(days: 3)),
      ),
      ChecklistItem(
        id: 'chk-b5',
        phase: PlanPhase.before,
        title: 'Update allergy and medication notes',
        guidance:
            'Keep expiry dates for inhalers or auto-injectors checked at the start of every term.',
        category: 'Medical',
        isCompleted: true,
        order: 5,
        completedAt: base.subtract(const Duration(days: 3)),
      ),
      const ChecklistItem(
        id: 'chk-b6',
        phase: PlanPhase.before,
        title: 'Set a backup neighbor contact',
        guidance:
            'Agree with one trusted nearby adult who can walk to the school if roads are closed.',
        category: 'People',
        isCompleted: false,
        order: 6,
      ),
      const ChecklistItem(
        id: 'chk-b7',
        phase: PlanPhase.before,
        title: 'Review school alert channels',
        guidance:
            'Confirm SMS, email, and community bulletin alerts are unmuted and battery-optimized off.',
        category: 'Comms',
        isCompleted: false,
        order: 7,
      ),
      const ChecklistItem(
        id: 'chk-b8',
        phase: PlanPhase.before,
        title: 'Run a 10-minute seasonal pickup drill',
        guidance:
            'Walk through arriving at the gate, showing ID, confirming the codeword, and logging the handoff.',
        category: 'Drill',
        isCompleted: false,
        order: 8,
      ),

      // During incident (7 steps)
      const ChecklistItem(
        id: 'chk-d1',
        phase: PlanPhase.during,
        title: 'Check official school or civic alert first',
        guidance:
            'Confirm whether the school asks for immediate pickup, delayed release, or shelter-in-place.',
        category: 'Verify',
        isCompleted: false,
        order: 1,
      ),
      const ChecklistItem(
        id: 'chk-d2',
        phase: PlanPhase.during,
        title: 'Assign one pickup adult in your group',
        guidance:
            'Coordinate quickly so only one adult heads to the gate while others monitor updates and stay reachable.',
        category: 'Team',
        isCompleted: false,
        order: 2,
      ),
      const ChecklistItem(
        id: 'chk-d3',
        phase: PlanPhase.during,
        title: 'Bring photo ID and keep phone charged',
        guidance:
            'Bring government/work photo ID and switch to low-power mode if battery is below 40%.',
        category: 'Kit',
        isCompleted: false,
        order: 3,
      ),
      const ChecklistItem(
        id: 'chk-d4',
        phase: PlanPhase.during,
        title: 'Go to the designated reunification gate',
        guidance:
            'Keep emergency lanes clear. Follow staff signs to the active check-in table (primary or backup site).',
        category: 'Arrival',
        isCompleted: false,
        order: 4,
      ),
      const ChecklistItem(
        id: 'chk-d5',
        phase: PlanPhase.during,
        title: 'Complete ID and codeword verification',
        guidance:
            'Wait calmly for staff to sign out each child and confirm the shared verification codeword.',
        category: 'Security',
        isCompleted: false,
        order: 5,
      ),
      const ChecklistItem(
        id: 'chk-d6',
        phase: PlanPhase.during,
        title: 'Log handoff time and medical items',
        guidance:
            'Confirm medications, comfort items, and sign-out time are recorded in the Handoff Log tab.',
        category: 'Log',
        isCompleted: false,
        order: 6,
      ),
      const ChecklistItem(
        id: 'chk-d7',
        phase: PlanPhase.during,
        title: 'Send "child safe" confirmation message',
        guidance:
            'Notify all remaining family/authorized contacts that pickup is complete and where you are headed.',
        category: 'Comms',
        isCompleted: false,
        order: 7,
      ),
    ];

    final logs = [
      HandoffLogEntry(
        id: 'log-1',
        childId: 'ch-1',
        childName: 'Aarav Patel',
        contactId: 'cnt-1',
        pickedUpByName: 'Maya Patel',
        siteName: 'Oakridge East Gate',
        codeVerified: true,
        idVerified: true,
        isDrill: true,
        timestamp: base.subtract(const Duration(days: 12, hours: 3)),
        notes: 'Autumn term practice drill completed smoothly in 14 minutes.',
      ),
      HandoffLogEntry(
        id: 'log-2',
        childId: 'ch-2',
        childName: 'Diya Patel',
        contactId: 'cnt-2',
        pickedUpByName: 'Arjun Patel',
        siteName: 'Greenfield Community Hall',
        codeVerified: true,
        idVerified: true,
        isDrill: true,
        timestamp: base.subtract(const Duration(days: 28, hours: 2)),
        notes: 'Backup reunification route walkthrough; parking on west side was fastest.',
      ),
    ];

    return PickupPlanState(
      schemaVersion: 1,
      themeMode: 'system',
      incidentModeActive: false,
      nextDrillDate: base.add(const Duration(days: 14)),
      children: children,
      contacts: contacts,
      checklist: checklist,
      sites: sites,
      logs: logs,
    );
  }
}
