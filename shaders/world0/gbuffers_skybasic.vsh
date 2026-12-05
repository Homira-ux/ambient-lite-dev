#version 330 compatibility

out vec4 vertexColor;
out vec3 viewRay;

void main() {
    gl_Position = ftransform();
    vertexColor = gl_Color;
    viewRay = (gl_ModelViewMatrix * gl_Vertex).xyz;
}
