#version 330 compatibility

/*
const int colortex0Format = RGBA16F;
*/

uniform sampler2D colortex0;
uniform sampler2D colortex4;

in vec2 screenUV;
out vec4 outputColor;

vec3 colorGrade(vec3 color) {
    float peak = max(color.r, max(color.g, color.b));
    if (peak > 0.78) {
        float shoulder = peak - 0.78;
        color *= (0.78 + shoulder / (1.0 + 1.7 * shoulder)) / peak;
    }
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, 1.12 - 0.13 * smoothstep(0.65, 1.0, luma));
    return max(color * (0.92 + 0.14 * smoothstep(0.14, 0.78, luma)), vec3(0.0));
}

void main() {
    vec3 color = texture(colortex0, screenUV).rgb;
    color = colorGrade(color + 0.27 * texture(colortex4, screenUV).rgb);
    float dither = fract(dot(gl_FragCoord.xy, vec2(0.7548777, 0.5698403))) - 0.5;
    outputColor = vec4(clamp(color + dither / 255.0, 0.0, 1.0), 1.0);
}
