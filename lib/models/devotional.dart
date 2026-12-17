class KeyVerse {
  final String text;
  final String reference;
  final String translation;

  const KeyVerse({
    required this.text,
    required this.reference,
    required this.translation,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'reference': reference,
    'translation': translation,
  };

  factory KeyVerse.fromJson(Map<String, dynamic> json) => KeyVerse(
    text: json['text'] as String,
    reference: json['reference'] as String,
    translation: json['translation'] as String,
  );
}

class WordStudy {
  final String originalWord;
  final String transliteration;
  final String pronunciation;
  final String language; // 'Hebrew' | 'Greek'
  final String strongsNumber;
  final String literalMeaning;
  final String devotionalInsight;

  const WordStudy({
    required this.originalWord,
    required this.transliteration,
    required this.pronunciation,
    required this.language,
    required this.strongsNumber,
    required this.literalMeaning,
    required this.devotionalInsight,
  });

  Map<String, dynamic> toJson() => {
    'originalWord': originalWord,
    'transliteration': transliteration,
    'pronunciation': pronunciation,
    'language': language,
    'strongsNumber': strongsNumber,
    'literalMeaning': literalMeaning,
    'devotionalInsight': devotionalInsight,
  };

  factory WordStudy.fromJson(Map<String, dynamic> json) => WordStudy(
    originalWord: json['originalWord'] as String,
    transliteration: json['transliteration'] as String,
    pronunciation: json['pronunciation'] as String,
    language: json['language'] as String,
    strongsNumber: json['strongsNumber'] as String,
    literalMeaning: json['literalMeaning'] as String,
    devotionalInsight: json['devotionalInsight'] as String,
  );
}

class LectioDivinaGuide {
  final String lectioPrompt;
  final String meditatioPrompt;
  final String oratioPrompt;
  final String contemplatioPrompt;

  const LectioDivinaGuide({
    required this.lectioPrompt,
    required this.meditatioPrompt,
    required this.oratioPrompt,
    required this.contemplatioPrompt,
  });
}

class EveningExamen {
  final String reflectionPrompt;
  final String closingNightPrayer;

  const EveningExamen({
    required this.reflectionPrompt,
    required this.closingNightPrayer,
  });
}

class DevotionalAuthor {
  final String name;
  final String role;

  const DevotionalAuthor({
    required this.name,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'role': role,
  };

  factory DevotionalAuthor.fromJson(Map<String, dynamic> json) => DevotionalAuthor(
    name: json['name'] as String,
    role: json['role'] as String,
  );
}

class DevotionalReflection {
  final String intro;
  final List<String> paragraphs;
  final String closingThought;

  const DevotionalReflection({
    required this.intro,
    required this.paragraphs,
    required this.closingThought,
  });

  Map<String, dynamic> toJson() => {
    'intro': intro,
    'paragraphs': paragraphs,
    'closingThought': closingThought,
  };

  factory DevotionalReflection.fromJson(Map<String, dynamic> json) => DevotionalReflection(
    intro: json['intro'] as String,
    paragraphs: List<String>.from(json['paragraphs'] as List),
    closingThought: json['closingThought'] as String,
  );
}

class GuidedPrayer {
  final String title;
  final String text;

  const GuidedPrayer({
    required this.title,
    required this.text,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'text': text,
  };

  factory GuidedPrayer.fromJson(Map<String, dynamic> json) => GuidedPrayer(
    title: json['title'] as String,
    text: json['text'] as String,
  );
}

class DevotionalDeclaration {
  final int id;
  final String text;
  final String reference;

  const DevotionalDeclaration({
    required this.id,
    required this.text,
    required this.reference,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'reference': reference,
  };

  factory DevotionalDeclaration.fromJson(Map<String, dynamic> json) => DevotionalDeclaration(
    id: json['id'] as int,
    text: json['text'] as String,
    reference: json['reference'] as String,
  );
}

class Devotional {
  final int dayNumber;
  final String title;
  final String theme;
  final String subtitle;
  final String readTime;
  final String coverImage;
  final String photoCredit;
  final KeyVerse keyVerse;
  final WordStudy wordStudy;
  final LectioDivinaGuide lectioDivina;
  final EveningExamen eveningExamen;
  final DevotionalAuthor author;
  final DevotionalReflection reflection;
  final GuidedPrayer prayer;
  final String reflectionQuestion;
  final String actionStep;
  final List<DevotionalDeclaration> declarations;
  final int gradientStart;
  final int gradientEnd;

  const Devotional({
    required this.dayNumber,
    required this.title,
    required this.theme,
    required this.subtitle,
    required this.readTime,
    required this.coverImage,
    required this.photoCredit,
    required this.keyVerse,
    required this.wordStudy,
    required this.lectioDivina,
    required this.eveningExamen,
    required this.author,
    required this.reflection,
    required this.prayer,
    required this.reflectionQuestion,
    required this.actionStep,
    required this.declarations,
    required this.gradientStart,
    required this.gradientEnd,
  });
}
