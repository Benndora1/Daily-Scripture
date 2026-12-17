import '../models/declaration.dart';

const List<DayDeclarationData> sampleDeclarations = [
  DayDeclarationData(
    dayOfYear: 1,
    title: "Divine Identity & New Life",
    theme: "Identity in Christ",
    morning: [
      DeclarationItem(
        id: 101,
        text: "I am a new creation in Christ Jesus; the old has passed away and all things have become new.",
        reference: "2 Corinthians 5:17",
      ),
      DeclarationItem(
        id: 102,
        text: "I am chosen by God, holy and dearly loved, robed in the righteousness of Jesus.",
        reference: "Colossians 3:12",
      ),
      DeclarationItem(
        id: 103,
        text: "My life is hidden with Christ in God; no weapon fashioned against my soul shall prosper.",
        reference: "Colossians 3:3",
      ),
    ],
    evening: [
      DeclarationItem(
        id: 104,
        text: "I lie down tonight in complete peace, secure under the shadow of the Almighty.",
        reference: "Psalm 91:1",
      ),
      DeclarationItem(
        id: 105,
        text: "The Lord will finish what He started in me; His love endures forever.",
        reference: "Psalm 138:8",
      ),
    ],
  ),
  DayDeclarationData(
    dayOfYear: 2,
    title: "Unshakable Courage & Boldness",
    theme: "Courage & Faith",
    morning: [
      DeclarationItem(
        id: 201,
        text: "God has not given me a spirit of fear, but of power, love, and a disciplined mind.",
        reference: "2 Timothy 1:7",
      ),
      DeclarationItem(
        id: 202,
        text: "The Lord goes before me and makes crooked paths straight. I will not fear.",
        reference: "Isaiah 45:2",
      ),
    ],
    evening: [
      DeclarationItem(
        id: 203,
        text: "My heart rests knowing that God never sleeps nor slumbers over my household.",
        reference: "Psalm 121:4",
      ),
    ],
  ),
  DayDeclarationData(
    dayOfYear: 3,
    title: "Supernatural Peace in the Storm",
    theme: "Peace & Rest",
    morning: [
      DeclarationItem(
        id: 301,
        text: "The peace of God, which transcends human understanding, guards my heart and thoughts today.",
        reference: "Philippians 4:7",
      ),
      DeclarationItem(
        id: 302,
        text: "I cast every heavy burden onto Jesus, for He cares for me with boundless tenderness.",
        reference: "1 Peter 5:7",
      ),
    ],
    evening: [
      DeclarationItem(
        id: 303,
        text: "I surrender all striving. In quietness and trust is my strength tonight.",
        reference: "Isaiah 30:15",
      ),
    ],
  ),
  DayDeclarationData(
    dayOfYear: 4,
    title: "Divine Health & Wholeness",
    theme: "Healing & Restoration",
    morning: [
      DeclarationItem(
        id: 401,
        text: "By His stripes I am healed, made whole, and restored in body, soul, and spirit.",
        reference: "1 Peter 2:24",
      ),
      DeclarationItem(
        id: 402,
        text: "The Spirit that raised Jesus from the dead quickens my mortal body with heavenly vitality.",
        reference: "Romans 8:11",
      ),
    ],
    evening: [
      DeclarationItem(
        id: 403,
        text: "He heals the brokenhearted and binds up all their wounds as I sleep in His grace.",
        reference: "Psalm 147:3",
      ),
    ],
  ),
];

DayDeclarationData getDayDeclarations(int dayOfYear) {
  final index = (dayOfYear - 1) % sampleDeclarations.length;
  final base = sampleDeclarations[index];
  return DayDeclarationData(
    dayOfYear: dayOfYear,
    title: base.title,
    theme: base.theme,
    morning: base.morning,
    evening: base.evening,
  );
}
