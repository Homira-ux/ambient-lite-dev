uniform vec3 cameraPosition;
uniform float frameTimeCounter;

vec3 rippleNormal(vec3 normal, vec3 feetPosition, float daylight) {
    vec2 position = feetPosition.xz + cameraPosition.xz;
    vec2 first = vec2(0.92, 0.39);
    vec2 second = vec2(-0.47, 0.88);
    vec2 third = vec2(0.20, 0.98);
    float time = frameTimeCounter;
    float longSwell = sin(dot(position, vec2(0.41, 0.63)) - time * 0.42);
    float crossSwell = sin(dot(position, vec2(-0.74, 0.34)) + time * 0.53);
    float detail = 1.0 - smoothstep(36.0, 125.0, length(feetPosition.xz));

    vec2 slopes = 0.064 * first * cos(dot(position, first) * 2.2 - time * 1.8 + 1.30 * crossSwell)
                + 0.048 * second * cos(dot(position, second) * 4.1 + time * 2.6 + 0.88 * longSwell)
                + 0.023 * third * cos(dot(position, third) * 7.7 - time * 3.2 + 1.11 * crossSwell) * detail;
    float strength = mix(0.65, 1.0, daylight) * mix(1.0, 1.38, rainStrength);
    return normalize(normal + vec3(slopes.x, 0.0, slopes.y) * strength * abs(normal.y));
}

vec4 waterColor(vec4 material, Atmosphere sky, vec3 normal, vec3 ray,
                vec3 feetPosition, float visibility, float skyLight) {
    vec3 waterNormal = rippleNormal(normal, feetPosition, sky.day);
    float angle = 1.0 - clamp(dot(waterNormal, -ray), 0.0, 1.0);
    float fresnel = 0.07 + 0.69 * pow(angle, 4.0);
    vec3 reflectedRay = reflect(ray, waterNormal);
    vec3 reflection = skyRadiance(sky, reflectedRay);

    vec3 dayWater = material.rgb * vec3(0.69, 1.07, 1.04) + vec3(0.003, 0.031, 0.037);
    float waterLuma = dot(material.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 nightWater = mix(waterLuma * vec3(0.57, 0.80, 1.16), material.rgb, 0.24) * 0.83;
    vec3 waterTint = mix(nightWater, dayWater, sky.day);
    vec3 color = mix(waterTint, reflection, fresnel * mix(0.10, 0.77, skyLight));

    float highlight = max(dot(reflectedRay, sky.sun), 0.0);
    float glitter = pow(highlight, 80.0) * 1.72 + pow(highlight, 24.0) * 0.28;
    vec3 shimmer = mix(vec3(1.00, 0.91, 0.69), vec3(1.00, 0.53, 0.23), sky.twilight);
    color += shimmer * glitter * visibility * sky.clearSky * skyLight
           * smoothstep(-0.03, 0.09, sky.sun.y);

    float moonReflection = pow(max(dot(reflectedRay, sky.moon), 0.0), 52.0);
    color += moonReflection * vec3(0.12, 0.19, 0.29) * visibility * sky.clearSky * (1.0 - sky.day);
    float alpha = mix(material.a, min(material.a + 0.38, 0.91), fresnel);
    return vec4(color, alpha);
}
