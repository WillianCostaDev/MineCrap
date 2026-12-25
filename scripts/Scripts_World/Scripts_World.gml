function WorldBegin(){
	global.Seed = random_get_seed()
	
	#region World Config

		global.BlockSize = 16
		global.ChunkSize = 256

		vertex_format_begin()
		vertex_format_add_position_3d()
		vertex_format_add_colour()
		vertex_format_add_texcoord()
	
		global.WorldFormat = vertex_format_end()
	#endregion
	
	#region Block Information
	
		global.Blocks = noone
	
	#endregion
}

function WorldRender(){
	var texture = sprite_get_texture(spr_block_atlas,0)

	vertex_submit(global.Blocks,pr_trianglelist,texture)
}

function WorldClean(){
	vertex_delete_buffer(global.Blocks)
	vertex_format_delete(global.WorldFormat)
}


//Blocks
function StartBlockMesh(){
	global.Blocks = vertex_create_buffer()
	
	vertex_begin(global.Blocks,global.WorldFormat)
}

function StopBlockMesh(){
	//Fim do Formato
	vertex_end(global.Blocks)
	vertex_freeze(global.Blocks)
}


function Block() constructor{
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	Size = global.BlockSize/sprite_get_width(spr_block_atlas)
	
	UvFaceFoward =[0,0]
	UvFaceBack =  [0,0]
	UvFaceLeft =  [0,0]
	UvFaceRight = [0,0]
	UvFaceUp =    [0,0]
	UvFaceDown =  [0,0]
	
	BuildMesh = function(){
	
		#region Y FACE
			//FACE Y 0 
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceFoward[0]+0,UvFaceFoward[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			//FACE Y 16
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+0,UvFaceBack[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+0,UvFaceBack[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+0,UvFaceBack[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceBack[0]+Size,UvFaceBack[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		#endregion
	
		#region X FACE
			//FACE X 0 
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+0,UvFaceLeft[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceLeft[0]+Size,UvFaceLeft[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			//FACE X 16 
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+Size,UvFaceRight[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+0,UvFaceRight[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+Size,UvFaceRight[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+Size,UvFaceRight[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+0,UvFaceRight[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
	
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceRight[0]+0,UvFaceRight[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		#endregion
	
		#region FACE Z
		
			//FACE Z 0
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+0,UvFaceDown[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+0,UvFaceDown[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+Size,UvFaceDown[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+0,UvFaceDown[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+Size,UvFaceDown[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+0)
			vertex_texcoord(global.Blocks,UvFaceDown[0]+Size,UvFaceDown[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			//FACE Z 16
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+0,UvFaceUp[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+0,UvFaceUp[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+Size,UvFaceUp[1]+0)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+0,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+0,UvFaceUp[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+0,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+Size,UvFaceUp[1]+Size)
			vertex_colour(global.Blocks,c_white,1)
		
			vertex_position_3d(global.Blocks,PositionX+16,PositionY+16,PositionZ+16)
			vertex_texcoord(global.Blocks,UvFaceUp[0]+Size,UvFaceUp[1]+0)
			vertex_colour(global.Blocks,c_white,1)
	
		#endregion
	}
}

//function Chunk() constructor{
//	blocks = [16][16][16]
	
//	x = 0
//	y = 0
//	z = 0
//}