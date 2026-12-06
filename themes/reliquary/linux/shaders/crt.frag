#version 300 es
// RELIQUARY static CRT: scanlines, fixed grain, edge chroma split, vignette.
// No time uniform, so Hyprland only repaints damaged regions as usual.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

float hash(vec2 p) {
    p = fract(p * vec2(443.897, 441.423));
    p += dot(p, p.yx + 19.19);
    return fract((p.x + p.y) * p.x);
}

void main() {
    vec2 uv = v_texcoord;
    vec2 res = vec2(textureSize(tex, 0));
    vec2 px = uv * res;
    vec2 d = uv - 0.5;
    float r2 = dot(d, d);
    vec2 off = d * r2 * 0.004;

    vec4 base = texture(tex, uv);
    vec3 col = vec3(texture(tex, uv + off).r, base.g, texture(tex, uv - off).b);

    col *= 0.94 + 0.06 * step(1.0, mod(px.y, 3.0));   // scanline every 3rd row
    col += (hash(floor(px)) - 0.5) * 0.035;            // grain
    col *= 1.0 - r2 * 0.40;                             // vignette
    col = max(col - 0.012, 0.0) * 1.012;               // crush the blacks a touch
    fragColor = vec4(col, base.a);
}
