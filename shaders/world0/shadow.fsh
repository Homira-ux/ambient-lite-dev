#version 330 compatibility

uniform sampler2D gtexture;
uniform float alphaTestRef;

in vec2 shadowUV;
in float vertexAlpha;

void main() {
    float opacity = texture(gtexture, shadowUV).a * vertexAlpha;
    if (opacity < max(alphaTestRef, 0.1)) discard;
}
