class DeclarationItem {
  final int id;
  final String text;
  final String reference;
  final String? category;

  const DeclarationItem({
    required this.id,
    required this.text,
    required this.reference,
    this.category,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'reference': reference,
    if (category != null) 'category': category,
  };

  factory DeclarationItem.fromJson(Map<String, dynamic> json) => DeclarationItem(
    id: json['id'] as int,
    text: json['text'] as String,
    reference: json['reference'] as String,
    category: json['category'] as String?,
  );
}

class DayDeclarationData {
  final int dayOfYear;
  final String title;
  final String theme;
  final List<DeclarationItem> morning;
  final List<DeclarationItem> evening;

  const DayDeclarationData({
    required this.dayOfYear,
    required this.title,
    required this.theme,
    required this.morning,
    required this.evening,
  });
}
