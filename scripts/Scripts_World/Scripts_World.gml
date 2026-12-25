function gen_id() {
    static counter = 0;
    counter++;
    return counter;
}

function WorldBegin(){
	global.Seed = random_get_seed()
	
	#region World Config
		global.AtlasTexture = sprite_get_texture(spr_block_atlas,0)
		
		global.WolrdHeight = 2

		global.BlockSize = 16
		global.ChunkSize = 16
		global.RealChunkSize = 16*16
		
		global.RenderDistance = 12
		global.BatchLoadSpeed = 1

		vertex_format_begin()
		vertex_format_add_position_3d()
		vertex_format_add_texcoord()
		vertex_format_add_colour()
		global.WorldFormat = vertex_format_end()
		
	#endregion
	
	#region
		//World Infomation
		global.CurrentTime = 0
	
	#endregion
	
	#region Block Information
		
		global.ChunksBuild = []
		global.ChunksRender = []
		global.Chunks = []
		global.ChunksLoaded = []
		global.InChunk = noone
		
		enum BlockType {
			Air,
			Grass,
			Dirt,
			Stone,
			Count
		}

		global.BlockData = []
		
		global.BlockData[BlockType.Grass] = { uv_top: [0, 0], uv_foward: [1, 0], uv_back: [1, 0], uv_right: [1, 0], uv_left: [1, 0], uv_bottom: [2, 0] }
		global.BlockData[BlockType.Dirt] =  { uv_top: [2, 0], uv_foward: [2, 0], uv_back: [2, 0], uv_right: [2, 0], uv_left: [2, 0], uv_bottom: [2, 0] }
		global.BlockData[BlockType.Stone] = { uv_top: [3, 0], uv_foward: [3, 0], uv_back: [3, 0], uv_right: [3, 0], uv_left: [3, 0], uv_bottom: [3, 0] }
		
		
		
		
		global.BlockTypes = array_create(BlockType.Count, noone)

		for (var type_index = BlockType.Air + 1; type_index < BlockType.Count; type_index++) {
			var block_data = global.BlockData[type_index]
			var block_type = new Block()

			block_type.SetFaceUv(
				block_data.uv_foward,
				block_data.uv_back,
				block_data.uv_left,
				block_data.uv_right,
				block_data.uv_top,
				block_data.uv_bottom
			)

			global.BlockTypes[type_index] = block_type
		}
	#endregion
}

function WorldRender(){
	for(var i = 0; i < array_length(global.ChunksRender);i++){
		var RenderChunk = true
		
		var ChunkX = global.ChunksRender[i].PositionX + global.RealChunkSize/2
		var ChunkY = global.ChunksRender[i].PositionY + global.RealChunkSize/2
		var ChunkZ = global.ChunksRender[i].PositionZ + global.RealChunkSize/2
		
		var DirChunk = point_direction(global.camx,global.camy,ChunkX,ChunkY)
		var DistChunk = point_distance(global.camx,global.camy,ChunkX,ChunkY)
		
		var chunk_radius = global.RealChunkSize * 0.71
		var near_limit = global.RealChunkSize * 1.5

		if DistChunk > near_limit {
			var angle_margin = darcsin(chunk_radius / DistChunk)
			var angle_limit = global.cam_fov + angle_margin

			RenderChunk = abs(angle_difference(DirChunk, global.cam_yaw)) <= angle_limit
		}
		
		if RenderChunk{
			global.ChunksRender[i].Render()
		}
	}
}

function WorldClean(){
	vertex_format_delete(global.WorldFormat)
	
	for(var i = 0; i < array_length(global.Chunks);i++){
		global.Chunks[i].ChunkClear()
	}
}

function GetBlockWorld(Xreal,Yreal,Zreal){
	var BlockType_Set = BlockType.Stone
	
	return BlockType_Set
}

//Chunk

