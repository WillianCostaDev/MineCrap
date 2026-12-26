function gen_id() {
    static counter = 0;
    counter++;
    return counter;
}

function WolrdQuickRender(){
	global.RenderDistance = 24
	
	global.ChunksLoadPerFrame = 100
	global.BatchLoadSpeed = 4
	global.ChunkMaxMS = 80000
}

function WorldBegin(){
	//Wolrd Seed
	randomise()
	global.Seed = random_get_seed()
	random_set_seed(global.Seed)
	
	#region World Config
		global.AtlasTexture = sprite_get_texture(spr_block_atlas,0)
		
		global.WolrdHeight = 16
		
		//Can Be Changed
		global.MaxBlockZ = 176
		global.MinBlockZ = 80
		global.SeaLevel = 128
		
		global.BlockSize = 16
		global.ChunkSize = 16
		global.RealChunkSize = 16*16
		
		global.RenderDistance = 16
		
		global.ChunksLoadPerFrame = 1
		
		global.BatchLoadSpeed = 1
		global.UnloadPending = false

		vertex_format_begin()
		vertex_format_add_position_3d()
		vertex_format_add_texcoord()
		vertex_format_add_colour()
		global.WorldFormat = vertex_format_end()
		
	#endregion
	
	#region
		//World Infomation
		global.CurrentTime = 0
	
		//Height Information
		global.PermNoise = []
		
		for (var i = 0; i < 256; i += 1) {
			global.PermNoise[i] = random_range(0, 32767);
		}
		
	#endregion
	
	#region Render Information
	
	global.SkyColor = #9bd6ff
	global.FogDist = 256*4

	global.Uniform_FogColor = shader_get_uniform(Sh_BlockPass,"FogColor")
	global.Uniform_FogDist = shader_get_uniform(Sh_BlockPass,"FogDist")
	global.Uniform_AlphaPass = shader_get_uniform(Sh_BlockPass,"AlphaPass")
	
	#endregion
	
	#region Block Information
		
		global.ChunksBuild = []
		global.ChunksRender = []
		global.Chunks = []
		global.ChunksLoaded = {}
		global.ChunksHeight = {}
		global.InChunk = noone
		
		global.ChunksReady = 0
		global.ChunksFailedNeighbor = 0
		global.ChunkMaxMS = 8000
		
		enum BlockType {
			Air,
			Grass,
			GrassTail,
			Dirt,
			Stone,
			Water,
			Log,
			Leaves,
			Debug,
			Count
		}

		global.BlockData = []
		
		global.BlockData[BlockType.Grass] =   { BlockFaces: true,  Crossed: false, Opaque: false, Alpha: 1,  Solid: true, UvTop: [0, 0], UvFwd: [1, 0], UvBack: [1, 0], UvR: [1, 0], UvL: [1, 0], UvBottom: [2, 0] }
		global.BlockData[BlockType.GrassTail]={ BlockFaces: false, Crossed: true , Opaque: false, Alpha: 1,  Solid: false,UvTop: [0, 1], UvFwd: [0, 1], UvBack: [0, 1], UvR: [0, 1], UvL: [0, 1], UvBottom: [0, 1] }
		global.BlockData[BlockType.Dirt] =    { BlockFaces: true,  Crossed: false, Opaque: false, Alpha: 1,  Solid: true, UvTop: [2, 0], UvFwd: [2, 0], UvBack: [2, 0], UvR: [2, 0], UvL: [2, 0], UvBottom: [2, 0] }
		global.BlockData[BlockType.Stone] =   { BlockFaces: true,  Crossed: false, Opaque: false, Alpha: 1,  Solid: true, UvTop: [3, 0], UvFwd: [3, 0], UvBack: [3, 0], UvR: [3, 0], UvL: [3, 0], UvBottom: [3, 0] }
		global.BlockData[BlockType.Water] =   { BlockFaces: false, Crossed: false, Opaque: true,  Alpha: 0.8,Solid: false,UvTop: [4, 0], UvFwd: [4, 0], UvBack: [4, 0], UvR: [4, 0], UvL: [4, 0], UvBottom: [4, 0] }
		global.BlockData[BlockType.Log] =     { BlockFaces: true,  Crossed: false, Opaque: false, Alpha: 1,  Solid: true, UvTop: [7, 0], UvFwd: [6, 0], UvBack: [6, 0], UvR: [6, 0], UvL: [6, 0], UvBottom: [7, 0] }
		global.BlockData[BlockType.Leaves] =  { BlockFaces: false, Crossed: false, Opaque: true,  Alpha: 1,  Solid: true, UvTop: [5, 0], UvFwd: [5, 0], UvBack: [5, 0], UvR: [5, 0], UvL: [5, 0], UvBottom: [5, 0] }
		global.BlockData[BlockType.Debug] =   { BlockFaces: true,  Crossed: false, Opaque: false, Alpha: 1,  Solid: true, UvTop: [4, 0], UvFwd: [4, 0], UvBack: [4, 0], UvR: [4, 0], UvL: [4, 0], UvBottom: [4, 0] }
		
		global.BlockTypes = array_create(BlockType.Count, noone)

		for (var type_index = BlockType.Air + 1; type_index < BlockType.Count; type_index++) {
			var block_data = global.BlockData[type_index]
			var block_type = new Block()
			
			block_type.Solid = block_data.Solid
			block_type.BlockFaces = block_data.BlockFaces
			block_type.Opaque = block_data.Opaque
			block_type.Alpha = block_data.Alpha
			block_type.Crossed = block_data.Crossed

			block_type.SetFaceUv(
				block_data.UvFwd,
				block_data.UvBack,
				block_data.UvL,
				block_data.UvR,
				block_data.UvTop,
				block_data.UvBottom
			)

			global.BlockTypes[type_index] = block_type
		}
	#endregion
}

