#version 460 core

// The air of the home sky: its colours, clouds lit by the sun or the moon,
// shafts of light, haze over the land and the Milky Way. It is painted small
// and stretched, as nothing in it has a sharp edge. The sun, the moon, the
// stars and the land are drawn over it.

#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;     // in logical pixels, like every other length
uniform float uScale;   // painted pixels in one logical pixel
uniform float uHorizon; // height of the horizon
uniform float uTime;    // seconds of wind
uniform float uDrift;   // how far the hours have carried the clouds
uniform vec2 uSeed;     // each day has its own clouds
uniform float uCover;   // from few clouds, 0, to many, 1
uniform vec2 uSun;
uniform float uSunPower;
uniform vec2 uMoon;
uniform float uMoonPower;
uniform float uWarm;    // 1 with the sun on the horizon
uniform float uDark;    // 1 in the deep of night
uniform vec2 uPole;     // what the stars turn around
uniform float uTurn;    // how far they have turned
uniform vec4 uHeader;   // the text at the top: left, top, right, bottom
uniform vec4 uFigure;   // the countdown
uniform vec3 uTop;
uniform vec3 uMiddle;
uniform vec3 uLow;
uniform vec3 uLight;    // sunlight
uniform vec3 uCloudLit;
uniform vec3 uCloudShade;

out vec4 fragColor;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
             f.y);
}

const mat2 kTurn = mat2(0.8, 0.6, -0.6, 0.8);

float layers3(vec2 p) {
  float v = 0.5 * noise(p);
  p = kTurn * p * 2.03 + 7.1;
  v += 0.25 * noise(p);
  p = kTurn * p * 2.01 + 3.7;
  v += 0.125 * noise(p);
  return v / 0.875;
}

float layers5(vec2 p) {
  float v = 0.5 * noise(p);
  p = kTurn * p * 2.03 + 7.1;
  v += 0.25 * noise(p);
  p = kTurn * p * 2.01 + 3.7;
  v += 0.125 * noise(p);
  p = kTurn * p * 2.02 + 9.2;
  v += 0.0625 * noise(p);
  p = kTurn * p * 2.04 + 1.3;
  v += 0.03125 * noise(p);
  return v / 0.96875;
}

vec3 toLinear(vec3 c) {
  return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)),
             step(vec3(0.04045), c));
}

vec3 toScreen(vec3 c) {
  return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055,
             step(vec3(0.0031308), c));
}

// How close to the words, from 1 on them to 0. The figure is a soft oval, and
// under the header the shade thins out slowly, so neither leaves an edge.
float wordsAt(vec2 p) {
  float header = 1.0 - smoothstep(uHeader.w - 2.0, uHeader.w + 66.0, p.y);
  vec2 middle = (uFigure.xy + uFigure.zw) * 0.5;
  vec2 half_ = (uFigure.zw - uFigure.xy) * 0.5;
  vec2 d = abs(p - middle) / half_;
  float oval = pow(pow(d.x, 3.0) + pow(d.y, 3.0), 1.0 / 3.0);
  float figure = 1.0 - smoothstep(0.95, 1.9, oval);
  return max(header, figure);
}

vec3 addLight(vec3 color, vec3 light, float amount) {
  return 1.0 - (1.0 - color) * (1.0 - light * clamp(amount, 0.0, 1.0));
}

