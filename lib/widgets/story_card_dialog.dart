import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../core/theme/app_colors.dart';
import '../models/devotional.dart';
import '../providers/app_state_provider.dart';
import 'paywall_dialog.dart';

class _PhotoBackgroundStyle {
  final String name;
  final String imageUrl;
  final Color accent;
  final List<Color> overlayColors;
  final bool isProOnly;

  const _PhotoBackgroundStyle({
    required this.name,
    required this.imageUrl,
    required this.accent,
    required this.overlayColors,
    this.isProOnly = false,
  });
}

class StoryCardDialog extends ConsumerStatefulWidget {
  final Devotional devotional;
  final String? customText;
  final String? customReference;

  const StoryCardDialog({
    super.key,
    required this.devotional,
    this.customText,
    this.customReference,
  });

  @override
  ConsumerState<StoryCardDialog> createState() => _StoryCardDialogState();
}

class _StoryCardDialogState extends ConsumerState<StoryCardDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  int _selectedBgIndex = 0;
  bool _isSharing = false;

  late final List<_PhotoBackgroundStyle> _photoBackgrounds;

  @override
  void initState() {
    super.initState();
    _photoBackgrounds = [
      _PhotoBackgroundStyle(
        name: "Today's Dawn",
        imageUrl: widget.devotional.coverImage,
        accent: AppColors.goldLight,
        overlayColors: const [
          Color(0x66080612),
          Color(0xB30C0A1A),
          Color(0xEE080612),
        ],
        isProOnly: false,
      ),
      const _PhotoBackgroundStyle(
        name: 'Alpine Majesty',
        imageUrl:
            'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFFFDE68A),
        overlayColors: [
          Color(0x55091426),
          Color(0xAA0C162C),
          Color(0xEE070C18),
        ],
        isProOnly: false,
      ),
      const _PhotoBackgroundStyle(
        name: 'Misty Pines',
        imageUrl:
            'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFF6EE7B7),
        overlayColors: [
          Color(0x55061A14),
          Color(0xAA09221A),
          Color(0xEE05120E),
        ],
        isProOnly: false,
      ),
      const _PhotoBackgroundStyle(
        name: 'Golden Horizon',
        imageUrl:
            'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFFFBBF24),
        overlayColors: [
          Color(0x551F1206),
          Color(0xAA261508),
          Color(0xEE120A04),
        ],
        isProOnly: true,
      ),
      const _PhotoBackgroundStyle(
        name: 'Starlight Peaks',
        imageUrl:
            'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFFC4B5FD),
        overlayColors: [
          Color(0x55120B29),
          Color(0xAA170E36),
          Color(0xEE090617),
        ],
        isProOnly: true,
      ),
      const _PhotoBackgroundStyle(
        name: 'Sunlit Canopy',
        imageUrl:
            'https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFFFDE047),
        overlayColors: [
          Color(0x55141A08),
          Color(0xAA16200B),
          Color(0xEE0A0E05),
        ],
        isProOnly: true,
      ),
      const _PhotoBackgroundStyle(
        name: 'Crimson Glory',
        imageUrl:
            'https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=1200&q=80',
        accent: Color(0xFFFDA4AF),
        overlayColors: [
          Color(0x55240B16),
          Color(0xAA2E0E1D),
          Color(0xEE14060D),
        ],
        isProOnly: true,
      ),
    ];
  }

  Future<void> _sharePictureCard(String verseText, String verseRef) async {
    HapticFeedback.mediumImpact();
    setState(() => _isSharing = true);

    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 2.75);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final Uint8List pngBytes = byteData.buffer.asUint8List();
          await SharePlus.instance.share(
            ShareParams(
              files: [
                XFile.fromData(
                  pngBytes,
                  mimeType: 'image/png',
                  name: 'speak_life_verse_day_${widget.devotional.dayNumber}.png',
                ),
              ],
              text: '“$verseText” — $verseRef\n✦ Speak Life',
            ),
          );
          if (mounted) setState(() => _isSharing = false);
          return;
        }
      }
    } catch (_) {
      // Fallback to text share if image capture is unavailable on the current platform
    }

    await SharePlus.instance.share(
      ShareParams(
        text: '“$verseText”\n— $verseRef\n\n✦ Speak Life',
      ),
    );
    if (mounted) setState(() => _isSharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final bgStyle = _photoBackgrounds[_selectedBgIndex];
    final verseText = widget.customText ?? widget.devotional.keyVerse.text;
    final verseRef = widget.customReference ??
        "${widget.devotional.keyVerse.reference} (${widget.devotional.keyVerse.translation})";

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Picture Verse Story Card (Captured as PNG when sharing)
            RepaintBoundary(
              key: _boundaryKey,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  maxWidth: 380,
                  minHeight: 430,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: bgStyle.accent.withAlpha(110),
                    width: 1.3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(190),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Stack(
                    children: [
                      // Scenic Picture Background
                      Positioned.fill(
                        child: Image.network(
                          bgStyle.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(widget.devotional.gradientStart),
                                  Color(widget.devotional.gradientEnd),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Atmospheric Dark Vignette Overlay so Scripture Shines
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: bgStyle.overlayColors,
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),

                      // Verse Content Over Picture
                      Padding(
                        padding: const EdgeInsets.all(26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Branding Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(120),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: bgStyle.accent.withAlpha(110),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome,
                                        size: 11,
                                        color: bgStyle.accent,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        "SPEAK LIFE",
                                        style: GoogleFonts.instrumentSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.4,
                                          color: bgStyle.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(110),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Day ${widget.devotional.dayNumber}",
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 36),

                            // Ornamental Quote Mark
                            Icon(
                              Icons.format_quote_rounded,
                              size: 38,
                              color: bgStyle.accent,
                            ),
                            const SizedBox(height: 10),

                            // Main Scripture / Declaration Text
                            Text(
                              "“$verseText”",
                              style: GoogleFonts.dmSerifDisplay(
                                fontSize: 22,
                                height: 1.38,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(
                                    color: Colors.black87,
                                    blurRadius: 12,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Scripture Reference Line
                            Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 2,
                                  color: bgStyle.accent,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    verseRef.toUpperCase(),
                                    style: GoogleFonts.instrumentSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: bgStyle.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 34),

                            Container(
                              height: 1,
                              color: Colors.white.withAlpha(35),
                            ),
                            const SizedBox(height: 12),

                            // Footer Attribution
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.devotional.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.lora(
                                      fontSize: 12.5,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.white.withAlpha(210),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.devotional.theme,
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: bgStyle.accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Scenic Photo Background Picker Strip (Free vs Pro clearly badged)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgSurface.withAlpha(240),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "PICTURE BACKGROUND",
                        style: GoogleFonts.instrumentSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.gold,
                        ),
                      ),
                      Text(
                        state.isPremium
                            ? "All 7 Scenic Photos Unlocked"
                            : "3 Free · 4 Pro Scenic Photos",
                        style: GoogleFonts.instrumentSans(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_photoBackgrounds.length, (idx) {
                        final item = _photoBackgrounds[idx];
                        final isSelected = _selectedBgIndex == idx;
                        final isLocked = item.isProOnly && !state.isPremium;

                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            if (isLocked) {
                              showDialog(
                                context: context,
                                builder: (_) => const PaywallDialog(),
                              );
                            } else {
                              setState(() => _selectedBgIndex = idx);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.gold
                                  : Colors.white.withAlpha(12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.goldLight
                                    : Colors.white12,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isLocked) ...[
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 11,
                                    color: AppColors.goldLight,
                                  ),
                                  const SizedBox(width: 4),
                                ] else ...[
                                  Icon(
                                    Icons.image_rounded,
                                    size: 12,
                                    color: isSelected
                                        ? const Color(0xFF0C0A1A)
                                        : item.accent,
                                  ),
                                  const SizedBox(width: 5),
                                ],
                                Text(
                                  item.name,
                                  style: GoogleFonts.instrumentSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? const Color(0xFF0C0A1A)
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                if (item.isProOnly) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.black.withAlpha(40)
                                          : AppColors.gold.withAlpha(35),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      "PRO",
                                      style: GoogleFonts.instrumentSans(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected
                                            ? const Color(0xFF0C0A1A)
                                            : AppColors.goldLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Bottom Action Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: GoogleFonts.instrumentSans(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: const Color(0xFF0C0A1A),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _isSharing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF0C0A1A),
                            ),
                          )
                        : const Icon(Icons.ios_share_rounded, size: 18),
                    label: Text(
                      _isSharing
                          ? "Preparing Picture..."
                          : "Share Picture Verse",
                      style: GoogleFonts.instrumentSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    onPressed: _isSharing
                        ? null
                        : () => _sharePictureCard(verseText, verseRef),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
