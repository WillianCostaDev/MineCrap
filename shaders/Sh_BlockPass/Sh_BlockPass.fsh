varying vec2 v_vTexcoord;
varying float v_vDepth;
varying vec4 v_vColour;

uniform vec4 FogColor;
uniform vec2 FogDist;
uniform float AlphaPass;

void main()
{
    vec4 texColor = texture2D( gm_BaseTexture, v_vTexcoord );
    
    float fog_start = FogDist.x;
    float fog_end = FogDist.y;
    float fog_factor = clamp((v_vDepth - fog_start) / (fog_end - fog_start), 0.0, 1.0);
    
    vec3 ColorFogged = mix(texColor.rgb, FogColor.rgb, fog_factor);
	
	float Alpha = texColor.a * v_vColour.a;
	
	//Relevant for Alpha 1 pass and Alpha < 1 pass
	if (v_vColour.a < 0.99 && AlphaPass == 0.0){discard;}
	
	if (v_vColour.a > 0.99 && AlphaPass == 1.0){discard;}
	
    gl_FragColor = vec4(ColorFogged, Alpha);
}