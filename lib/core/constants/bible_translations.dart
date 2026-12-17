enum BibleTranslation {
  niv('NIV', 'New International Version', 'Balanced readability and word accuracy'),
  esv('ESV', 'English Standard Version', 'Literal word-for-word precision'),
  kjv('KJV', 'King James Version', 'Classic majesty and timeless poetic cadence'),
  nlt('NLT', 'New Living Translation', 'Warm, expressive thought-for-thought clarity'),
  csb('CSB', 'Christian Standard Bible', 'Optimal blend of fidelity and flow');

  final String key;
  final String fullName;
  final String description;

  const BibleTranslation(this.key, this.fullName, this.description);

  static BibleTranslation fromKey(String key) {
    return BibleTranslation.values.firstWhere(
      (t) => t.key.toUpperCase() == key.toUpperCase(),
      orElse: () => BibleTranslation.niv,
    );
  }
}

const Map<String, Map<BibleTranslation, String>> _verseTranslations = {
  '2 Corinthians 5:17': {
    BibleTranslation.niv:
        'Therefore, if anyone is in Christ, the new creation has come: The old has gone, the new is here!',
    BibleTranslation.esv:
        'Therefore, if anyone is in Christ, he is a new creation. The old has passed away; behold, the new has come.',
    BibleTranslation.kjv:
        'Therefore if any man be in Christ, he is a new creature: old things are passed away; behold, all things are become new.',
    BibleTranslation.nlt:
        'This means that anyone who belongs to Christ has become a new person. The old life is gone; a new life has begun!',
    BibleTranslation.csb:
        'Therefore, if anyone is in Christ, he is a new creation; the old has passed away, and see, the new has come!',
  },
  'Joshua 1:9': {
    BibleTranslation.niv:
        'Have I not commanded you? Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go.',
    BibleTranslation.esv:
        'Have I not commanded you? Be strong and courageous. Do not be frightened, and do not be dismayed, for the Lord your God is with you wherever you go.',
    BibleTranslation.kjv:
        'Have not I commanded thee? Be strong and of a good courage; be not afraid, neither be thou dismayed: for the Lord thy God is with thee whithersoever thou goest.',
    BibleTranslation.nlt:
        'This is my command—be strong and courageous! Do not be afraid or discouraged. For the Lord your God is with you wherever you go.',
    BibleTranslation.csb:
        'Haven’t I commanded you: be strong and courageous? Do not be afraid or discouraged, for the Lord your God is with you wherever you go.',
  },
  'Philippians 4:6–7': {
    BibleTranslation.niv:
        'Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God. And the peace of God, which transcends all understanding, will guard your hearts and your minds in Christ Jesus.',
    BibleTranslation.esv:
        'Do not be anxious about anything, but in everything by prayer and supplication with thanksgiving let your requests be made known to God. And the peace of God, which surpasses all understanding, will guard your hearts and your minds in Christ Jesus.',
    BibleTranslation.kjv:
        'Be careful for nothing; but in every thing by prayer and supplication with thanksgiving let your requests be made known unto God. And the peace of God, which passeth all understanding, shall keep your hearts and minds through Christ Jesus.',
    BibleTranslation.nlt:
        'Don’t worry about anything; instead, pray about everything. Tell God what you need, and thank him for all he has done. Then you will experience God’s peace, which exceeds anything we can understand.',
    BibleTranslation.csb:
        'Don’t worry about anything, but in everything, through prayer and petition with thanksgiving, present your requests to God. And the peace of God, which surpasses all understanding, will guard your hearts and minds in Christ Jesus.',
  },
  'Psalm 103:2–4': {
    BibleTranslation.niv:
        'Praise the Lord, my soul, and forget not all his benefits—who forgives all your sins and heals all your diseases, who redeems your life from the pit and crowns you with love and compassion.',
    BibleTranslation.esv:
        'Bless the Lord, O my soul, and forget not all his benefits, who forgives all your iniquity, who heals all your diseases, who redeems your life from the pit, who crowns you with steadfast love and mercy.',
    BibleTranslation.kjv:
        'Bless the Lord, O my soul, and forget not all his benefits: Who forgiveth all thine iniquities; who healeth all thy diseases; Who redeemeth thy life from destruction; who crowneth thee with lovingkindness and tender mercies.',
    BibleTranslation.nlt:
        'Let all that I am praise the Lord; may I never forget the good things he does for me. He forgives all my sins and heals all my diseases. He redeems me from death and crowns me with love and tender mercies.',
    BibleTranslation.csb:
        'My soul, bless the Lord, and do not forget all his benefits. He forgives all your iniquity; he heals all your diseases. He redeems your life from the Pit; he crowns you with faithful love and compassion.',
  },
  'Philippians 4:19': {
    BibleTranslation.niv:
        'And my God will meet all your needs according to the riches of his glory in Christ Jesus.',
    BibleTranslation.esv:
        'And my God will supply every need of yours according to his riches in glory in Christ Jesus.',
    BibleTranslation.kjv:
        'But my God shall supply all your need according to his riches in glory by Christ Jesus.',
    BibleTranslation.nlt:
        'And this same God who takes care of me will supply all your needs from his glorious riches, which have been given to us in Christ Jesus.',
    BibleTranslation.csb:
        'And my God will supply all your needs according to his riches in glory in Christ Jesus.',
  },
  'Isaiah 40:31': {
    BibleTranslation.niv:
        'Those who hope in the Lord will renew their strength. They will soar on wings like eagles; they will run and not grow weary, they will walk and not be faint.',
    BibleTranslation.esv:
        'But they who wait for the Lord shall renew their strength; they shall mount up with wings like eagles; they shall run and not be weary; they shall walk and not faint.',
    BibleTranslation.kjv:
        'But they that wait upon the Lord shall renew their strength; they shall mount up with wings as eagles; they shall run, and not be weary; and they shall walk, and not faint.',
    BibleTranslation.nlt:
        'But those who trust in the Lord will find new strength. They will soar high on wings like eagles. They will run and not grow weary. They will walk and not faint.',
    BibleTranslation.csb:
        'But those who trust in the Lord will renew their strength; they will soar on wings like eagles; they will run and not become weary, they will walk and not faint.',
  },
  'Lamentations 3:22–23': {
    BibleTranslation.niv:
        "Because of the Lord's great love we are not consumed, for his compassions never fail. They are new every morning; great is your faithfulness.",
    BibleTranslation.esv:
        'The steadfast love of the Lord never ceases; his mercies never come to an end; they are new every morning; great is your faithfulness.',
    BibleTranslation.kjv:
        "It is of the Lord's mercies that we are not consumed, because his compassions fail not. They are new every morning: great is thy faithfulness.",
    BibleTranslation.nlt:
        'The faithful love of the Lord never ends! His mercies never cease. Great is his faithfulness; his mercies begin afresh each morning.',
    BibleTranslation.csb:
        'Because of the Lord’s faithful love we do not perish, for his mercies never end. They are new every morning; great is your faithfulness!',
  },
};

String _normalizeRef(String ref) =>
    ref.trim().replaceAll('–', '-').replaceAll('—', '-').toLowerCase();

String getLocalizedVerseText(
  String reference,
  String fallbackText,
  BibleTranslation translation,
) {
  final direct = _verseTranslations[reference];
  if (direct != null) {
    return direct[translation] ?? fallbackText;
  }
  final target = _normalizeRef(reference);
  for (final entry in _verseTranslations.entries) {
    if (_normalizeRef(entry.key) == target) {
      return entry.value[translation] ?? fallbackText;
    }
  }
  return fallbackText;
}
