import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Impeller GPU-accelerated Sacred Breathing Orb widget backed by
/// `shaders/sacred_orb.frag` (`FragmentProgram`) with a 120fps ticker
/// and seamless procedural canvas fallback.
class SacredOrbShaderWidget extends StatefulWidget {
  final Color phaseColor;
  final double scale;
  final bool isActive;
  final double size;
  final String? semanticLabel;
  final Widget child;

  const SacredOrbShaderWidget({
    super.key,
    required this.phaseColor,
    required this.scale,
    required this.isActive,
    this.size = 165,
    this.semanticLabel,
    required this.child,
  });

  @override
  State<SacredOrbShaderWidget> createState() => _SacredOrbShaderWidgetState();
}

class _SacredOrbShaderWidgetState extends State<SacredOrbShaderWidget>
    with SingleTickerProviderStateMixin {
  static ui.FragmentProgram? _cachedProgram;
  ui.FragmentShader? _shader;
  late final Ticker _ticker;
  double _time = 0.0;

  @override
  void initState() {
    super.initState();
    _loadShader();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      setState(() {
        _time = elapsed.inMicroseconds / 1000000.0;
      });
    })..start();
  }

  Future<void> _loadShader() async {
    try {
      _cachedProgram ??= await ui.FragmentProgram.fromAsset(
        'shaders/sacred_orb.frag',
      );
      if (mounted && _cachedProgram != null) {
        setState(() {
          _shader = _cachedProgram!.fragmentShader();
        });
      }
    } catch (_) {
      // Fallback procedural aura painter is used automatically when shader asset is unavailable.
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerSize = widget.size * 0.72;
    return Semantics(
      label: widget.semanticLabel ??
          (widget.isActive
              ? 'Guided breathing orb active'
              : 'Guided breathing orb, tap to begin'),
      liveRegion: widget.isActive,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer GPU Impeller Shader / Procedural Aura Halo
          AnimatedScale(
            scale: widget.scale * 1.12,
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeInOutCubic,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: widget.phaseColor),
              duration: const Duration(milliseconds: 650),
              builder: (context, animatedColor, _) {
                final activeColor = animatedColor ?? widget.phaseColor;
                return CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _SacredOrbShaderPainter(
                    shader: _shader,
                    time: _time,
                    color: activeColor,
                    intensity: widget.isActive ? 1.0 : 0.42,
                  ),
                );
              },
            ),
          ),

          // Inner Luminous Core Container
          AnimatedScale(
            scale: widget.scale,
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeInOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 550),
              width: innerSize,
              height: innerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    widget.phaseColor.withAlpha(150),
                    widget.phaseColor.withAlpha(42),
                  ],
                ),
                border: Border.all(
                  color: widget.phaseColor,
                  width: 2.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.phaseColor.withAlpha(95),
                    blurRadius: 30,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Center(child: widget.child),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SacredOrbShaderPainter extends CustomPainter {
  final ui.FragmentShader? shader;
  final double time;
  final Color color;
  final double intensity;

  _SacredOrbShaderPainter({
    required this.shader,
    required this.time,
    required this.color,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final activeShader = shader;
    if (activeShader != null) {
      activeShader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, time)
        ..setFloat(3, color.r)
        ..setFloat(4, color.g)
        ..setFloat(5, color.b)
        ..setFloat(6, intensity);

      final paint = Paint()..shader = activeShader;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
        paint,
      );
      return;
    }

    // Smooth procedural fallback ripples
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.46;
    for (int i = 0; i < 3; i++) {
      final phase = (time * 0.55 + i * 0.33) % 1.0;
      final radius = maxRadius * (0.62 + phase * 0.38);
      final alpha = ((1.0 - phase) * 85 * intensity).round().clamp(0, 255);
      final ringPaint = Paint()
        ..color = color.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8 + math.sin(time * 2 + i) * 0.6;
      canvas.drawCircle(center, radius, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SacredOrbShaderPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.color != color ||
        oldDelegate.intensity != intensity ||
        oldDelegate.shader != shader;
  }
}
