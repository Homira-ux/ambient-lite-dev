#version 330 compatibility

uniform sampler2D lightmap;

out vec2 atlasUV;
out vec4 weatherLight;

void main() {
    gl_Position = ftransform();
    atlasUV = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vec2 lightUV = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    weatherLight = vec4(gl_Color.rgb * texture(lightmap, lightUV).rgb, gl_Color.a);
}
