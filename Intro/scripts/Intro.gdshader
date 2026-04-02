shader_type canvas_item;

void fragment() {
    // Alternating dark/light grey stripes
    float stripe = mod(floor(UV.y * 20.0), 2.0);
    vec3 light_grey = vec3(0.65, 0.65, 0.65);
    vec3 dark_grey = vec3(0.45, 0.45, 0.45);
    vec3 color = mix(dark_grey, light_grey, stripe);
    COLOR = vec4(color, COLOR.a);
}