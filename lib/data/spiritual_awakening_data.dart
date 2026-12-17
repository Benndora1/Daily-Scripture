class RhythmMeditationVerse {
  final String title;
  final String badge;
  final String emoji;
  final String verse;
  final String reference;
  final String reflectionPrompt;

  const RhythmMeditationVerse({
    required this.title,
    required this.badge,
    required this.emoji,
    required this.verse,
    required this.reference,
    required this.reflectionPrompt,
  });
}

const List<RhythmMeditationVerse> morningMeditationVerses = [
  RhythmMeditationVerse(
    title: "Morning Praise & Awakening",
    badge: "MORNING MEDITATION",
    emoji: "🌅",
    verse: "Let the morning bring me word of Your unfailing love, for I have put my trust in You. Show me the way I should go, for to You I entrust my life.",
    reference: "Psalm 143:8",
    reflectionPrompt: "Breathe in God's unfailing love before checking the noise of the world.",
  ),
  RhythmMeditationVerse(
    title: "New Mercies at Daybreak",
    badge: "DAWN PROMISE",
    emoji: "☀️",
    verse: "Because of the Lord’s great love we are not consumed, for His compassions never fail. They are new every morning; great is Your faithfulness.",
    reference: "Lamentations 3:22–23",
    reflectionPrompt: "Yesterday is redeemed; receive today's fresh measure of grace.",
  ),
  RhythmMeditationVerse(
    title: "Firstfruits of Morning Prayer",
    badge: "SACRED COMMUNION",
    emoji: "🕊️",
    verse: "In the morning, Lord, You hear my voice; in the morning I lay my requests before You and wait expectantly.",
    reference: "Psalm 5:3",
    reflectionPrompt: "Present your day to the Father with joyful expectation.",
  ),
];

const List<RhythmMeditationVerse> eveningMeditationVerses = [
  RhythmMeditationVerse(
    title: "Evening Examen & Night Surrender",
    badge: "EVENING MEDITATION",
    emoji: "🌙",
    verse: "In peace I will lie down and sleep, for You alone, Lord, make me dwell in safety.",
    reference: "Psalm 4:8",
    reflectionPrompt: "Release every unfinished task into the hands of the Father who never slumbers.",
  ),
  RhythmMeditationVerse(
    title: "Resting Under His Wings",
    badge: "NIGHT SANCTUARY",
    emoji: "🛡️",
    verse: "Whoever dwells in the shelter of the Most High will rest in the shadow of the Almighty. He will cover you with His feathers, and under His wings you will find refuge.",
    reference: "Psalm 91:1, 4",
    reflectionPrompt: "Your home and mind are guarded by heaven's peace tonight.",
  ),
  RhythmMeditationVerse(
    title: "Soul Rest for the Weary",
    badge: "DEEP STILLNESS",
    emoji: "✨",
    verse: "Come to Me, all you who are weary and burdened, and I will give you rest. Take My yoke upon you and learn from Me, for I am gentle and humble in heart.",
    reference: "Matthew 11:28–29",
    reflectionPrompt: "Exhale the burdens of today and receive Christ's restorative rest.",
  ),
];

class ContemplationStep {
  final String phase;
  final String title;
  final String guidance;
  final String breathAction; // 'inhale' | 'hold' | 'exhale' | 'still'

  const ContemplationStep({
    required this.phase,
    required this.title,
    required this.guidance,
    required this.breathAction,
  });
}

class ContemplativeMeditation {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final int minutes;
  final String icon;
  final String badge;
  final String scriptureVerse;
  final String scriptureReference;
  final String focusThought;
  final String affirmation;
  final List<ContemplationStep> steps;

  const ContemplativeMeditation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.minutes,
    required this.icon,
    required this.badge,
    required this.scriptureVerse,
    required this.scriptureReference,
    required this.focusThought,
    required this.affirmation,
    required this.steps,
  });
}

