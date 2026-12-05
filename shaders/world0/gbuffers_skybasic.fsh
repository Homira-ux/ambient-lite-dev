#version 330 compatibility
#include "/lib/atmosphere.glsl"

uniform int renderStage;
uniform int isEyeInWater;

in vec4 vertexColor;
in vec3 viewRay;

/* RENDERTARGETS: 0 */
out vec4 sceneColor;

void main() {
    sceneColor = vertexColor;
    if (isEyeInWater == 0) {
        if (renderStage == MC_RENDER_STAGE_SKY) {
            vec3 ray = normalize(mat3(gbufferModelViewInverse) * viewRay);
            sceneColor = vec4(skyRadiance(currentAtmosphere(), ray), vertexColor.a);
        } else if (renderStage == MC_RENDER_STAGE_SUNSET) {
            discard;
        }
    }
}
