uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 fogColor;
uniform vec3 skyColor;
uniform float rainStrength;

struct Atmosphere {
    vec3 sun;
    vec3 moon;
    float day;
    float twilight;
    float clearSky;
};

Atmosphere currentAtmosphere() {
    Atmosphere sky;
    mat3 viewToWorld = mat3(gbufferModelViewInverse);
    sky.sun = normalize(viewToWorld * sunPosition);
    sky.moon = normalize(viewToWorld * moonPosition);
    sky.day = smoothstep(-0.17, 0.16, sky.sun.y);
    sky.twilight = smoothstep(-0.22, -0.06, sky.sun.y)
                 * (1.0 - smoothstep(0.05, 0.41, sky.sun.y));
    sky.clearSky = 1.0 - rainStrength;
    return sky;
}

vec3 horizonColor(Atmosphere sky, vec3 ray) {
    vec3 dayHorizon = mix(vec3(0.52, 0.77, 0.93), fogColor, 0.38);
    vec3 nightHorizon = mix(vec3(0.085, 0.125, 0.235), fogColor, 0.34);
    float sunSide = max(dot(ray, sky.sun), 0.0);
    vec3 twilightHorizon = mix(vec3(0.38, 0.26, 0.48),
                              vec3(1.00, 0.46, 0.20), pow(sunSide, 2.0));
    vec3 horizon = mix(nightHorizon, dayHorizon, sky.day);
    horizon = mix(horizon, twilightHorizon, sky.twilight * 0.88);
    vec3 overcast = mix(vec3(0.07, 0.09, 0.16), vec3(0.57, 0.67, 0.74), sky.day);
    return mix(overcast, horizon, sky.clearSky);
}

vec3 skyRadiance(Atmosphere sky, vec3 ray) {
    float altitude = clamp(ray.y, 0.0, 1.0);
    float gradient = smoothstep(0.0, 0.79, pow(altitude, 0.68));
    vec3 clearZenith = mix(vec3(0.11, 0.32, 0.64), skyColor, 0.24);
    vec3 zenith = mix(vec3(0.022, 0.038, 0.11), clearZenith, sky.day);
    zenith = mix(zenith, vec3(0.17, 0.20, 0.43), sky.twilight * 0.82);
    zenith = mix(mix(vec3(0.035, 0.052, 0.10), vec3(0.35, 0.45, 0.54), sky.day),
                 zenith, sky.clearSky);
    vec3 color = mix(horizonColor(sky, ray), zenith, gradient);

    float towardSun = max(dot(ray, sky.sun), 0.0);
    float sunVisible = smoothstep(-0.10, 0.025, sky.sun.y) * sky.clearSky;
    vec3 glowColor = mix(vec3(0.57, 0.73, 1.00), vec3(1.00, 0.50, 0.20), sky.twilight);
    float glow = 0.24 * pow(towardSun, 8.0) + 0.62 * pow(towardSun, 64.0)
               + 1.20 * pow(towardSun, 350.0);
    color += glowColor * glow * sunVisible;

    float towardMoon = max(dot(ray, sky.moon), 0.0);
    color += vec3(0.14, 0.24, 0.45) * pow(towardMoon, 36.0)
           * (1.0 - sky.day) * sky.clearSky;
    return color;
}