const List<ContemplativeMeditation> contemplativeMeditations = [
  ContemplativeMeditation(
    id: "higher-self",
    title: "Awakening Your Higher Self in Christ",
    subtitle: "Shedding the earthly ego to dwell in your divine heavenly identity",
    duration: "5 min",
    minutes: 5,
    icon: "👑",
    badge: "Spiritual Awakening",
    scriptureVerse:
        "Set your minds on things above, not on earthly things. For you died, and your life is now hidden with Christ in God.",
    scriptureReference: "Colossians 3:2–3",
    focusThought:
        "You are not your anxious thoughts or worldly labels. You are an eternal being, seated with Christ in heavenly realms.",
    affirmation:
        "I awaken today to who I truly am in God. Christ lives in me, and I walk in divine clarity and power.",
    steps: [
      ContemplationStep(
        phase: "centering",
        title: "Shedding the Earthly Striving",
        guidance:
            "Close your eyes. Gently soften your shoulders and jaw. Let go of every performance, every failure, and every label the world gave you.",
        breathAction: "exhale",
      ),
      ContemplationStep(
        phase: "contemplation",
        title: "The Temple of the Holy Spirit",
        guidance:
            "Become aware of the living presence of God dwelling at the very center of your spirit. You are not distant from God; Christ is alive inside you.",
        breathAction: "inhale",
      ),
      ContemplationStep(
        phase: "awakening",
        title: "Stepping into Heavenly Reality",
        guidance:
            "Visualize yourself looking down upon earthly worries through the eyes of eternity. What felt overwhelming is now small under the sovereign peace of Christ.",
        breathAction: "still",
      ),
      ContemplationStep(
        phase: "stillness",
        title: "Holy Stillness in His Presence",
        guidance:
            "Rest in wordless communion with your Father. Allow His unconditional love to wash over every fiber of your soul.",
        breathAction: "hold",
      ),
      ContemplationStep(
        phase: "seal",
        title: "Seal the New Creation",
        guidance:
            "Open your eyes knowing you operate from a higher authority today: the peace, wisdom, and righteousness of Christ within you.",
        breathAction: "exhale",
      ),
    ],
  ),
  ContemplativeMeditation(
    id: "ruach-breath",
    title: "Ruach: The Sacred Breath of Life",
    subtitle: "Inhaling the Holy Spirit, exhaling fear, stress and exhaustion",
    duration: "3 min",
    minutes: 3,
    icon: "🕊️",
    badge: "Breath of Life",
    scriptureVerse:
        "The Spirit of God has made me; the breath of the Almighty gives me life.",
    scriptureReference: "Job 33:4",
    focusThought:
        "Every breath you take is a gift of God's 'Ruach' (Holy Spirit). Inhale His grace, release all control.",
    affirmation:
        "With every breath I receive God's supernatural peace. With every release I surrender all worry.",
    steps: [
      ContemplationStep(
        phase: "centering",
        title: "Receiving the Divine Breath",
        guidance:
            "Slowly breathe in deeply through your nose for 4 counts, receiving God's life-giving Spirit into every cell.",
        breathAction: "inhale",
      ),
      ContemplationStep(
        phase: "stillness",
        title: "Resting in the Secret Place",
        guidance:
            "Hold your breath gently for 4 counts. Know that you are sustained by His eternal faithfulness right now.",
        breathAction: "hold",
      ),
      ContemplationStep(
        phase: "contemplation",
        title: "Releasing All Resistance",
        guidance:
            "Slowly exhale through your mouth for 4 counts. Let tension, doubt, and mental chatter dissipate.",
        breathAction: "exhale",
      ),
      ContemplationStep(
        phase: "awakening",
        title: "Awakening Divine Vitality",
        guidance:
            "Feel your body and spirit synchronizing with the heartbeat of heaven. You are revived and made new.",
        breathAction: "still",
      ),
      ContemplationStep(
        phase: "seal",
        title: "Walk in His Ruach",
        guidance:
            "Step forward in peace. You are enveloped in the holy atmosphere of God's presence.",
        breathAction: "still",
      ),
    ],
  ),
  ContemplativeMeditation(
    id: "abiding-vine",
    title: "Abiding in the Vine (Divine Alignment)",
    subtitle: "Reconnecting your spirit to the limitless supernatural flow of God",
    duration: "6 min",
    minutes: 6,
    icon: "🌿",
    badge: "Divine Alignment",
    scriptureVerse:
        "I am the vine; you are the branches. If you remain in me and I in you, you will bear much fruit; apart from me you can do nothing.",
    scriptureReference: "John 15:5",
    focusThought:
        "You do not produce spiritual fruit by striving; fruit is the effortless outflow of staying connected to Christ.",
    affirmation:
        "I am deeply rooted in Christ. Divine wisdom, joy, and creative power flow naturally through my life.",
    steps: [
      ContemplationStep(
        phase: "centering",
        title: "Ceasing Human Striving",
        guidance:
            "Surrender the need to figure everything out on your own. Rest your weary branch into the true Vine.",
        breathAction: "exhale",
      ),
      ContemplationStep(
        phase: "contemplation",
        title: "The Sap of Divine Grace",
        guidance:
            "Picture the supernatural grace of Christ flowing from the roots into your branch — nourishing health, joy, and ideas.",
        breathAction: "inhale",
      ),
      ContemplationStep(
        phase: "awakening",
        title: "Bearing Kingdom Fruit",
        guidance:
            "See your day bearing fruit: patience in conflict, peace in delays, kindness to others, clarity in decisions.",
        breathAction: "still",
      ),
      ContemplationStep(
        phase: "stillness",
        title: "Union with Christ",
        guidance:
            "Remain quietly in this sacred union. Nothing can sever you from the love of Christ.",
        breathAction: "hold",
      ),
      ContemplationStep(
        phase: "seal",
        title: "Go Forth in His Flow",
        guidance:
            "You are not alone today. Christ goes with you and works through you.",
        breathAction: "exhale",
      ),
    ],
  ),
  ContemplativeMeditation(
    id: "secret-place",
    title: "The Secret Place of the Most High",
    subtitle: "Dwell under the shadow of the Almighty — total supernatural protection",
    duration: "5 min",
    minutes: 5,
    icon: "🛡️",
    badge: "Psalm 91 Sanctuary",
    scriptureVerse:
        "Whoever dwells in the shelter of the Most High will rest in the shadow of the Almighty.",
    scriptureReference: "Psalm 91:1",
    focusThought:
        "No weapon formed against you can prosper when you live in conscious awareness of God's canopy.",
    affirmation:
        "I abide in God's secret place. Angels surround my path, and divine peace guards my home and mind.",
    steps: [
      ContemplationStep(
        phase: "centering",
        title: "Entering the Sanctuary",
        guidance:
            "Step away from the noise of the world. Enter the quiet sanctuary within your spirit.",
        breathAction: "inhale",
      ),
      ContemplationStep(
        phase: "contemplation",
        title: "The Shadow of the Almighty",
        guidance:
            "Envision the golden wings of God's presence overshadowing you. You are completely safe from all harm.",
        breathAction: "still",
      ),
      ContemplationStep(
        phase: "awakening",
        title: "Fear Extinguished by Light",
        guidance:
            "Watch every shadow of anxiety, sickness, or fear dissolve in the blazing light of God's sovereignty.",
        breathAction: "exhale",
      ),
      ContemplationStep(
        phase: "stillness",
        title: "Quiet Confidence",
        guidance:
            "Feel the unshakeable confidence that comes from knowing God is your fortress and your shield.",
        breathAction: "hold",
      ),
      ContemplationStep(
        phase: "seal",
        title: "Sealed Under His Wings",
        guidance: "Carry this divine canopy wherever your feet walk today.",
        breathAction: "exhale",
      ),
    ],
  ),
];

