import 'dart:math';

class CodeWordVault {
  CodeWordVault({
    this.codeWord = 'Blue Lantern',
    this.rotationReminderDays = 30,
    DateTime? lastRotatedAt,
    this.practiceCount = 0,
  }) : lastRotatedAt = lastRotatedAt ?? DateTime(2026, 1, 1);

  final String codeWord;
  final int rotationReminderDays; // 0 = off
  final DateTime lastRotatedAt;
  final int practiceCount;

  static const List<String> _adjectives = [
    'Blue',
    'Sunny',
    'Maple',
    'Golden',
    'Cedar',
    'Coral',
    'Amber',
    'Silver',
    'Gentle',
    'River',
  ];

  static const List<String> _nouns = [
    'Lantern',
    'Compass',
    'Harbor',
    'Otter',
    'Meadow',
    'Pebble',
    'Acorn',
    'Anchor',
    'Finch',
    'Kite',
  ];

  static String generateRandom({Random? random}) {
    final rng = random ?? Random.secure();
    final adj = _adjectives[rng.nextInt(_adjectives.length)];
    final noun = _nouns[rng.nextInt(_nouns.length)];
    return '$adj $noun';
  }

  String get phoneticHint {
    final words = codeWord.trim().split(RegExp(r'\s+'));
    return words
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}-as-in-$w')
        .join(' · ');
  }

  bool get needsRotation {
    if (rotationReminderDays <= 0) return false;
    return DateTime.now().difference(lastRotatedAt).inDays >=
        rotationReminderDays;
  }

  CodeWordVault copyWith({
    String? codeWord,
    int? rotationReminderDays,
    DateTime? lastRotatedAt,
    int? practiceCount,
  }) {
    return CodeWordVault(
      codeWord: codeWord ?? this.codeWord,
      rotationReminderDays: rotationReminderDays ?? this.rotationReminderDays,
      lastRotatedAt: lastRotatedAt ?? this.lastRotatedAt,
      practiceCount: practiceCount ?? this.practiceCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'codeWord': codeWord,
        'rotationReminderDays': rotationReminderDays,
        'lastRotatedAt': lastRotatedAt.toIso8601String(),
        'practiceCount': practiceCount,
      };

  factory CodeWordVault.fromJson(Map<String, dynamic> json) {
    return CodeWordVault(
      codeWord: json['codeWord'] as String? ?? 'Blue Lantern',
      rotationReminderDays:
          (json['rotationReminderDays'] as num?)?.toInt() ?? 30,
      lastRotatedAt: DateTime.tryParse(json['lastRotatedAt'] as String? ?? ''),
      practiceCount: (json['practiceCount'] as num?)?.toInt() ?? 0,
    );
  }
}
