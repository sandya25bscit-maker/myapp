enum AppLanguage {
  english('English', 'en'),
  hindi('हिन्दी (Hindi)', 'hi'),
  tamil('தமிழ் (Tamil)', 'ta'),
  spanish('Español (Spanish)', 'es'),
  french('Français (French)', 'fr'),
  mandarin('中文 (Mandarin)', 'zh');

  const AppLanguage(this.label, this.code);

  final String label;
  final String code;

  static AppLanguage fromName(String? value) {
    return AppLanguage.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppLanguage.english,
    );
  }
}

class AppStrings {
  const AppStrings(this.language, {this.plainLanguage = false});

  final AppLanguage language;
  final bool plainLanguage;

  String get tabPlan => switch (language) {
        AppLanguage.english => 'Plan',
        AppLanguage.hindi => 'योजना',
        AppLanguage.tamil => 'திட்டம்',
        AppLanguage.spanish => 'Plan',
        AppLanguage.french => 'Plan',
        AppLanguage.mandarin => '计划',
      };

  String get tabRespond => switch (language) {
        AppLanguage.english => 'Respond',
        AppLanguage.hindi => 'प्रतिक्रिया',
        AppLanguage.tamil => 'செயல்',
        AppLanguage.spanish => 'Responder',
        AppLanguage.french => 'Agir',
        AppLanguage.mandarin => '响应',
      };

  String get tabCircle => switch (language) {
        AppLanguage.english => 'Circle',
        AppLanguage.hindi => 'सर्कल',
        AppLanguage.tamil => 'வட்டம்',
        AppLanguage.spanish => 'Círculo',
        AppLanguage.french => 'Cercle',
        AppLanguage.mandarin => '接送圈',
      };

  String get tabKit => switch (language) {
        AppLanguage.english => 'Kit',
        AppLanguage.hindi => 'किट',
        AppLanguage.tamil => 'தொகுப்பு',
        AppLanguage.spanish => 'Kit',
        AppLanguage.french => 'Trousse',
        AppLanguage.mandarin => '应急包',
      };

  String get standbyHeadline {
    if (plainLanguage) {
      return switch (language) {
        AppLanguage.english => 'Your pickup plan is saved on this phone.',
        AppLanguage.hindi => 'आपकी पिकअप योजना इस फोन पर सुरक्षित है।',
        AppLanguage.tamil => 'உங்கள் அழைப்பு திட்டம் இந்த போனில் உள்ளது.',
        AppLanguage.spanish => 'Tu plan de recogida está guardado aquí.',
        AppLanguage.french => 'Votre plan est enregistré sur ce téléphone.',
        AppLanguage.mandarin => '您的接送计划已保存在本机。',
      };
    }
    return switch (language) {
      AppLanguage.english =>
        'Your emergency child pickup plan is ready offline',
      AppLanguage.hindi =>
        'आपकी आपातकालीन बाल पिकअप योजना ऑफलाइन तैयार है',
      AppLanguage.tamil =>
        'உங்கள் அவசர குழந்தை அழைப்பு திட்டம் ஆஃப்லைனில் தயாராக உள்ளது',
      AppLanguage.spanish =>
        'Tu plan de recogida de emergencia está listo sin conexión',
      AppLanguage.french =>
        'Votre plan de récupération d’urgence est prêt hors ligne',
      AppLanguage.mandarin => '您的紧急接送计划已可离线使用',
    };
  }

  String get incidentGuidanceSubtitle => plainLanguage
      ? 'Tap each step when done. Keep Photo ID ready.'
      : 'Tap any step below to mark it complete right now.';
}