class FaithManifestationDecree {
  final String id;
  final String category;
  final String realmTitle;
  final String icon;
  final String decreeText;
  final String scriptureAnchor;
  final String visualization;
  final List<String> declarationTags;

  const FaithManifestationDecree({
    required this.id,
    required this.category,
    required this.realmTitle,
    required this.icon,
    required this.decreeText,
    required this.scriptureAnchor,
    required this.visualization,
    required this.declarationTags,
  });
}

const List<FaithManifestationDecree> faithManifestationDecrees = [
  FaithManifestationDecree(
    id: "decree-identity",
    category: "identity",
    realmTitle: "Divine Identity & Higher Self",
    icon: "👑",
    decreeText:
        "I decree that I am a brand-new creation in Christ Jesus! The old has passed away; behold, all things have become new. I operate with the mind of Christ, seated in heavenly places, draped in divine righteousness, authority, and unconditional love.",
    scriptureAnchor: "2 Corinthians 5:17 · Ephesians 2:6",
    visualization:
        "See yourself surrounded by radiant golden light, unburdened by human opinions, standing tall as a son or daughter of the King of Kings.",
    declarationTags: ["New Creation", "Divine Authority", "Mind of Christ"],
  ),
  FaithManifestationDecree(
    id: "decree-healing",
    category: "healing",
    realmTitle: "Supernatural Health & Wholeness",
    icon: "🌿",
    decreeText:
        "I decree that by the stripes of Jesus, I am completely healed, restored, and renewed! Divine health permeates every cell, tissue, organ, and breath of my body. Sickness, fatigue, and pain have no legal right in this temple of the Holy Spirit.",
    scriptureAnchor: "1 Peter 2:24 · Psalm 103:3",
    visualization:
        "Picture warm, luminous healing light flowing from the crown of your head down to your feet, revitalizing every part of your body.",
    declarationTags: ["Complete Healing", "Divine Vitality", "Body Restored"],
  ),
  FaithManifestationDecree(
    id: "decree-abundance",
    category: "abundance",
    realmTitle: "Kingdom Abundance & Open Doors",
    icon: "💫",
    decreeText:
        "I decree that the heavens are open over my life! My God is supplying every need according to His boundless riches in glory. Supernatural favor, wisdom, purposeful connections, and kingdom abundance are flowing into my hands so I may be a generous blessing to many.",
    scriptureAnchor: "Philippians 4:19 · Malachi 3:10",
    visualization:
        "See closed doors unlocking effortlessly, divine ideas illuminating your thoughts, and peaceful provision meeting every obligation.",
    declarationTags: ["Supernatural Favor", "Open Heavens", "Kingdom Wealth"],
  ),
  FaithManifestationDecree(
    id: "decree-peace",
    category: "peace",
    realmTitle: "Transcendent Peace & Mental Freedom",
    icon: "🕊️",
    decreeText:
        "I decree that the supernatural peace of God, which surpasses all human understanding, guards my heart and mind! I cast down every anxious thought and take every worry captive to the obedience of Christ. My mind is steadfast, tranquil, and clear.",
    scriptureAnchor: "Philippians 4:7 · 2 Timothy 1:7",
    visualization:
        "Imagine a crystal-clear mountain lake on a windless morning — perfectly still, reflecting the golden sunlight of heaven.",
    declarationTags: ["Transcendent Peace", "Sound Mind", "Zero Anxiety"],
  ),
  FaithManifestationDecree(
    id: "decree-protection",
    category: "protection",
    realmTitle: "Divine Victory & Unshakable Shield",
    icon: "🛡️",
    decreeText:
        "I decree that no weapon formed against me or my loved ones shall prosper! God's holy angels encamp around my dwelling. Every arrow of fear, accusation, and defeat is extinguished by the shield of faith. I walk in divine triumph!",
    scriptureAnchor: "Isaiah 54:17 · Psalm 91:11",
    visualization:
        "See an impenetrable golden dome of angelic light guarding your home, your family, your travel, and your future.",
    declarationTags: ["Angelic Shield", "Divine Triumph", "Unshakable"],
  ),
];

