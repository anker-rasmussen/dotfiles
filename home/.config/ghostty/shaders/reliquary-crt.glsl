// reliquary CRT: scanlines, static grain, edge chroma split, vignette.
// Ghostty custom-shader (shadertoy conventions). Static on purpose: no iTime,
// so the terminal only redraws when its content changes.
float hash(vec2 p) {
    p = fract(p * vec2(443.897, 441.423));
    p += dot(p, p.yx + 19.19);
    return fract((p.x + p.y) * p.x);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 d = uv - 0.5;
    float r2 = dot(d, d);
    vec2 off = d * r2 * 0.006;

    vec4 base = texture(iChannel0, uv);
    vec3 col = vec3(texture(iChannel0, uv + off).r, base.g, texture(iChannel0, uv - off).b);

    col *= 0.93 + 0.07 * step(1.0, mod(fragCoord.y, 3.0));   // scanlines
    col += (hash(floor(fragCoord)) - 0.5) * 0.04;             // grain
    col *= 1.0 - r2 * 0.45;                                    // vignette
    fragColor = vec4(col, base.a);
}