function Chunk(LoadedPosSet = noone) constructor{
	Id = gen_id()
	BlocksVertex = noone
	Blocks = []
	
	BlocksX = []
	BlocksY = []
	BlocksZ = []
	
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	LoadedPos = LoadedPosSet
	array_push(global.ChunksLoaded,LoadedPosSet)
	
	BlockIndex = 0
	BatchSize = 512*global.BatchLoadSpeed
	
	Size = global.ChunkSize
	SizeReal = global.RealChunkSize
	Loaded = false
	Builded = false
	Building = false
	
	StartBlockMesh_Chunk = function(){
		BlocksVertex = vertex_create_buffer()
	
		vertex_begin(BlocksVertex,global.WorldFormat)
	}
	
	static block_index = function(block_x, block_y, block_z) {
		return block_x + block_y * Size + block_z * Size * Size
	}
	
	BruteLoad = function() {
		Blocks = array_create(Size * Size * Size, BlockType.Air)

		for (var block_x = 0; block_x < Size; block_x++) {
			for (var block_y = 0; block_y < Size; block_y++) {
				for (var block_z = 0; block_z < Size; block_z++) {
					
					//Passar pela função de bioma e perlin, mas boa!
					
					var type_current = GetBlockWorld( PositionX+	block_x*global.BlockSize,PositionY+	block_y*global.BlockSize, PositionZ+	block_z*global.BlockSize)
					
					Blocks[block_index(block_x, block_y, block_z)] = type_current
					
					BlocksZ[block_z] =  PositionZ+	block_z*global.BlockSize
				}
				BlocksY[block_y] =  PositionY+	block_y*global.BlockSize
			}
			BlocksX[block_x] =  PositionX+	block_x*global.BlockSize
		}

		Loaded = true
	}
	
	Unload = function(){
		show_debug_message("Chunk "+string(Id)+" Left Memory")
		
		var render_index = array_get_index(global.ChunksRender, self)
		if render_index >= 0 array_delete(global.ChunksRender, render_index, 1)

		var build_index = array_get_index(global.ChunksBuild, self)
		if build_index >= 0 array_delete(global.ChunksBuild, build_index, 1)
		
		var loaded_index = array_get_index(global.ChunksLoaded, LoadedPos)
		if loaded_index >= 0 array_delete(global.ChunksLoaded, loaded_index, 1)

		ChunkClear()
	}
	
	BuildMeshs = function(){
		if Building = false{
			StartBlockMesh_Chunk()
			
			Building = true
		}
		
		if BlockIndex < array_length(Blocks){
			repeat(BatchSize){
			
				//Convert I to 3 Cords
				var block_x = BlockIndex mod Size
				var block_y = (BlockIndex div Size) mod Size
				var block_z = BlockIndex div (Size * Size)
			
				var PosX = BlocksX[block_x]
				var PosY = BlocksY[block_y]
				var PosZ = BlocksZ[block_z]
			
				var AllowF = 1
				var AllowB = 1
				var AllowR = 1
				var AllowL = 1
				var AllowD = 1
				var AllowU = 1
			
				//Ignore Faces not Visible
				if block_z < Size - 1 and Blocks[BlockIndex + Size * Size] != BlockType.Air {
					AllowU = 0}
				if block_z > 0 and Blocks[BlockIndex - Size * Size] != BlockType.Air {
					AllowD = 0}
				if block_y > 0 and Blocks[BlockIndex - Size] != BlockType.Air {
					AllowF = 0}
				if block_y < Size - 1 and Blocks[BlockIndex + Size] != BlockType.Air {
					AllowB = 0}
				if block_x > 0 and Blocks[BlockIndex - 1] != BlockType.Air {
					AllowL = 0}
				if block_x < Size - 1 and Blocks[BlockIndex + 1] != BlockType.Air {
					AllowR = 0}
			
				//Skip if Air
				if Blocks[BlockIndex] != BlockType.Air {
					global.BlockTypes[Blocks[BlockIndex]].BuildMesh(BlocksVertex,PosX,PosY,PosZ,AllowF,AllowB,AllowL,AllowR,AllowD,AllowU)
				}
			
				BlockIndex ++
			}
		}else{
		
			StopBlockMesh_Chunk()
			Builded = true
			Building= false
			BlockIndex = 0
		
			//Push to RENDER
			array_push(global.ChunksRender,self)
		}
		
	}
	
	Render = function(){
		if Builded{
			vertex_submit(BlocksVertex,pr_trianglelist,global.AtlasTexture)
		}
	}
	
	ChunkClear = function(){
		if BlocksVertex != noone{
			vertex_delete_buffer(BlocksVertex)
		}
		
		BlocksVertex = noone
	}
	
	StopBlockMesh_Chunk = function(){
		//Fim do Formato
		vertex_end(BlocksVertex)
		vertex_freeze(BlocksVertex)
	}
}

