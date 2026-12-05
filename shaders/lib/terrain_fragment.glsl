#include "/lib/atmosphere.glsl"

#define RECEIVE_SHADOWS
#include "/lib/shadows.glsl"

#ifdef TRANSLUCENT_TERRAIN
#include "/lib/water.glsl"
flat in float waterSurface;
#endif

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform int isEyeInWater;
uniform int fogShape;
uniform float fogStart;
uniform float fogEnd;

in vec2 atlasUV;
in vec4 surfaceLight;
in vec3 surfaceViewPosition;
in vec3 surfaceViewNormal;
in float skyLight;

/* RENDERTARGETS: 0 */
out vec4 sceneColor;

void main() {
    vec4 material = texture(gtexture, atlasUV) * surfaceLight;
#ifndef SOLID_TERRAIN
    if (material.a < max(alphaTestRef, 0.0001)) discard;
#endif

    float distanceToSurface = length(surfaceViewPosition);
    float fogDistance = fogShape == 0 ? distanceToSurface
                      : max(length(surfaceViewPosition.xz), abs(surfaceViewPosition.y));
    float vanillaFog = smoothstep(fogStart, max(fogStart + 0.001, fogEnd), fogDistance);
    if (isEyeInWater != 0) {
        sceneColor = vec4(mix(material.rgb, fogColor, vanillaFog), material.a);
        return;
    }

    Atmosphere sky = currentAtmosphere();
    mat3 viewToWorld = mat3(gbufferModelViewInverse);
    vec3 ray = normalize(viewToWorld * surfaceViewPosition);
    vec3 normal = normalize(viewToWorld * surfaceViewNormal);
    vec3 feetPosition = (gbufferModelViewInverse * vec4(surfaceViewPosition, 1.0)).xyz;
    float openSky = smoothstep(0.48, 0.97, skyLight);
    bool sunIsUp = sky.sun.y > 0.0;
    vec3 lightDirection = sunIsUp ? sky.sun : sky.moon;
    float diffuse = max(dot(normal, lightDirection), 0.0);
    float visibility = 1.0;
    if (sky.clearSky > 0.0 && diffuse > 0.0 && openSky > 0.0) {
        visibility = terrainVisibility(feetPosition, normal, diffuse);
    }

    vec3 coolShade = mix(vec3(0.68, 0.79, 1.10), vec3(0.58, 0.72, 0.93), sky.day);
    vec3 ambient = mix(vec3(0.94, 0.98, 1.01), coolShade, sky.clearSky);
    vec3 sunColor = mix(vec3(0.72, 0.70, 0.63), vec3(1.00, 0.56, 0.24), sky.twilight);
    vec3 direct = sunIsUp ? sunColor * smoothstep(0.0, 0.13, sky.sun.y)
                          : vec3(0.17, 0.23, 0.39) * (1.0 - sky.day);
    material.rgb *= mix(vec3(1.0), ambient + direct * diffuse * visibility * sky.clearSky,
                        openSky);

#ifdef TRANSLUCENT_TERRAIN
    if (waterSurface > 0.5) {
        material = waterColor(material, sky, normal, ray, feetPosition, visibility, openSky);
    }
#endif

    vec3 airColor = horizonColor(sky, ray);
    float density = mix(0.0045, 0.0031, sky.clearSky);
    float haze = (1.0 - exp(-density * max(distanceToSurface - 15.0, 0.0))) * openSky;
    float fog = 1.0 - (1.0 - vanillaFog) * (1.0 - haze);
    sceneColor = vec4(mix(material.rgb, airColor, fog), material.a);
}
