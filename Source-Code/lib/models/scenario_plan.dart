enum ScenarioType {
  weatherClosure('Weather Closure', 'Severe storm, snow, or flood dismissal'),
  powerOutage('Power / Comm Outage', 'Phone/internet down or campus blackout'),
  lockdownShelter('Lockdown / Shelter', 'Hold-in-place until official all-clear'),
  medicalDelay('Medical Delay', 'Nurse/clinic hold or ambulance transport'),
  earlyDismissal('Early Dismissal', 'Unscheduled early release from campus');

  const ScenarioType(this.label, this.subtitle);

  final String label;
  final String subtitle;

  static ScenarioType fromName(String? value) {
    return ScenarioType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ScenarioType.weatherClosure,
    );
  }
}

class ScenarioPlan {
  const ScenarioPlan({
    required this.type,
    required this.responsibleAdult,
    required this.meetingLocation,
    required this.itemsToBring,
    required this.arrivalConfirmation,
    required this.backupAdult,
    required this.additionalInstructions,
    this.isCustomized = false,
  });

  final ScenarioType type;
  final String responsibleAdult;
  final String meetingLocation;
  final String itemsToBring;
  final String arrivalConfirmation;
  final String backupAdult;
  final String additionalInstructions;
  final bool isCustomized;

  ScenarioPlan copyWith({
    ScenarioType? type,
    String? responsibleAdult,
    String? meetingLocation,
    String? itemsToBring,
    String? arrivalConfirmation,
    String? backupAdult,
    String? additionalInstructions,
    bool? isCustomized,
  }) {
    return ScenarioPlan(
      type: type ?? this.type,
      responsibleAdult: responsibleAdult ?? this.responsibleAdult,
      meetingLocation: meetingLocation ?? this.meetingLocation,
      itemsToBring: itemsToBring ?? this.itemsToBring,
      arrivalConfirmation: arrivalConfirmation ?? this.arrivalConfirmation,
      backupAdult: backupAdult ?? this.backupAdult,
      additionalInstructions:
          additionalInstructions ?? this.additionalInstructions,
      isCustomized: isCustomized ?? this.isCustomized,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'responsibleAdult': responsibleAdult,
        'meetingLocation': meetingLocation,
        'itemsToBring': itemsToBring,
        'arrivalConfirmation': arrivalConfirmation,
        'backupAdult': backupAdult,
        'additionalInstructions': additionalInstructions,
        'isCustomized': isCustomized,
      };

  factory ScenarioPlan.fromJson(Map<String, dynamic> json) {
    return ScenarioPlan(
      type: ScenarioType.fromName(json['type'] as String?),
      responsibleAdult: json['responsibleAdult'] as String? ?? '',
      meetingLocation: json['meetingLocation'] as String? ?? '',
      itemsToBring: json['itemsToBring'] as String? ?? '',
      arrivalConfirmation: json['arrivalConfirmation'] as String? ?? '',
      backupAdult: json['backupAdult'] as String? ?? '',
      additionalInstructions: json['additionalInstructions'] as String? ?? '',
      isCustomized: json['isCustomized'] as bool? ?? false,
    );
  }

  static List<ScenarioPlan> defaults() => const [
        ScenarioPlan(
          type: ScenarioType.weatherClosure,
          responsibleAdult: 'Primary Guardian',
          meetingLocation: 'Oakridge East Gate (Covered)',
          itemsToBring: 'Photo ID, rain gear, offline emergency card',
          arrivalConfirmation: 'Show Photo ID + Secret Code Word at gate',
          backupAdult: 'Backup Pickup Adult',
          additionalInstructions:
              'Follow school weather release queue; remain in vehicle until staff signals.',
        ),
        ScenarioPlan(
          type: ScenarioType.powerOutage,
          responsibleAdult: 'Primary Guardian',
          meetingLocation: 'Greenfield Community Hall',
          itemsToBring: 'Photo ID, printed backup kit, flashlight',
          arrivalConfirmation: 'Written sign-out sheet with staff coordinator',
          backupAdult: 'Neighbor Helper',
          additionalInstructions:
              'Assume cell towers are congested; meet at backup rally zone if gate is dark.',
        ),
        ScenarioPlan(
          type: ScenarioType.lockdownShelter,
          responsibleAdult: 'Site Coordinator / Primary Guardian',
          meetingLocation: 'Off-Campus Reunification Zone',
          itemsToBring: 'Photo ID, medical kit, verification phrase',
          arrivalConfirmation: 'Wait for official All-Clear before approaching',
          backupAdult: 'Backup Pickup Adult',
          additionalInstructions:
              'Do not approach campus during active lockdown; await official release.',
        ),
        ScenarioPlan(
          type: ScenarioType.medicalDelay,
          responsibleAdult: 'Primary Guardian',
          meetingLocation: 'School Health Office / Main Reception',
          itemsToBring: 'Photo ID, allergy/medication summary, insurance card',
          arrivalConfirmation: 'Check in with school nurse and sign release',
          backupAdult: 'Backup Pickup Adult',
          additionalInstructions:
              'Confirm medication handoff and document time in Handoff Logs.',
        ),
        ScenarioPlan(
          type: ScenarioType.earlyDismissal,
          responsibleAdult: 'Backup Pickup Adult',
          meetingLocation: 'Primary Dismissal Gate',
          itemsToBring: 'Photo ID, authorization note, comfort item',
          arrivalConfirmation: 'Verify code word + SMS confirmation to parent',
          backupAdult: 'Neighbor Helper',
          additionalInstructions:
              'Arrive 10 minutes early and confirm child sign-out with teacher.',
        ),
      ];
}
