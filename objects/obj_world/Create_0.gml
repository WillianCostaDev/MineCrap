//Gameinformation

global.Entity_type = []

array_push(global.Entity_type,obj_player)


//Put player on game
var SpawnPlayerX = room_width/2
var SpawnPlayerY = room_height/2
var SpawnPlayerZ = 0

global.Player = []

var current_player = SpawnEntity(obj_player,SpawnPlayerX,SpawnPlayerY,SpawnPlayerZ)
array_push(global.Player,current_player)


#region World Config

	global.BlockSize = 16
	global.ChunkSize = 256

	global.WorldFormat = noone
#endregion


#region World
	
	vertex_format_begin()
	vertex_format_add_position_3d()
	vertex_format_add_colour()
	//vertex_format_add_texcoord()
	
	global.WorldFormat = vertex_format_end()
	
	block = vertex_create_buffer()
	
	vertex_begin(block,global.WorldFormat)
	
	#region Y FACE
		//FACE Y 0 
		vertex_position_3d(block,0,0,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,0,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,0,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,0,16)
		vertex_colour(block,c_white,1)
	
		//FACE Y 16
		vertex_position_3d(block,0,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,16,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,16,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,16)
		vertex_colour(block,c_white,1)
	#endregion
	
	#region X FACE
		//FACE X 0 
		vertex_position_3d(block,0,0,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,0,16,16)
		vertex_colour(block,c_white,1)
		
		//FACE X 16 
		vertex_position_3d(block,16,0,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,0,16)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
	
		vertex_position_3d(block,16,16,16)
		vertex_colour(block,c_white,1)
	#endregion
	
	#region FACE Z
	
		//FACE Z 0
		vertex_position_3d(block,0,0,0)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,0,0)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,0,0,0)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,0,16,0)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,16,0)
		vertex_colour(block,c_white,1)
		
		//FACE Z 16
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,0,16)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,16,16)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,0,0,16)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,0,16,16)
		vertex_colour(block,c_white,1)
		
		vertex_position_3d(block,16,16,16)
		vertex_colour(block,c_white,1)
	
	#endregion
	
	
	//Fim do Formato
	vertex_end(block)
	vertex_freeze(block)

#endregion