uniform sampler2D lightmap;

out vec2 atlasUV;
out vec4 surfaceLight;
out vec3 surfaceViewPosition;
out vec3 surfaceViewNormal;
out float skyLight;

#ifdef TRANSLUCENT_TERRAIN
in vec4 mc_Entity;
flat out float waterSurface;
#endif

void main() {
    vec4 viewPosition = gl_ModelViewMatrix * gl_Vertex;
    gl_Position = gl_ProjectionMatrix * viewPosition;
    atlasUV = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vec2 lightUV = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    surfaceLight = vec4(gl_Color.rgb * texture(lightmap, lightUV).rgb, gl_Color.a);
    surfaceViewPosition = viewPosition.xyz;
    surfaceViewNormal = gl_NormalMatrix * gl_Normal;
    skyLight = clamp((lightUV.y - 0.03125) / 0.9375, 0.0, 1.0);

#ifdef TRANSLUCENT_TERRAIN
    waterSurface = float(mc_Entity.x == 10001.0);
#endif
}