function WorldRender(){
	gpu_set_zwriteenable(true)
	
	#region Alpha 1 Pass for Vertex Buffer
		for(var i = 0; i < array_length(global.ChunksRender);i++){
			var RenderChunk = true
		
			var ChunkX = global.ChunksRender[i].PositionX + global.RealChunkSize/2
			var ChunkY = global.ChunksRender[i].PositionY + global.RealChunkSize/2
			var ChunkZ = global.ChunksRender[i].PositionZ + global.RealChunkSize/2
		
			var DirChunk = point_direction(global.camx,global.camy,ChunkX,ChunkY)
			var DistChunk = point_distance(global.camx,global.camy,ChunkX,ChunkY)
		
			var ChunkRad = global.RealChunkSize * 0.71
			var NearRange = global.RealChunkSize * 1.5

			if DistChunk > NearRange {
				var AngleSee = darcsin(ChunkRad / DistChunk)
				var AngleLimit = global.cam_fov + AngleSee

				RenderChunk = abs(angle_difference(DirChunk, global.cam_yaw)) <= AngleLimit
			}
		
			if RenderChunk{
				global.ChunksRender[i].Render()
			}
		}
	#endregion
	
	#region Alpha < 1 Pass for Vertex Buffer
		for(var i = 0; i < array_length(global.ChunksRender);i++){
			var RenderChunk = true
		
			var ChunkX = global.ChunksRender[i].PositionX + global.RealChunkSize/2
			var ChunkY = global.ChunksRender[i].PositionY + global.RealChunkSize/2
			var ChunkZ = global.ChunksRender[i].PositionZ + global.RealChunkSize/2
		
			var DirChunk = point_direction(global.camx,global.camy,ChunkX,ChunkY)
			var DistChunk = point_distance(global.camx,global.camy,ChunkX,ChunkY)
		
			var ChunkRad = global.RealChunkSize * 0.71
			var NearRange = global.RealChunkSize * 1.5

			if DistChunk > NearRange {
				var AngleSee = darcsin(ChunkRad / DistChunk)
				var AngleLimit = global.cam_fov + AngleSee

				RenderChunk = abs(angle_difference(DirChunk, global.cam_yaw)) <= AngleLimit
			}
		
			if RenderChunk{
				global.ChunksRender[i].Render(1)
			}
		}
	#endregion
	
	gpu_set_zwriteenable(false)
}

function WorldClean(){
	vertex_format_delete(global.WorldFormat)
	
	for(var i = 0; i < array_length(global.Chunks);i++){
		global.Chunks[i].ChunkClear()
	}
}

