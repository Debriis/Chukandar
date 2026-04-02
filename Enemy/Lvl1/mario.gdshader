shader_type canvas_item;

void fragment() {
    float stripe = mod(floor(UV.y * 20.0), 2.0);
    
    vec3 light_red = vec3(1.0, 0, 0);
    vec3 dark_red = vec3(0.95, 0, 0);
    
    vec3 color = mix(dark_red, light_red, stripe);
    COLOR = vec4(color, COLOR.a);
}