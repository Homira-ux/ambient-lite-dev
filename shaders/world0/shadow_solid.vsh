#version 330 compatibility
#include "/lib/shadows.glsl"

uniform float rainStrength;

void main() {
    if (rainStrength >= 1.0) {
        gl_Position = vec4(3.0, 3.0, 0.0, 1.0);
        return;
    }
    gl_Position = ftransform();
    gl_Position.xyz = distortShadow(gl_Position.xyz / gl_Position.w) * gl_Position.w;
}