#region Blocks and Height with Noise

	function GetBlockWorld(ChunkReference, BlockX, BlockY, BlockZ, Zclear){
		var BlockType_Set = BlockType.Stone
		var DirtZ = 6
	
		if BlockZ > Zclear{
			BlockType_Set = BlockType.Air
		}
		if BlockZ > Zclear-DirtZ and BlockZ < Zclear{
			BlockType_Set = BlockType.Dirt
		}
		if BlockZ = round(Zclear){
			BlockType_Set = BlockType.Grass
		}
		
		if BlockType_Set = BlockType.Air and BlockZ < global.SeaLevel{BlockType_Set = BlockType.Water}
		
		if BlockZ = round(Zclear)+1 and BlockType_Set = BlockType.Air{
			BlockType_Set = BlockType.GrassTail
		}
		
		return BlockType_Set
	}
	
	function GetHeight(ChunkReference,Xinform,Yinform){
		
		return HeightPoint(Xinform,Yinform);
	}
	
	
	function HeightPoint(Xinform,Yinform){
		var SumHeight = []
		
		#region Planicies
		
			//Plains Mul
			var GeneralCliffSetting = clamp(NoisePoint(Xinform,Yinform,64)+0.5,0,1)
			
			//Rivers 
			var GenerateRiver = clamp(NoisePoint(Xinform,Yinform,32),0,1) * -32
			var River = (1-GeneralCliffSetting)*GenerateRiver
			array_push(SumHeight,River)
			
			//Planalto
			var SmoothCliffHeight = 12
			var SmoothCliffMul = clamp(NoisePoint(Xinform,Yinform,32)*20,0,1)
			var SmoothCliff = lerp(SmoothCliffHeight,0,SmoothCliffMul)
		
			var SmoothCliffGenerate = SmoothCliff*clamp(NoisePoint(Xinform,Yinform,64)*5,0,1)*GeneralCliffSetting
		
			array_push(SumHeight,SmoothCliffGenerate)
			
			//Terreno
			var BaseTerrainHeight = 2
			
			var BaseHeight = BaseTerrainHeight+(NoisePoint(Xinform,Yinform,64)*BaseTerrainHeight)
			array_push(SumHeight,BaseHeight)
			
			//Minor Varying
			var BaseHeight1 = (NoisePoint(Xinform,Yinform,16)*2)
			array_push(SumHeight,BaseHeight1)
		
			//Cliffs
			var CliffMul = BaseHeight/16
			var CliffHeight = 32
		
			var SecoHeight = ((NoisePoint(Xinform,Yinform,16)*CliffHeight)*CliffMul)*GeneralCliffSetting
			array_push(SumHeight,SecoHeight)
			
		#endregion
		
		//
		var FinalHeight = 0
		
		for(var i = 0; i < array_length(SumHeight);i++){
			FinalHeight += SumHeight[i]
		}
		
		return FinalHeight
	}

#endregion

//Chunk

