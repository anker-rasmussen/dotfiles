#version 300 es
// RELIQUARY live CRT: the static shader plus moving grain, a slow roll bar
// and rare signal tears. Uses time, so the compositor redraws every frame:
// fine on AC, expensive on battery.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform float time;
out vec4 fragColor;

float hash(vec2 p) {
    p = fract(p * vec2(443.897, 441.423));
    p += dot(p, p.yx + 19.19);
    return fract((p.x + p.y) * p.x);
}

void main() {
    vec2 uv = v_texcoord;
    vec2 res = vec2(textureSize(tex, 0));

    // signal tear: a thin band shifts sideways for a few frames now and then
    float slot = floor(time * 6.0);
    float tear = step(0.985, hash(vec2(slot, 7.0)));
    float bandY = hash(vec2(slot, 3.0));
    float inBand = step(abs(uv.y - bandY), 0.012);
    uv.x += tear * inBand * (hash(vec2(slot, 11.0)) - 0.5) * 0.04;

    vec2 px = uv * res;
    vec2 d = uv - 0.5;
    float r2 = dot(d, d);
    vec2 off = d * r2 * 0.004 + vec2(tear * inBand * 0.003, 0.0);

    vec4 base = texture(tex, uv);
    vec3 col = vec3(texture(tex, uv + off).r, base.g, texture(tex, uv - off).b);

    col *= 0.94 + 0.06 * step(1.0, mod(px.y, 3.0));
    col += (hash(floor(px) + fract(time) * 97.0) - 0.5) * 0.045;
    float roll = fract(uv.y * 0.6 - time * 0.07);
    col *= 0.985 + 0.03 * smoothstep(0.0, 0.08, roll) * smoothstep(0.16, 0.08, roll);
    col *= 1.0 - r2 * 0.40;
    col = max(col - 0.012, 0.0) * 1.012;
    fragColor = vec4(col, base.a);
}
