#version 300 es
// {{LABEL}} screen shader (rendered from linux/tpl/shaders/screen.frag.tpl).
// LIVE 0: static, Hyprland repaints only damage. LIVE 1: uses time, so the
// compositor redraws every frame (moving grain, roll bar, signal tears).
precision highp float;
#define LIVE 0
#define MONO {{SH_MONO}}
in vec2 v_texcoord;
uniform sampler2D tex;
#if LIVE
uniform float time;
#endif
out vec4 fragColor;

const float SCAN   = {{SH_SCAN}};
const float GRAIN  = {{SH_GRAIN}};
const float VIGN   = {{SH_VIGN}};
const float CHROMA = {{SH_CHROMA}};
const float GLOW   = {{SH_GLOW}};
const vec3  TINT   = vec3({{SH_TINT}});

float hash(vec2 p) {
    p = fract(p * vec2(443.897, 441.423));
    p += dot(p, p.yx + 19.19);
    return fract((p.x + p.y) * p.x);
}

void main() {
    vec2 uv = v_texcoord;
    vec2 res = vec2(textureSize(tex, 0));
    float t = 0.0;
    float tearShift = 0.0;
#if LIVE
    t = time;
    float slot = floor(t * 6.0);
    float tear = step(0.985, hash(vec2(slot, 7.0)));
    float inBand = step(abs(uv.y - hash(vec2(slot, 3.0))), 0.012);
    tearShift = tear * inBand;
    uv.x += tearShift * (hash(vec2(slot, 11.0)) - 0.5) * 0.04;
#endif
    vec2 d = uv - 0.5;
    float r2 = dot(d, d);

    vec4 base = texture(tex, uv);
    vec3 col = base.rgb;
    if (CHROMA > 0.0 || tearShift > 0.0) {
        vec2 off = d * r2 * CHROMA + vec2(tearShift * 0.003, 0.0);
        col = vec3(texture(tex, uv + off).r, base.g, texture(tex, uv - off).b);
    }
    if (GLOW > 0.0) {
        vec2 o = 1.5 / res;
        vec3 b = (texture(tex, uv + vec2(o.x, 0.0)).rgb + texture(tex, uv - vec2(o.x, 0.0)).rgb
                + texture(tex, uv + vec2(0.0, o.y)).rgb + texture(tex, uv - vec2(0.0, o.y)).rgb) * 0.25;
        col = max(col, b * 0.85) + b * GLOW * 0.2;
    }
#if MONO
    float l = dot(col, vec3(0.299, 0.587, 0.114));
    col = TINT * pow(l, 0.9) * 1.08 + vec3(0.0, 0.012, 0.004);
#else
    col *= TINT;
#endif
    vec2 px = uv * res;
    if (SCAN > 0.0) col *= 1.0 - SCAN + SCAN * step(1.0, mod(px.y, 3.0));
    if (GRAIN > 0.0) col += (hash(floor(px) + fract(t) * 97.0) - 0.5) * GRAIN;
#if LIVE
    float roll = fract(uv.y * 0.6 - t * 0.07);
    col *= 0.985 + 0.03 * smoothstep(0.0, 0.08, roll) * smoothstep(0.16, 0.08, roll);
#endif
    if (VIGN > 0.0) col *= 1.0 - r2 * VIGN;
    fragColor = vec4(col, base.a);
}
