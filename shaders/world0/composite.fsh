#version 330 compatibility

/*
const int colortex4Format = RGBA16F;
*/

uniform sampler2D colortex0;

in vec2 screenUV;

/* RENDERTARGETS: 4 */
out vec4 bloomColor;

const vec2 innerOffsets[8] = vec2[8](
    vec2(1.000000000, 0.0),
    vec2(0.707106781, 0.707106781),
    vec2(0.0, 1.000000000),
    vec2(-0.707106781, 0.707106781),
    vec2(-1.000000000, 0.0),
    vec2(-0.707106781, -0.707106781),
    vec2(0.0, -1.000000000),
    vec2(0.707106781, -0.707106781)
);
const vec2 outerOffsets[8] = vec2[8](
    vec2(0.923879533, 0.382683432),
    vec2(0.382683432, 0.923879533),
    vec2(-0.382683432, 0.923879533),
    vec2(-0.923879533, 0.382683432),
    vec2(-0.923879533, -0.382683432),
    vec2(-0.382683432, -0.923879533),
    vec2(0.382683432, -0.923879533),
    vec2(0.923879533, -0.382683432)
);

vec3 brightColor(vec2 uv) {
    vec3 color = texture(colortex0, clamp(uv, vec2(0.0), vec2(1.0))).rgb;
    float peak = max(color.r, max(color.g, color.b));
    return color * smoothstep(0.95, 1.55, peak);
}

void main() {
    // Keep the 1.1.0 ring radii in full-resolution pixels.
    vec2 texel = 1.0 / vec2(textureSize(colortex0, 0));
    vec3 glow = vec3(0.0);
    for (int index = 0; index < 8; ++index) {
        glow += brightColor(screenUV + innerOffsets[index] * texel * 6.0) * 0.079;
        glow += brightColor(screenUV + outerOffsets[index] * texel * 19.0) * 0.046;
    }
    bloomColor = vec4(glow, 1.0);
}
