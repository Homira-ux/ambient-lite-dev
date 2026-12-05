#version 330 compatibility

uniform sampler2D gtexture;

in vec2 atlasUV;
in vec4 weatherLight;

/* RENDERTARGETS: 0 */
out vec4 sceneColor;

void main() {
    vec4 material = texture(gtexture, atlasUV);
    float rain = smoothstep(0.03, 0.22, material.b - material.r);
    vec3 lit = material.rgb * weatherLight.rgb;
    float luma = dot(lit, vec3(0.2126, 0.7152, 0.0722));
    vec3 softRain = mix(lit, luma * vec3(0.90, 1.01, 1.13), 0.70);
    sceneColor = vec4(mix(lit, softRain, rain),
                      material.a * weatherLight.a * mix(1.0, 0.69, rain));
}
