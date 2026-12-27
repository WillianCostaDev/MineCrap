/*
BLOCK CLASS

When the chunk generates, it have blocks inside, obviously

The block information such as texture, properties(solid,alpha,opaque) Thats BlockData
And the actual block is created based in BlockData, it holds: format(cube,cross), position and propeties from data
and the chunks relly on it.


The Block Identity is on a Enum: BlockType
The data is generated in WolrdGetBlocks passes:

Lists:
global.BlockData = WolrdGetBlocks()
global.BlockTypes = Actual Blocks Information
*/


enum BlockType {
	Air,
	Grass,
	GrassTail,
	Dirt,
	Stone,
	Water,
	Log,
	Leaves,
	Count//Amount of Types
}

function WolrdGetBlocks(){
	var BlockDataArray = []
	
	var Grass =  new BlockData("Grass")
		Grass.DefineAllSideFaces(1,0)
		Grass.DefineTopFace(0,0)
		Grass.DefineBottomFace(2,0)
	
	BlockDataArray[BlockType.Grass] = Grass
	
	
	var GrassTail = new BlockData("GrassTail")
		GrassTail.DefineCrossed(true)
		GrassTail.DefineBlockFaces(false)
		GrassTail.DefineSolid(false)
		GrassTail.DefineLeftFace(0,1)
		GrassTail.DefineRightFace(0,1)
		
	BlockDataArray[BlockType.GrassTail] = GrassTail
	
	
	var Dirt = new BlockData("Dirt")
		Dirt.DefineAllFaces(2,0)
	
	BlockDataArray[BlockType.Dirt] =    Dirt
	
	
	var Stone = new BlockData("Stone")
		Stone.DefineAllFaces(3,0)
	
	BlockDataArray[BlockType.Stone] = Stone
	
	
	var Water = new BlockData("Water")
		Water.DefineAlpha(0.8)
		Water.DefineBlockFaces(false)
		Water.DefineOpaque(true)
		Water.DefineSolid(false)
		Water.DefineAllFaces(4,0)
	
	BlockDataArray[BlockType.Water] = Water
	
	
	var Log = new BlockData("Log")
		Log.DefineAllSideFaces(6,0)
		Log.DefineAllVerticalSideFaces(7,0)
	
	BlockDataArray[BlockType.Log] = Log
	
	
	var Leaves = new BlockData("Leaves")
		Leaves.DefineAllFaces(5,0)
		Leaves.DefineOpaque(true)
		Leaves.DefineBlockFaces(false)
		
	BlockDataArray[BlockType.Leaves] = Leaves
	
	return BlockDataArray;
}

function BlockData(Name) constructor{
	//Default Data
	BlockName = Name
	
	//Blocks Faces from rendering when non solid neighbours 
	BlockFaces = true 
	
	//Grass example, is X
	Crossed = false 
	
	//Allow it render it sides 
	Opaque = false
	
	//Bruh thats obvious
	Alpha = 1  
	
	//Allow entitys to collide
	Solid = true 
	
	
	//Face Information in Atlas
	UvTop =  [0, 0] 
	UvFwd =  [0, 0] 
	UvBack = [0, 0] 
	UvR =	 [0, 0]
	UvL =	 [0, 0]
	UvBottom=[0, 0]
	
	//Helper Functions
	
	#region Face Definition
		/*
		Set of functions that to define to BlockData to define UV information, UvX UvY
		
		UvX and Uvy moves with 16 intervals
		so [2,1] will fall in (32,16) real pixels in atlas 
		*/
	
		DefineAllFaces = function(uvx,uvy){
			UvTop    = [uvx,uvy]
			UvFwd    = [uvx,uvy]
			UvBack   = [uvx,uvy]
			UvR      = [uvx,uvy]
			UvL      = [uvx,uvy]
			UvBottom = [uvx,uvy]
		}
		DefineAllSideFaces = function(uvx,uvy){
			UvFwd    = [uvx,uvy]
			UvBack   = [uvx,uvy]
			UvR      = [uvx,uvy]
			UvL      = [uvx,uvy]
		}
		DefineAllVerticalSideFaces = function(uvx,uvy){
			UvTop    = [uvx,uvy]
			UvBottom = [uvx,uvy]
		}
	
		#region Specific Faces
			DefineFowardFace = function(uvx,uvy){UvFwd    = [uvx,uvy]}
			DefineBackFace = function(uvx,uvy)  {UvBack   = [uvx,uvy]}
			DefineRightFace = function(uvx,uvy) {UvR      = [uvx,uvy]}
			DefineLeftFace = function(uvx,uvy)  {UvL      = [uvx,uvy]}
			DefineTopFace = function(uvx,uvy)   {UvTop    = [uvx,uvy]}
			DefineBottomFace=function(uvx,uvy)  {UvBottom = [uvx,uvy]}
		#endregion
	#endregion
	
	
	
	#region Properties of Block
	
		DefineAlpha     = function(alpha)    {Alpha = alpha}
		DefineCrossed   = function(crossed)  {Crossed = crossed}
		DefineOpaque    = function(opaque)   {Opaque = opaque}
		DefineSolid     = function(solide)   {Solid = solide}
		DefineBlockFaces= function(blockface){BlockFaces = blockface}
	
	#endregion
}


function Block(ReferenceChunk = noone) constructor{
	
	//Properties
	Solid = true
	BlockFaces = true
	Crossed = false
	Opaque = true
	Alpha = 1
	
	//Faces
	UvFaceFoward =[0,0]
	UvFaceBack =  [0,0]
	UvFaceLeft =  [0,0]
	UvFaceRight = [0,0]
	UvFaceUp =    [0,0]
	UvFaceDown =  [0,0]
	
	//Position
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	Size = global.BlockSize/sprite_get_width(spr_block_atlas)
	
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