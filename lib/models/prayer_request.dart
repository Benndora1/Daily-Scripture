enum PrayerCategory {
  personal('Personal'),
  healing('Healing'),
  family('Family'),
  finances('Finances'),
  guidance('Guidance');

  final String label;
  const PrayerCategory(this.label);

  static PrayerCategory fromString(String val) {
    return PrayerCategory.values.firstWhere(
      (c) => c.label.toLowerCase() == val.toLowerCase() || c.name.toLowerCase() == val.toLowerCase(),
      orElse: () => PrayerCategory.personal,
    );
  }
}

class PrayerRequest {
  final String id;
  final String title;
  final String? notes;
  final PrayerCategory category;
  final DateTime createdAt;
  final int prayedCount;
  final DateTime? lastPrayedAt;
  final bool isAnswered;
  final DateTime? answeredAt;
  final String? testimonyNote;

  const PrayerRequest({
    required this.id,
    required this.title,
    this.notes,
    required this.category,
    required this.createdAt,
    this.prayedCount = 0,
    this.lastPrayedAt,
    this.isAnswered = false,
    this.answeredAt,
    this.testimonyNote,
  });

  PrayerRequest copyWith({
    String? id,
    String? title,
    String? notes,
    PrayerCategory? category,
    DateTime? createdAt,
    int? prayedCount,
    DateTime? lastPrayedAt,
    bool? isAnswered,
    DateTime? answeredAt,
    String? testimonyNote,
  }) {
    return PrayerRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      prayedCount: prayedCount ?? this.prayedCount,
      lastPrayedAt: lastPrayedAt ?? this.lastPrayedAt,
      isAnswered: isAnswered ?? this.isAnswered,
      answeredAt: answeredAt ?? this.answeredAt,
      testimonyNote: testimonyNote ?? this.testimonyNote,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'notes': notes,
    'category': category.label,
    'createdAt': createdAt.toIso8601String(),
    'prayedCount': prayedCount,
    'lastPrayedAt': lastPrayedAt?.toIso8601String(),
    'isAnswered': isAnswered,
    'answeredAt': answeredAt?.toIso8601String(),
    'testimonyNote': testimonyNote,
  };

  factory PrayerRequest.fromJson(Map<String, dynamic> json) => PrayerRequest(
    id: json['id'] as String,
    title: json['title'] as String,
    notes: json['notes'] as String?,
    category: PrayerCategory.fromString(json['category'] as String? ?? 'Personal'),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    prayedCount: (json['prayedCount'] as num?)?.toInt() ?? 0,
    lastPrayedAt: json['lastPrayedAt'] != null ? DateTime.tryParse(json['lastPrayedAt'] as String) : null,
    isAnswered: json['isAnswered'] as bool? ?? false,
    answeredAt: json['answeredAt'] != null ? DateTime.tryParse(json['answeredAt'] as String) : null,
    testimonyNote: json['testimonyNote'] as String?,
  );
}
