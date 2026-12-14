shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 inactive_color : source_color = vec4(0.08, 0.58, 0.92, 1.0);
uniform float pulse_rate = 1.45;
uniform float scan_flash = 0.0;

void fragment() {
    float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
    float fresnel = pow(1.0 - facing, 3.0);
    float pulse = 0.65 + 0.35 * sin(TIME * pulse_rate);

    ALBEDO = inactive_color.rgb * 0.62;
    METALLIC = 0.28;
    ROUGHNESS = 0.2;
    EMISSION = inactive_color.rgb * (0.3 + fresnel * 1.6 + pulse * 0.35 + scan_flash * 1.8);
}
