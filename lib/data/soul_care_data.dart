import 'package:flutter/material.dart';
import '../models/soul_care_mood.dart';

const List<SoulCareMood> soulCareMoods = [
  SoulCareMood(
    id: 'anxious',
    label: 'Anxious & Spiraling',
    subtitle: 'Quiet panic, racing thoughts, and future dread',
    icon: Icons.bubble_chart_outlined,
    accentColor: Color(0xFFF59E0B),
    verses: [
      SoulCareVerse(
        text: "When anxiety was great within me, your consolation brought me joy.",
        reference: "Psalm 94:19",
      ),
      SoulCareVerse(
        text: "Cast all your anxiety on him because he cares for you.",
        reference: "1 Peter 5:7",
      ),
      SoulCareVerse(
        text: "Do not fear, for I am with you; do not be dismayed, for I am your God. I will strengthen you and help you.",
        reference: "Isaiah 41:10",
      ),
    ],
    prayer: "Lord Jesus, I loosen my grip on the future. My mind wants to race ahead, but I invite You into this present breath. Encamp Your angels around my thoughts and fill my chest with stillness. Amen.",
    decree: "I declare that the peace of Christ rules my heart; fear has no dominion over my spirit.",
  ),
  SoulCareMood(
    id: 'weary',
    label: 'Weary & Depleted',
    subtitle: 'Heavy soul, burned out, needing deep soul rest',
    icon: Icons.bedtime_outlined,
    accentColor: Color(0xFF8B5CF6),
    verses: [
      SoulCareVerse(
        text: "Come to me, all you who are weary and burdened, and I will give you rest.",
        reference: "Matthew 11:28",
      ),
      SoulCareVerse(
        text: "He gives strength to the weary and increases the power of the weak.",
        reference: "Isaiah 40:29",
      ),
    ],
    prayer: "Father, I am running on empty. I stop pretending to be invincible. Come replenish my wellspring. Breathe new vigor into my bones and grant me restorative rest tonight. In Jesus' name, Amen.",
    decree: "I am renewed by the Holy Spirit; as my day is, so shall my supernatural strength be.",
  ),
  SoulCareMood(
    id: 'seeking',
    label: 'Seeking Direction',
    subtitle: 'Crossroads, big decisions, foggy path',
    icon: Icons.explore_outlined,
    accentColor: Color(0xFF3B82F6),
    verses: [
      SoulCareVerse(
        text: "Trust in the Lord with all your heart and lean not on your own understanding; in all your ways submit to him, and he will make your paths straight.",
        reference: "Proverbs 3:5–6",
      ),
      SoulCareVerse(
        text: "Your word is a lamp for my feet, a light on my path.",
        reference: "Psalm 119:105",
      ),
    ],
    prayer: "Wise Counselor, cut through the noise of conflicting advice and internal indecision. Give me discernment to recognize Your gentle promptings and the courage to obey. In Jesus' name, Amen.",
    decree: "My ears hear the voice of the Shepherd behind me saying: 'This is the way, walk in it.'",
  ),
  SoulCareMood(
    id: 'joyful',
    label: 'Joyful & Grateful',
    subtitle: 'Praising God, celebrating breakthroughs',
    icon: Icons.wb_sunny_outlined,
    accentColor: Color(0xFFE6CA85),
    verses: [
      SoulCareVerse(
        text: "The Lord has done great things for us, and we are filled with joy.",
        reference: "Psalm 126:3",
      ),
      SoulCareVerse(
        text: "Every good and perfect gift is from above, coming down from the Father of the heavenly lights.",
        reference: "James 1:17",
      ),
    ],
    prayer: "Holy God, my soul rejoices in Your goodness! Thank You for Your endless mercies and the blessings that overflow my cup. May my life be a living anthem of praise. In Jesus' name, Amen.",
    decree: "The joy of the Lord is my unshakeable fortress and fountain of vitality.",
  ),
  SoulCareMood(
    id: 'hurting',
    label: 'Hurting & Grieving',
    subtitle: 'Broken heart, loss, tears, physical pain',
    icon: Icons.favorite_border_rounded,
    accentColor: Color(0xFFE05A67),
    verses: [
      SoulCareVerse(
        text: "The Lord is close to the brokenhearted and saves those who are crushed in spirit.",
        reference: "Psalm 34:18",
      ),
      SoulCareVerse(
        text: "He heals the brokenhearted and binds up their wounds.",
        reference: "Psalm 147:3",
      ),
    ],
    prayer: "Gentle Comforter, You know every tear and sorrow I carry. Please hold my broken pieces together. Be near to me in this ache and let me feel Your arms holding me steady. In Jesus' name, Amen.",
    decree: "Weeping may endure for the night, but joy comes with the morning dawn of God.",
  ),
];
