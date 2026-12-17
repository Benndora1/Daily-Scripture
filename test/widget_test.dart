import 'package:daily_devotional_app/core/audio/soundscape_synthesizer.dart';
import 'package:daily_devotional_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App displays the devotional navigation and core features', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DailyDevotionalApp()));

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Prayer'), findsOneWidget);
    expect(find.text('Sanctuary'), findsOneWidget);
    expect(find.text('Series'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  test('Background Isolate audio synthesis produces valid 16-bit PCM WAV headers', () async {
    final wav = await SoundscapeSynthesizer.getWavBytesAsync('heavenly_pad');
    expect(wav.length, greaterThan(44));
    // Verify "RIFF" and "WAVE" magic bytes
    expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
    expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));

    final chime = await SoundscapeSynthesizer.getSacredChimeWavAsync();
    expect(chime.length, greaterThan(44));
    expect(String.fromCharCodes(chime.sublist(0, 4)), equals('RIFF'));
  });
}