class BedtimeScriptureStory {
  final String title;
  final String subtitle;
  final String time;
  final String icon;
  final String script;

  const BedtimeScriptureStory({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.script,
  });
}

const List<BedtimeScriptureStory> bedtimeScriptureStories = [
  BedtimeScriptureStory(
    title: "Psalm 91: Dwelling in the Secret Place",
    subtitle: "Angel protection and peaceful refuge through the night",
    time: "3 min listen",
    icon: "🛡️",
    script:
        "Whoever dwells in the shelter of the Most High will rest in the shadow of the Almighty. I will say of the Lord, He is my refuge and my fortress, my God, in whom I trust. Surely He will save you from the fowler's snare. He will cover you with His feathers, and under His wings you will find refuge. You will not fear the terror of night, nor the arrow that flies by day. For He will command His angels concerning you to guard you in all your ways. Sleep in heavenly peace tonight.",
  ),
  BedtimeScriptureStory(
    title: "Psalm 23: Beside Still Waters",
    subtitle: "Soul restoration and fearless rest in the Shepherd's care",
    time: "3 min listen",
    icon: "🌿",
    script:
        "The Lord is my shepherd; I shall not want. He makes me lie down in green pastures; He leads me beside still waters. He restores my soul. Even though I walk through the darkest valley, I will fear no evil, for You are with me; Your rod and Your staff, they comfort me. You anoint my head with oil; my cup overflows. Surely goodness and mercy shall follow me all the days of my life, and I will dwell in the house of the Lord forever. Rest deeply, child of God.",
  ),
  BedtimeScriptureStory(
    title: "Night Exhale: Releasing Every Burden",
    subtitle: "Surrendering tomorrow's cares into the hands of the Father",
    time: "2 min listen",
    icon: "🌙",
    script:
        "Heavenly Father, as the darkness settles, I lay down every heavy burden and racing thought. You hold the universe in Your hands, and You hold my life with unending tenderness. I forgive anyone who hurt me today. I wash my hands of worry. Grant me deep, restorative sleep, and awaken me with new morning mercy. In Jesus' name, Amen.",
  ),
];
