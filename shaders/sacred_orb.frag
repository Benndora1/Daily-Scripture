#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uColor;
uniform float uIntensity;

out vec4 fragColor;

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  vec2 uv = (fragCoord - 0.5 * uSize) / min(uSize.x, uSize.y);
  float dist = length(uv);
  float angle = atan(uv.y, uv.x);

  // Sacred harmonic ripples & breathing light waves
  float wave1 = sin(dist * 18.0 - uTime * 2.4 + sin(angle * 3.0 + uTime * 0.8) * 0.65);
  float wave2 = cos(dist * 11.0 - uTime * 1.5 - cos(angle * 4.0 - uTime * 0.6) * 0.5);
  float combinedWave = (wave1 * 0.55 + wave2 * 0.45) * 0.5 + 0.5;

  // Soft radial core + luminous outer corona
  float coreGlow = smoothstep(0.48, 0.02, dist);
  float coronaRing = smoothstep(0.49, 0.36, dist) * smoothstep(0.18, 0.38, dist);
  float outerHalo = smoothstep(0.50, 0.22, dist) * 0.45;

  // Shimmering sacred rays
  float rays = pow(0.5 + 0.5 * sin(angle * 6.0 + uTime * 0.9), 3.0) * outerHalo * uIntensity;

  vec3 highlight = mix(uColor, vec3(1.0, 0.97, 0.88), 0.42);
  vec3 col = mix(uColor * 0.55, highlight, combinedWave * 0.65 + coreGlow * 0.55);

  float alpha = clamp(
    coreGlow * (0.42 + 0.28 * uIntensity) +
    coronaRing * combinedWave * (0.35 + 0.35 * uIntensity) +
    rays * 0.28,
    0.0,
    0.92
  );

  // Premultiplied alpha output for Flutter Impeller
  fragColor = vec4(col * alpha, alpha);
}
