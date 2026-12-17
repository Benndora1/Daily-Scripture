# Speak Life — Daily Devotional App (Flutter)

A contemplative Christian daily devotional app built with **Flutter**, **Riverpod 3**, **Impeller GLSL shaders**, **on-device TTS narration**, and **offline background-isolate audio synthesis**.

## Features

- **Daily Devotionals & Reader:** Morning/Evening rhythm, key scriptures with translation switching (`NIV`, `ESV`, `KJV`, `NLT`, `CSB`), Hebrew/Greek word study, Lectio Divina contemplative mode, personal notes, and shareable picture verse cards.
- **Speak Life Declaration Studio:** Full-screen interactive confession studio with voice cadence pacing, word-by-word highlighting, harmonic completion chime, and swipeable hero carousels (`CarouselView.weighted`).
- **Peace Sanctuary & GPU Breathing Orb:** 4-4-6 guided breathing pacer powered by a custom Impeller GLSL fragment shader (`shaders/sacred_orb.frag`) and offline-synthesized 16-bit PCM WAV ambient soundscapes (`Isolate.run`).
- **On-Device Voice Narration (`flutter_tts`):** Reads daily scripture, exposition, prayer, and declarations aloud layered over ambient sanctuary pads with adjustable speed (`0.85x`–`1.25x`).
- **My Prayers & Testimony Jar:** Personal on-device prayer journal with categories, prayed counter, and answered testimony archive.
- **Streak & Persistence:** Synchronous `SharedPreferences` hydration at startup and calendar-aware daily streak tracking.

## Getting Started

```bash
flutter pub get
flutter run
```

## Verification

```bash
flutter analyze
flutter test
```

## Pre-Release Checklist (Before App Store / Play Store)

- **In-App Purchases:** Replace prototype `PaywallDialog` unlock with `in_app_purchase` or RevenueCat + server receipt validation. (The debug testing switch in Profile is gated behind `kDebugMode`.)
- **Android Signing & Package ID:** Update `applicationId` in `android/app/build.gradle.kts` and configure a release keystore before Play Store upload.
- **Scripture Licensing:** Verify commercial publisher permissions for copyrighted translations (`NIV`, `ESV`, `NLT`, `CSB`) or default to public-domain translations (`KJV`, `WEB`, `ASV`).
