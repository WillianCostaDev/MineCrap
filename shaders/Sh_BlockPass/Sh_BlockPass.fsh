varying vec2 v_vTexcoord;
varying float v_vDepth;

uniform vec4 u_fog_color;
uniform vec2 u_fog_distance;

void main()
{
    vec4 texColor = texture2D( gm_BaseTexture, v_vTexcoord );
    
    float fog_start = u_fog_distance.x;
    float fog_end = u_fog_distance.y;
    float fog_factor = clamp((v_vDepth - fog_start) / (fog_end - fog_start), 0.0, 1.0);
    
    vec3 final_color = mix(texColor.rgb, u_fog_color.rgb, fog_factor);
    
    gl_FragColor = vec4(final_color, texColor.a);
}