function Chunk(LoadedPosSet = noone) constructor{
	Id = gen_id()
	BlocksVertex = noone
	Blocks = []
	
	BlocksX = []
	BlocksY = []
	BlocksZ = []
	BlocksHeight = []
	
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	SortDist = 0
	Queued = false
	Neighbors = []
	
	LoadedPos = LoadedPosSet
	variable_struct_set(global.ChunksLoaded, LoadedPosSet, self)
	
	BlockIndex = 0
	BatchSize = 1024*global.BatchLoadSpeed
	
	Size = global.ChunkSize
	SizeReal = global.RealChunkSize
	Loaded = false
	Builded = false
	Building = false
	Empty = false
	
	StartBlockMesh_Chunk = function(){
		BlocksVertex = vertex_create_buffer()
	
		vertex_begin(BlocksVertex,global.WorldFormat)
	}
	
	static block_index = function(block_x, block_y, block_z) {
		return block_x + block_y * Size + block_z * Size * Size
	}
	
	BruteLoad = function() {
		for (var i = 0; i < Size; i++) {
			BlocksX[i] = PositionX + i*global.BlockSize
			BlocksY[i] = PositionY + i*global.BlockSize
			BlocksZ[i] = PositionZ + i*global.BlockSize
		}
		
		//If just Air or UnderGround Skip
		var PlayerNear = global.camz < global.MinBlockZ*global.BlockSize or global.camz > global.MaxBlockZ*global.BlockSize
		
		if PositionZ < global.MinBlockZ*global.BlockSize or PositionZ > global.MaxBlockZ*global.BlockSize {
			if !PlayerNear{
				Loaded = true
				Empty = true
				exit;
			}
		}
		
		
		//Save Z Information
		var LoadedPos2D =  string(PositionX)+","+string(PositionY)
		
		if variable_struct_exists(global.ChunksHeight,LoadedPos2D){
			//Take if Exists
			
			BlocksHeight = variable_struct_get(global.ChunksHeight,LoadedPos2D)
		}else{
			
			for (var block_x = 0; block_x < Size; block_x++) {
				for (var block_y = 0; block_y < Size; block_y++) {
					BlocksHeight[block_x,block_y] = GetHeight(self,block_x+(PositionX/16),block_y+(PositionY/16))
				}
			}
			
			variable_struct_set(global.ChunksHeight, LoadedPos2D, BlocksHeight)
		}
		
		var JustAir = true
		
		//Normal Load
		var ChunkBlockX = PositionX/global.BlockSize
		var ChunkBlockY = PositionY/global.BlockSize
		var ChunkBlockZ = PositionZ/global.BlockSize

		//Normal Load
		for (var block_x = 0; block_x < Size; block_x++) {
			for (var block_y = 0; block_y < Size; block_y++) {
				var Zclear = 128 + BlocksHeight[block_x,block_y]
		
				for (var block_z = 0; block_z < Size; block_z++) {
					var type_current = GetBlockWorld(self, ChunkBlockX+block_x, ChunkBlockY+block_y, ChunkBlockZ+block_z, Zclear)
			
					Blocks[block_index(block_x, block_y, block_z)] = type_current
					
					//
					if type_current != BlockType.Air{
						JustAir = false
					}
				}
			}
		}
		
		Loaded = true
		Empty = JustAir
	}
	
	Unload = function(){
		//show_debug_message("Chunk "+string(Id)+" Left Memory")
		
		var RenderIndex = array_get_index(global.ChunksRender, self)
		if RenderIndex >= 0 array_delete(global.ChunksRender, RenderIndex, 1)

		var BuildIndex = array_get_index(global.ChunksBuild, self)
		if BuildIndex >= 0 array_delete(global.ChunksBuild, BuildIndex, 1)
		
		variable_struct_remove(global.ChunksLoaded,LoadedPos)

		ChunkClear()
	}
	
	//Mesh Stuff
	static hides_face = function(Neighbor, Current) {
		if Neighbor == BlockType.Air return false
	
		return Neighbor == Current or global.BlockTypes[Neighbor].BlockFaces
	}
	static hides_border = function(NeighborChunk, Index, Current) {
		if NeighborChunk.Empty return NeighborChunk.PositionZ < global.MinBlockZ*global.BlockSize
	
		return hides_face(NeighborChunk.Blocks[Index], Current)
	}
	
	PrepareNeighbors = function() {
		static Offsets = [[0,-1,0], [0,1,0], [-1,0,0], [1,0,0], [0,0,1], [0,0,-1]]
	
		for (var i = 0; i < 6; i++) {
			var NX = PositionX + Offsets[i][0]*SizeReal
			var NY = PositionY + Offsets[i][1]*SizeReal
			var NZ = PositionZ + Offsets[i][2]*SizeReal
			var Key = string(NX)+","+string(NY)+","+string(NZ)
			var Neighbor
		
			if variable_struct_exists(global.ChunksLoaded, Key) {
				Neighbor = variable_struct_get(global.ChunksLoaded, Key)
			} else {
				Neighbor = new Chunk(Key)
				Neighbor.PositionX = NX
				Neighbor.PositionY = NY
				Neighbor.PositionZ = NZ
				array_push(global.Chunks, Neighbor)
			}
		
			if !Neighbor.Loaded {
				Neighbor.BruteLoad()
				if !Neighbor.Empty return false
			}
		
			Neighbors[i] = Neighbor
		}
	
		return true
	}
	
	BuildMeshs = function(){	
		//No Info
		if Empty{
			Builded = true
			Building= false
			BlockIndex = 0
			exit;
		}
		
		//Normal
		if Building = false{
			StartBlockMesh_Chunk()
			
			Building = true
		}
		
		if BlockIndex < array_length(Blocks){
			repeat(BatchSize){
				
				if Blocks[BlockIndex] != BlockType.Air {
				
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
					var Current = Blocks[BlockIndex]
					var Last = Size - 1

					if block_y > 0 { if hides_face(Blocks[BlockIndex - Size], Current) AllowF = 0 }
					else if hides_border(Neighbors[0], BlockIndex + Last*Size, Current) AllowF = 0

					if block_y < Last { if hides_face(Blocks[BlockIndex + Size], Current) AllowB = 0 }
					else if hides_border(Neighbors[1], BlockIndex - Last*Size, Current) AllowB = 0

					if block_x > 0 { if hides_face(Blocks[BlockIndex - 1], Current) AllowL = 0 }
					else if hides_border(Neighbors[2], BlockIndex + Last, Current) AllowL = 0

					if block_x < Last { if hides_face(Blocks[BlockIndex + 1], Current) AllowR = 0 }
					else if hides_border(Neighbors[3], BlockIndex - Last, Current) AllowR = 0

					if block_z < Last { if hides_face(Blocks[BlockIndex + Size*Size], Current) AllowU = 0 }
					else if hides_border(Neighbors[4], BlockIndex - Last*Size*Size, Current) AllowU = 0

					if block_z > 0 { if hides_face(Blocks[BlockIndex - Size*Size], Current) AllowD = 0 }
					else if hides_border(Neighbors[5], BlockIndex + Last*Size*Size, Current) AllowD = 0
			
					//Skip if Air
					global.BlockTypes[Blocks[BlockIndex]].BuildMesh(BlocksVertex,PosX,PosY,PosZ,AllowF,AllowB,AllowL,AllowR,AllowD,AllowU)
				}
			
				BlockIndex ++
			}
			
			//Load in same frame, current 200fps to 60, still reworking
			if BlockIndex >= array_length(Blocks){
				//Same as down below
				StopBlockMesh_Chunk()
				Builded = true
				Building= false
				BlockIndex = 0
		
				//Push to RENDER
				array_push(global.ChunksRender,self)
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
	
	Render = function(AlphaPass = false){
		if Builded and BlocksVertex != noone{
			
			shader_set(Sh_BlockPass)

			shader_set_uniform_f(global.Uniform_FogColor, 
			colour_get_red(global.SkyColor)/255, 
			colour_get_green(global.SkyColor)/255, 
			colour_get_blue(global.SkyColor)/255)

			shader_set_uniform_f(global.Uniform_FogDist,0,global.FogDist)
			
			if AlphaPass = false{
				//Actual Submit (Normal Submit for Alpha 1 Blocks)
				shader_set_uniform_f(global.Uniform_AlphaPass,0)
				vertex_submit(BlocksVertex,pr_trianglelist,global.AtlasTexture)
			}else{
				shader_set_uniform_f(global.Uniform_AlphaPass,1)
				vertex_submit(BlocksVertex,pr_trianglelist,global.AtlasTexture)
			}
			
			shader_reset()
		}
	}
	
	ChunkClear = function(){
		if BlocksVertex != noone{
			vertex_delete_buffer(BlocksVertex)
		}
		
		BlocksVertex = noone
	}
	
	StopBlockMesh_Chunk = function(){
		
		Neighbors = []
		
		if vertex_get_number(BlocksVertex) = 0{
			//Se Vazio
			ChunkClear()
		}else{
			//Fim do Formato
			vertex_end(BlocksVertex)
			vertex_freeze(BlocksVertex)
		}
	}
}

function ChunkMain(){
	var RenderDistance = global.RenderDistance/2
	var RenderDistanceVetical = global.RenderDistance/2
	
	var Xref = global.camx
	var Yref = global.camy
	var Zref = global.camz
	
	var XrefSave = Xref
	var YrefSave = Yref
	var ZrefSave = Zref
	
	var ChunkAdded = false
	
	var NeedUpdate = false
	
	var InXref = XrefSave 
	var InYref = YrefSave
	var InZref = ZrefSave 
			
	var InXWorldChunk = floor(InXref/global.RealChunkSize)*global.RealChunkSize
	var InYWorldChunk = floor(InYref/global.RealChunkSize)*global.RealChunkSize
	var InZWorldChunk = floor(InZref/global.RealChunkSize)*global.RealChunkSize
	
	//Check if is in New Chunk
	if global.InChunk != string(InXWorldChunk)+","+string(InYWorldChunk)+","+string(InZWorldChunk){
		NeedUpdate = true
		
		global.InChunk = string(InXWorldChunk)+","+string(InYWorldChunk)+","+string(InZWorldChunk)
	}
	
	if NeedUpdate{
		
		for(var xrender = -RenderDistance; xrender <= RenderDistance; xrender++){	
			for(var yrender = -RenderDistance; yrender <= RenderDistance; yrender++){
				for(var zrender = -RenderDistanceVetical; zrender <= RenderDistanceVetical; zrender++){
			
					Xref = XrefSave + xrender*global.RealChunkSize
					Yref = YrefSave + yrender*global.RealChunkSize
					Zref = ZrefSave + zrender*global.RealChunkSize
			
					var XWorldChunk = floor(Xref/global.RealChunkSize)*global.RealChunkSize
					var YWorldChunk = floor(Yref/global.RealChunkSize)*global.RealChunkSize
					var ZWorldChunk = floor(Zref/global.RealChunkSize)*global.RealChunkSize
					
					var InWolrdVerticalBounds = true
					
					//World Height
					if ZWorldChunk < 0 or ZWorldChunk > global.WolrdHeight*global.RealChunkSize{
						InWolrdVerticalBounds = false
					}
					
					//
					var CenterXChunk = XWorldChunk + global.RealChunkSize/2
					var CenterYChunk = YWorldChunk + global.RealChunkSize/2
					var CenterZChunk = ZWorldChunk + global.RealChunkSize/2
	
					//Check if already is loaded
	
					var MatchChunk = false
				
					//X y e z por virgulas
					var LoadedPosgGet = string(XWorldChunk)+","+string(YWorldChunk)+","+string(ZWorldChunk)
				
					if variable_struct_exists(global.ChunksLoaded,LoadedPosgGet){MatchChunk = true}
		
					//Allow Render
	
					var Key = string(XWorldChunk)+","+string(YWorldChunk)+","+string(ZWorldChunk)

					if InWolrdVerticalBounds
					and point_distance_3d(global.camx,global.camy,global.camz,CenterXChunk,CenterYChunk,CenterZChunk) <= (global.RenderDistance*global.RealChunkSize)/2 {
						var ChunkLoad
	
						if variable_struct_exists(global.ChunksLoaded, Key) {
							ChunkLoad = variable_struct_get(global.ChunksLoaded, Key)
						} else {
							ChunkLoad = new Chunk(Key)
							ChunkLoad.PositionX = XWorldChunk
							ChunkLoad.PositionY = YWorldChunk
							ChunkLoad.PositionZ = ZWorldChunk
							array_push(global.Chunks, ChunkLoad)
						}
	
						if !ChunkLoad.Queued {
							ChunkLoad.Queued = true
							array_push(global.ChunksBuild, ChunkLoad)
							ChunkAdded = true
						}
					}
				}
			}
		}  
		
		//Render Near Chunks
		if ChunkAdded {
			var CenterOffset = global.RealChunkSize / 2
	
			for (var i = 0; i < array_length(global.ChunksBuild); i++) {
				var Current = global.ChunksBuild[i]
		
				Current.SortDist = point_distance_3d(global.camx, global.camy, global.camz, Current.PositionX + CenterOffset, Current.PositionY + CenterOffset, Current.PositionZ + CenterOffset)
			}
	
			array_sort(global.ChunksBuild, function(Chunk1, Chunk2) {
				return Chunk1.SortDist - Chunk2.SortDist
			})
		}
	}
	
	//Push to memory and build vertices 1 chunk per frame
	if array_length(global.ChunksBuild) > 0{
		var start_time = get_timer()
		
		var skipChunkOffset = 0
		
		var i = 0
		
		while i < array_length(global.ChunksBuild) and get_timer() - start_time < global.ChunkMaxMS {
			var ChunkNow = global.ChunksBuild[i]
	
			//View check
			var SkipChunk = false
			var ChunkX = ChunkNow.PositionX + global.RealChunkSize/2
			var ChunkY = ChunkNow.PositionY + global.RealChunkSize/2
			var DistChunk = point_distance(global.camx,global.camy,ChunkX,ChunkY)

			if DistChunk > global.RealChunkSize*1.5 {
				var DirChunk = point_direction(global.camx,global.camy,ChunkX,ChunkY)
				var AngleLimit = global.cam_fov + darcsin(global.RealChunkSize*0.71 / DistChunk)

				SkipChunk = abs(angle_difference(DirChunk, global.cam_yaw)) >= AngleLimit
			}
	
			if SkipChunk {
				i++
				continue//Pois ele para né, mas continua as chunks no frame com o i++
			}
	
			if !ChunkNow.Loaded ChunkNow.BruteLoad()

			if ChunkNow.Empty or ChunkNow.PrepareNeighbors() {
				ChunkNow.BuildMeshs()

				if ChunkNow.Builded {
					array_delete(global.ChunksBuild,i,1)
					if !ChunkNow.Empty global.ChunksReady ++
				}
			} else {
				global.ChunksFailedNeighbor ++
			}
		}
	}
	
	//Unload
	if NeedUpdate or global.UnloadPending{
		var MaxUnload = 8
		var Removed = 0
	
		global.UnloadPending = false
	
		for (var i = array_length(global.Chunks) - 1; i >= 0; i--) {
			var CenterXChunk = global.Chunks[i].PositionX + global.RealChunkSize/2
			var CenterYChunk = global.Chunks[i].PositionY + global.RealChunkSize/2
			var CenterZChunk = global.Chunks[i].PositionZ + global.RealChunkSize/2
		
			if point_distance_3d(global.camx,global.camy,global.camz,CenterXChunk,CenterYChunk,CenterZChunk) > (global.RenderDistance*global.RealChunkSize)/2 + global.RealChunkSize {
				global.Chunks[i].Unload()
				array_delete(global.Chunks,i,1)
			
				Removed ++
			
				if Removed >= MaxUnload{
					global.UnloadPending = true
					break
				}
			}
		}
	}
}


function WolrdMain(){
	global.CurrentTime += 1/60
	
}

function Block(ReferenceChunk = noone) constructor{
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	Solid = true
	BlockFaces = true
	Crossed = false
	Opaque = true
	Alpha = 1
	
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
		
		if !Crossed{ //CUBE
			#region Y FACE
				if AllowF_{
				
					//FACE Y 0 
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceFoward[0]+0,UvFaceFoward[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
			
				if AllowB_{
				
					//FACE Y 16
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+0,UvFaceBack[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceBack[0]+Size,UvFaceBack[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
			#endregion
	
			#region X FACE
				if AllowL_{
				
					//FACE X 0 
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
			
				if AllowR_{
				
					//FACE X 16 
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
	
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
			#endregion
	
			#region FACE Z
			
				if AllowD_{
				
					//FACE Z 0
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+0,UvFaceDown[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
					vertex_texcoord(VertexBuffer,UvFaceDown[0]+Size,UvFaceDown[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
			
				if AllowU_{
				
					//FACE Z 16
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+0,UvFaceUp[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+Size)
					vertex_colour(VertexBuffer,c_white,Alpha)
		
					vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
					vertex_texcoord(VertexBuffer,UvFaceUp[0]+Size,UvFaceUp[1]+0)
					vertex_colour(VertexBuffer,c_white,Alpha)
				}
	
			#endregion
		}else{//CROSSED	
			//Face 1
			vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)
	
			vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			vertex_position_3d(VertexBuffer,PosX+16,PosY+16,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+Size,UvFaceLeft[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)
	
			vertex_position_3d(VertexBuffer,PosX+0,PosY+0,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceLeft[0]+0,UvFaceLeft[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			//Face 2
			vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)
	
			vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)
			
			vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)

			vertex_position_3d(VertexBuffer,PosX+0,PosY+16,PosZ+0)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+0,UvFaceRight[1]+Size)
			vertex_colour(VertexBuffer,c_white,Alpha)

			vertex_position_3d(VertexBuffer,PosX+16,PosY+0,PosZ+16)
			vertex_texcoord(VertexBuffer,UvFaceRight[0]+Size,UvFaceRight[1]+0)
			vertex_colour(VertexBuffer,c_white,Alpha)

		}
	}
}