void main() {
  vec2 p = FlutterFragCoord().xy / uScale;
  float down = p.y / uSize.y;
  vec3 color = down < 0.55 ? mix(uTop, uMiddle, down / 0.55)
                           : mix(uMiddle, uLow, (down - 0.55) / 0.45);
  vec3 plain = color;
  float words = wordsAt(p);
  float up = clamp((uHorizon - p.y) / uHorizon, 0.0, 1.0);

  // The Milky Way, with its dark lanes, turning with the stars.
  if (uDark > 0.02) {
    vec2 q = p - uPole;
    float c = cos(uTurn);
    float s = sin(uTurn);
    q = vec2(q.x * c - q.y * s, q.x * s + q.y * c);
    float across = (q.y + 0.35 * q.x - uSize.x * 0.42) / (uSize.x * 0.17);
    float band = exp(-across * across);
    float dust = layers5(q * 0.021 + 3.0);
    float lane = smoothstep(0.36, 0.62, layers5(q * 0.034 + 17.0));
    float shine = band * (0.25 + smoothstep(0.3, 0.75, dust)) * mix(0.35, 1.0, lane);
    float grain = pow(noise(q * 1.1), 9.0) * band;
    color += (vec3(0.30, 0.34, 0.62) * shine * 0.34 +
              vec3(0.85, 0.85, 1.0) * grain * 0.5) *
             uDark * smoothstep(0.02, 0.4, up) * (1.0 - 0.55 * uMoonPower);
  }

  // Light around the sun and, on the horizon, along the land.
  vec2 toSun = uSun - p;
  float far = length(toSun);
  float near = exp(-far / 26.0) * 0.6 + exp(-far / (uSize.x * 0.24)) * 0.42;
  vec2 low = vec2(toSun.x / (uSize.x * 0.62), (p.y - uHorizon) / (uSize.x * 0.13));
  float along = exp(-dot(low, low)) * uWarm * 0.5;
  color = addLight(color, uLight, (near + along) * uSunPower);

  // Clouds on a flat ceiling, so they crowd together towards the horizon.
  float depth = 1.0 / (up * 1.5 + 0.24);
  vec2 sky = vec2((p.x / uSize.x - 0.5) * depth * 1.9, depth * 1.5);
  vec2 wind = vec2(uTime * 0.012 + uDrift, uTime * 0.002 + uDrift * 0.16);
  vec2 at = sky + wind + uSeed;
  vec2 swirl = vec2(layers3(at * 0.9), layers3(at * 0.9 + 5.2));
  vec2 puff = at * 1.25 + swirl * 0.9 + uTime * 0.004;
  float body = layers5(puff);
  float edge = mix(0.64, 0.43, uCover) + 0.05 * uDark;
  float cloud = smoothstep(edge, edge + 0.26, body) * smoothstep(0.0, 0.16, up);
  bool isSunny = uSunPower > uMoonPower * 0.35;
  vec2 toLight = isSunny ? toSun : uMoon - p;
  float lightFar = length(toLight);
  // Thinner towards the light means that side is lit.
  float beyond = layers5(puff + normalize(toLight + 0.001) * 0.2);
  float lit = clamp((body - beyond) * 3.2 + 0.5, 0.0, 1.0);
  vec3 cloudColor = mix(uCloudShade, uCloudLit, lit);

  // High ice clouds, drawn out by the wind.
  vec2 high = vec2(at.x * 0.55 - uTime * 0.006, at.y * 2.6) + swirl.yx * 0.8;
  float thin = smoothstep(0.5, 0.86, layers3(high + 31.0)) * smoothstep(0.1, 0.5, up);
  color = mix(color, uCloudLit, thin * 0.26 * (1.0 - uDark * 0.7));

  // Shafts of light that fan out from the sun and fade where clouds stop them.
  if (uSunPower > 0.01) {
    vec2 way = -toSun / max(far, 0.001);
    float shaft = noise(way * 5.0 + uTime * 0.05) * 0.6 +
                  noise(way * 12.0 - uTime * 0.07 + 4.0) * 0.4;
    shaft = smoothstep(0.42, 0.86, shaft) * exp(-far / (uSize.x * 0.36));
    shaft *= smoothstep(10.0, 34.0, far) * (1.0 - 0.6 * cloud);
    color = addLight(color, uLight, shaft * uSunPower * (0.34 + 0.3 * uWarm));
  }
  color = mix(color, cloudColor, cloud * mix(0.82, 0.46, uDark));
  // The bright rim of a cloud in front of the light.
  float rim = cloud * (1.0 - cloud) * 4.0 * exp(-lightFar / (uSize.x * 0.2));
  color = addLight(color, isSunny ? uLight : vec3(0.86, 0.9, 1.0),
                   rim * 0.55 * (isSunny ? uSunPower : uMoonPower * 0.7));

  // Moonlight, with the faint ring that ice crystals make.
  if (uMoonPower > 0.01) {
    float d = length(uMoon - p);
    float halo = exp(-d / 15.0) * 0.45 + exp(-d / 62.0) * 0.26;
    float ring = exp(-pow((d - 62.0) / 5.0, 2.0)) * 0.07;
    color = addLight(color, vec3(0.80, 0.86, 1.0), (halo + ring) * uMoonPower);
  }

  // Haze over the land.
  float haze = smoothstep(0.2, 0.0, up) * (0.45 + 0.55 * layers3(vec2(p.x * 0.012 + uTime * 0.03, p.y * 0.05)));
  color = mix(color, mix(uLow, uCloudLit, 0.35), haze * 0.4);

  // White text stays readable: behind it the light gives way to the plain sky,
  // which is never brighter than WCAG AA allows. Light adds up in linear
  // space, so the way back to the plain colour can be found exactly.
  vec3 linear = toLinear(clamp(mix(color, plain, words * 0.45), 0.0, 1.0));
  vec3 ground = toLinear(plain);
  const vec3 kBright = vec3(0.2126, 0.7152, 0.0722);
  float bright = dot(linear, kBright);
  float base = dot(ground, kBright);
  float most = mix(0.66, 0.172, words);
  float room = max(most - base, 0.0);
  float extra = bright - base;
  if (extra > 0.0) {
    linear = ground + (linear - ground) * (room / (room + extra * mix(0.35, 1.0, words)));
  }
  float rest = dot(linear, kBright);
  if (rest > most) linear *= most / rest;
  color = toScreen(linear);

  // Hides the steps between dark colours.
  color += (hash(p * 1.7 + 0.31) - 0.5) / 255.0;
  fragColor = vec4(color, 1.0);
}