function ChunkMain(){
	var RenderDistance = global.RenderDistance/2
	
	var Xref = global.camx
	var Yref = global.camy
	var Zref = global.camz
	
	var XrefSave = Xref
	var YrefSave = Yref
	var ZrefSave = 0
	
	var chunk_added = false
	
	var NeedUpdate = false
	
	var InXref = XrefSave 
	var InYref = YrefSave
	var InZref = ZrefSave 
			
	var InXWorldChunk = floor(InXref/global.RealChunkSize)*global.RealChunkSize
	var InYWorldChunk = floor(InYref/global.RealChunkSize)*global.RealChunkSize
	var InZWorldChunk = floor(InZref/global.RealChunkSize)*global.RealChunkSize
	
	if global.InChunk != string(InXWorldChunk)+","+string(InYWorldChunk)+","+string(InZWorldChunk){
		NeedUpdate = true
		
		global.InChunk = string(InXWorldChunk)+","+string(InYWorldChunk)+","+string(InZWorldChunk)
	}
	
	if NeedUpdate{
		for(var xrender = -RenderDistance; xrender <= RenderDistance; xrender++){
		
			if chunk_added {
				array_sort(global.ChunksBuild, function(first_chunk, second_chunk) {
					var half_size = global.RealChunkSize / 2
					var first_distance = point_distance(global.camx, global.camy, first_chunk.PositionX + half_size, first_chunk.PositionY + half_size)
					var second_distance = point_distance(global.camx, global.camy, second_chunk.PositionX + half_size, second_chunk.PositionY + half_size)

					return first_distance - second_distance
				})
			}
		
			for(var yrender = -RenderDistance; yrender <= RenderDistance; yrender++){
				for(var zrender = 0; zrender <= global.WolrdHeight; zrender++){
			
					Xref = XrefSave + xrender*global.RealChunkSize
					Yref = YrefSave + yrender*global.RealChunkSize
					Zref = ZrefSave + zrender*global.RealChunkSize
			
					var XWorldChunk = floor(Xref/global.RealChunkSize)*global.RealChunkSize
					var YWorldChunk = floor(Yref/global.RealChunkSize)*global.RealChunkSize
					var ZWorldChunk = floor(Zref/global.RealChunkSize)*global.RealChunkSize

					var CenterXChunk = XWorldChunk + global.RealChunkSize/2
					var CenterYChunk = YWorldChunk + global.RealChunkSize/2
					var CenterZChunk = ZWorldChunk + global.RealChunkSize/2
	
					//Check if already is loaded
	
					var MatchChunk = false
				
					//X y e z por virgulas
					var LoadedPosgGet = string(XWorldChunk)+","+string(YWorldChunk)+","+string(ZWorldChunk)
				
					if array_contains(global.ChunksLoaded,LoadedPosgGet){MatchChunk = true}
		
					//Allow Render
	
					if !MatchChunk{
						//Load
						var ChunkLoad = new Chunk(LoadedPosgGet)
						ChunkLoad.PositionX = XWorldChunk
						ChunkLoad.PositionY = YWorldChunk
						ChunkLoad.PositionZ = ZWorldChunk
					
						//Load Chunks
						array_push(global.Chunks,ChunkLoad)
						array_push(global.ChunksBuild,ChunkLoad)
				
						chunk_added = true
					}
				}
			}
		}
	}
	
	//Push to memory and build vertices 1 chunk per frame
	if array_length(global.ChunksBuild) > 0{
		
		if global.ChunksBuild[0].Loaded = false{
			global.ChunksBuild[0].BruteLoad()
		}
		
		//Build Meshs Per frames
		global.ChunksBuild[0].BuildMeshs()
		
		if global.ChunksBuild[0].Builded = true{
			array_delete(global.ChunksBuild,0,1)
		}
	}
	
	//Unload
	for (var i = array_length(global.Chunks) - 1; i >= 0; i--) {
		var CenterXChunk = global.Chunks[i].PositionX + global.RealChunkSize/2
		var CenterYChunk = global.Chunks[i].PositionY + global.RealChunkSize/2
		var CenterZChunk = global.Chunks[i].PositionZ + global.RealChunkSize
		
		if point_distance_3d(global.camx,global.camy,global.camz,CenterXChunk,CenterYChunk,CenterZChunk) > (global.RenderDistance*global.RealChunkSize){
			
			global.Chunks[i].Unload()
			
			array_delete(global.Chunks,i,1)
		}
	}
}

function WolrdMain(){
	global.CurrentTime += 1/60
	
	if global.CurrentTime < 5{
		global.BatchLoadSpeed = 8
	}else{
		global.BatchLoadSpeed = 1
	}
}

function Block(ReferenceChunk = noone) constructor{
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
	
	SetFaceUv = function(
		UvFoward =  [0,0],
		UvBack =    [0,0],
		UvLeft =    [0,0],
		UvRight =   [0,0],
		UvUp =      [0,0],
		UvDown =    [0,0]
	)
	{
		UvFaceFoward =[UvFoward[0]*Size, UvFoward[1]*Size]
		UvFaceBack =  [UvBack[0]*Size     ,UvBack[1]*Size]
		UvFaceLeft =  [UvLeft[0]*Size,     UvLeft[1]*Size]
		UvFaceRight = [UvRight[0]*Size,   UvRight[1]*Size]
		UvFaceUp =    [UvUp[0]*Size,	     UvUp[1]*Size]
		UvFaceDown =  [UvDown[0]*Size,     UvDown[1]*Size]
	}
	
	//Render Side Allow on Block
	AllowF = true
	AllowB = true
	AllowR = true
	AllowL = true
	AllowU = true
	AllowD = true
	
	BuildMesh = function(
	VertexBuffer = noone,
	PosX = PositionX,
	PosY = PositionY,
	PosZ = PositionZ,
	AllowF_ = AllowF,
	AllowB_ = AllowB,
	AllowL_ = AllowL,
	AllowR_ = AllowR,
	AllowD_ = AllowD,
	AllowU_ = AllowU
	){
	
		#region Y FACE
			if AllowF_{
				
				//FACE Y 0 
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
			
			if AllowB_{
				
				//FACE Y 16
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
		#endregion
	
		#region X FACE
			if AllowL_{
				
				//FACE X 0 
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
			
			if AllowR_{
				
				//FACE X 16 
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
	
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
		#endregion
	
		#region FACE Z
			
			if AllowD_{
				
				//FACE Z 0
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
				vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
			
			if AllowU_{
				
				//FACE Z 16
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+Size)
				vertex_colour(VertexBuffer,c_white,1)
		
				vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
				vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+0)
				vertex_colour(VertexBuffer,c_white,1)
			}
	
		#endregion
	}
}