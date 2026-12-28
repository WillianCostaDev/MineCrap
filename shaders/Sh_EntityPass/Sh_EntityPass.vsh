attribute vec3 in_Position;                 
//attribute vec3 in_Normal;                    
attribute vec2 in_TextureCoord;             
attribute vec4 in_Colour;  

varying vec2 v_vTexcoord;
varying vec4 v_vColour;
varying float v_vDepth; 

void main()
{
    vec4 object_space_pos = vec4( in_Position.x, in_Position.y, in_Position.z, 1.0);
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * object_space_pos;
    
    v_vDepth = (gm_Matrices[MATRIX_WORLD_VIEW] * object_space_pos).z;
    
	v_vColour = in_Colour;
    v_vTexcoord = in_TextureCoord;
}