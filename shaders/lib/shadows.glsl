const int shadowMapResolution = 1024;
const float shadowDistance = 96.0;
const float sunPathRotation = 28.0;
const float shadowDistanceRenderMul = 1.0;
const bool shadowHardwareFiltering = true;

vec3 distortShadow(vec3 clipPosition) {
    float scale = 0.84 + 0.30 * length(clipPosition.xy);
    return vec3(clipPosition.xy / scale, clipPosition.z * 0.62);
}

#ifdef RECEIVE_SHADOWS
uniform sampler2DShadow shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

float terrainVisibility(vec3 feetPosition, vec3 normal, float alignment) {
    float normalBias = mix(0.13, 0.045, clamp(alignment, 0.0, 1.0));
    vec4 clip = shadowProjection * shadowModelView * vec4(feetPosition + normal * normalBias, 1.0);
    vec3 mapPosition = distortShadow(clip.xyz / clip.w) * 0.5 + 0.5;
    if (any(lessThan(mapPosition, vec3(0.002))) || any(greaterThan(mapPosition, vec3(0.998)))) {
        return 1.0;
    }

    float distanceFade = smoothstep(68.0, 92.0, length(feetPosition.xz));
    float edge = max(abs(mapPosition.x - 0.5), abs(mapPosition.y - 0.5));
    float edgeFade = smoothstep(0.42, 0.49, edge);
    float fade = max(distanceFade, edgeFade);
    if (fade >= 1.0) return 1.0;

    float texel = 0.75 / float(shadowMapResolution);
    vec2 offset = vec2(texel, -texel);
    float compareDepth = mapPosition.z - 0.00032;
    float visibility = texture(shadowtex0, vec3(mapPosition.xy + offset.xx, compareDepth))
                     + texture(shadowtex0, vec3(mapPosition.xy + offset.xy, compareDepth))
                     + texture(shadowtex0, vec3(mapPosition.xy + offset.yx, compareDepth))
                     + texture(shadowtex0, vec3(mapPosition.xy + offset.yy, compareDepth));
    return mix(0.25 * visibility, 1.0, fade);
}
#endif
