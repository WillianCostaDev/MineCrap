/*
Using the Jem Optifine type model. this part is a set of functions for rendering entity models,
my ideia is to read the json from .JEM and create vertex positions based on it, them feed this into matrices to allow scale rotation and etc etc

JEM.
Json Reader
Vertex Buffer
--------
Matrices
*/

/*
Example = { 
	credit : "Made with Blockbench",
	textureSize : [ 64,64 ],
	texture : "pig.png",
	models : [ 
		{ id : "body", boxes : [ { coordinates : [ -5,7,-5,10,16,8 ], textureOffset : [ 28,8 ] } ], rotate : [ -90,0,0 ], animations : [ { this.rx : 0 } ], part : "body", invertAxis : "xy", translate : [ 0,-13,-2 ] },
		{ id : "head", boxes : [ { coordinates : [ -4,8,-14,8,8,8 ], textureOffset : [ 0,0 ] },{ coordinates : [ -2,9,-15,4,3,1 ], textureOffset : [ 16,16 ] } ], part : "head", invertAxis : "xy", translate : [ 0,-12,6 ] },
		{ id : "leg1", boxes : [ { coordinates : [ 1,0,5,4,6,4 ], textureOffset : [ 0,16 ] } ], part : "leg1", invertAxis : "xy", translate : [ -3,-6,-7 ] },
		{ id : "leg2", boxes : [ { coordinates : [ -5,0,5,4,6,4 ], textureOffset : [ 0,16 ] } ], part : "leg2", invertAxis : "xy", translate : [ 3,-6,-7 ] },
		{ id : "leg3", boxes : [ { coordinates : [ 1,0,-7,4,6,4 ], textureOffset : [ 0,16 ] } ], part : "leg3", invertAxis : "xy", translate : [ -3,-6,5 ] },
		{ id : "leg4", boxes : [ { coordinates : [ -5,0,-7,4,6,4 ], textureOffset : [ 0,16 ] } ], part : "leg4", invertAxis : "xy", translate : [ 3,-6,5 ] } 
	] 
}
*/

function Entity_Renderer_Init(){
	//Start All Render if Dont exist
	if instance_exists(obj_EntityRenderer){exit;}
	
	vertex_format_begin()
	vertex_format_add_position_3d()
	vertex_format_add_texcoord()
	vertex_format_add_colour()
	global.EntityFormat = vertex_format_end()

	global.Uniform_AlphaEntity = shader_get_uniform(Sh_EntityPass,"EntityAlpha")
	
	global.EntityRendererObject = instance_create_depth(0,0,0,obj_EntityRenderer)
	global.EntityModelStruct = []
	
	global.EntityModelType = {}
}

function Entity_RendererAddSelf(){
	//Push Self to Renderer
	array_push(global.EntityModelStruct,self)
}

//@EntityModel Functions

//"Models/Entities/Pig/pig.jem"
//Sprite NOTE: Enable "Separate texture page"

function EntityModel(PathModel,SpriteTexture) constructor{
	//Load Model
	ModelStruct = noone
	ModelIdentify = PathModel
	
	//Init Renderer if not exist
	Entity_Renderer_Init()
	Entity_RendererAddSelf()
	
	Models = []
	TextureSprite = SpriteTexture
	Texture = sprite_get_texture(SpriteTexture,0)
	TextureSize = [sprite_get_width(SpriteTexture),sprite_get_height(SpriteTexture)]
	
	PartsStruct = {}
	
	PositionX = 0
	PositionY = 0
	PositionZ = 0
	
	RotateX = 0
	RotateY = 0
	RotateZ = 0
	
	ScaleX = 1
	ScaleY = 1
	ScaleZ = 1
	
	//Parts
	Parts = []
	SharedParts = []
	
	//Part Builder
	BuildParts = function(){
		if !variable_struct_exists(global.EntityModelType,ModelIdentify){
			
			//Read Json
			ModelStruct = JEMReader(ModelIdentify)
			
			//Take just the Boxes for building:
			Models = ModelStruct.models
			
			for (var i = 0; i < array_length(Models); i++)
			{
				var Model = Models[i]
				
				//Box
				SharedParts[i] = new BoxModel(TextureSprite, noone)
				SharedParts[i].VertexBufferBegin()
				
				//Build Boxes
				for (var j = 0; j < array_length(Model.boxes); j++)
				{
					var Box = Model.boxes[j]
					
					SharedParts[i].Name = Model.id
					
					var CoordYup = Box.coordinates
					var CoorZup = [CoordYup[0],CoordYup[2],CoordYup[1],CoordYup[3],CoordYup[5],CoordYup[4]] //Inverts 2 to 1 and 5 to 4 so Z up
					
					//Rotation
					if variable_struct_exists(Model, "rotate"){
						SharedParts[i].xrotate = Model.rotate[0]
						SharedParts[i].yrotate = Model.rotate[2]
						SharedParts[i].zrotate = Model.rotate[1]
					}
					
					//Translate
					if variable_struct_exists(Model, "translate"){
						SharedParts[i].xpivot = -Model.translate[0]
						SharedParts[i].ypivot = -Model.translate[2]
						SharedParts[i].zpivot = -Model.translate[1]
					}
					
					SharedParts[i].Coordinates = CoorZup
					
					SharedParts[i].TextureOffset = Box.textureOffset
					
					SharedParts[i].BuildBox(SharedParts[i].EntityVertex)
				}
				
				SharedParts[i].VertexBufferEnd()
			}
			
			//Mark Model Type in Memory
			variable_struct_set(global.EntityModelType,ModelIdentify,SharedParts)
		}
		
		//Just Load
		SharedParts = variable_struct_get(global.EntityModelType,ModelIdentify)
		
		//Construct partStruct
		for (var i = 0; i < array_length(SharedParts); i++){
			//Name Struct
			Parts[i] = new EntityPose(SharedParts[i])
			variable_struct_set(PartsStruct,SharedParts[i].Name,Parts[i])
		}
	}
	
	#region Helper Functions
	PositionModel = function(x,y,z){
		PositionX = x
		PositionY = y
		PositionZ = z
	}
	RotateModel = function(x,y,z){
		RotateX = x
		RotateY = y
		RotateZ = z
	}
	ScaleModel = function(x,y,z){
		ScaleX = x
		ScaleY = y
		ScaleZ = z
	}
	#endregion
	
	#region Part Functions
	PositionModelPart = function(PartName,x,y,z){
		var PartGet = variable_struct_get(PartsStruct,PartName)
		if PartGet == undefined{exit}
		
		PartGet.xtranslate = x
		PartGet.ytranslate = y
		PartGet.ztranslate = z
	}
	RotateModelPart = function(PartName,x,y,z){
		var PartGet = variable_struct_get(PartsStruct,PartName)
		if PartGet == undefined{exit}
		
		PartGet.xrotate = x
		PartGet.yrotate = y
		PartGet.zrotate = z
	}
	ScaleModelPart = function(PartName,x,y,z){
		var PartGet = variable_struct_get(PartsStruct,PartName)
		if PartGet == undefined{exit}
		
		PartGet.xscale = x
		PartGet.yscale = y
		PartGet.zscale = z
	}
	#endregion
	
	#region BoneSpecifics
	//Parts[i].Name 
	#endregion
	
	//Renderer
	Render = function(){
		var MatrixGlobalTransform = matrix_build(PositionX,PositionY,PositionZ,RotateX,RotateY,RotateZ,ScaleX,ScaleY,ScaleZ)
		
		for (var i = 0; i < array_length(Parts); i++)
		{
			var Model = Parts[i]
			
			Model.Source.Render(Model,MatrixGlobalTransform)
		}
		
		matrix_set(matrix_world,matrix_build_identity())
	}
	
	//Cleaner
	Clear = function(){
		var ListIndex = array_get_index(global.EntityModelStruct,self)
		if ListIndex != -1{
			array_delete(global.EntityModelStruct,ListIndex,1)
		}
	}
	
	//Init Default()
	BuildParts()
}

function EntityPose(Part) constructor{
	Source = Part
	
	
	//Matrice Atributtes
	xrotate = 0
	yrotate = 0
	zrotate = 0
	
	xtranslate = 0
	ytranslate = 0
	ztranslate = 0
	
	xpivot = 0
	ypivot = 0
	zpivot = 0
	
	xscale = 1
	yscale = 1
	zscale = 1
}



//@BoxModel
//holds box struct for rendering entities

function BoxModel(TextureFeed,VertexFeed) constructor{
	
	//Holder
	EntityVertex = noone
	Name = "noone"
	
	//Box Boundings
	Coordinates = [0,0,0,0,0,0]
	
	//Uv
	Texture = sprite_get_texture(TextureFeed,0)
	TextureSize = [sprite_get_width(TextureFeed),sprite_get_height(TextureFeed)]
	TextureOffset = [0,0]
	Xsize = 0
	Ysize = 0
	Zsize = 0
	
	//Texture Atributtes
	Alpha = 1
	
	xposition_global = 0
	yposition_global = 0
	zposition_global = 0
	
	xrotate_global = 0
	yrotate_global = 0
	zrotate_global = 0
	
	xscale_global = 1
	yscale_global = 1
	zscale_global = 1
	
	//Matrice Atributtes
	xrotate = 0
	yrotate = 0
	zrotate = 0
	
	xtranslate = 0
	ytranslate = 0
	ztranslate = 0
	
	xpivot = 0
	ypivot = 0
	zpivot = 0
	
	xscale = 1
	yscale = 1
	zscale = 1
	
	//Renderer Functions
	
	#region Vertex Begin and End(will be moved to Part Structure later)
		VertexBufferBegin = function(){
			EntityVertex = vertex_create_buffer()
	
			vertex_begin(EntityVertex,global.EntityFormat)//global.WorldFormat
		}
		VertexClear = function(){
			if EntityVertex != noone{
				vertex_delete_buffer(EntityVertex)
			}
		
			EntityVertex = noone
		}
		VertexBufferEnd = function(){
		
			if vertex_get_number(EntityVertex) = 0{
				//Se Vazio
				VertexClear()
			}else{
				//Fim do Formato
				vertex_end(EntityVertex)
				vertex_freeze(EntityVertex)
			}
		}
	#endregion
	
	#region BoxBuilder
	
		BuildBox = function(VertexBuffer){			
			var Xmin = Coordinates[0]
			var Ymin = Coordinates[1]
			var Zmin = Coordinates[2]

			var Xmax = Xmin + Coordinates[3]
			var Ymax = Ymin + Coordinates[4]
			var Zmax = Zmin + Coordinates[5]

			Vertice1 = [Xmin, Ymin, Zmin]
			Vertice2 = [Xmax, Ymin, Zmin]
			Vertice3 = [Xmax, Ymin, Zmax]
			Vertice4 = [Xmin, Ymin, Zmax]

			Vertice5 = [Xmin, Ymax, Zmin]
			Vertice6 = [Xmax, Ymax, Zmin]
			Vertice7 = [Xmax, Ymax, Zmax]
			Vertice8 = [Xmin, Ymax, Zmax]
			
			//Width Height and Comp
			XTexOffset = Vertice6[0]-Vertice5[0]
			YTexOffset = Vertice6[1]-Vertice2[1]
			ZTexOffset = Vertice7[2]-Vertice6[2]
			
			//Box of it
			
			#region FACE1 LEFT
				var Offset_X = (TextureOffset[0]+YTexOffset+XTexOffset)/TextureSize[0]
				var Offset_Y = (TextureOffset[1]+YTexOffset)/TextureSize[1]
				var WidthLeft = -XTexOffset/TextureSize[0]
				var HeightLeft = ZTexOffset/TextureSize[1]
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
			
			#region FACE2 RIGHT
				var Offset_X = (TextureOffset[0]+YTexOffset*2+XTexOffset)/TextureSize[0]
				var Offset_Y = (TextureOffset[1]+YTexOffset)/TextureSize[1]
				var WidthLeft = XTexOffset/TextureSize[0]
				var HeightLeft = ZTexOffset/TextureSize[1]
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y+HeightLeft)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice8[0],Vertice8[1],Vertice8[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthLeft,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
			
			#region FACE3 BOTTOM
				var Offset_X = (TextureOffset[0]+YTexOffset+XTexOffset)/TextureSize[0]
				var Offset_Y = TextureOffset[1]/TextureSize[1]
				var WidthBottom = XTexOffset/TextureSize[0]
				var HeightBottom= YTexOffset/TextureSize[1]
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)

				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBottom,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)

				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightBottom)
				vertex_colour(VertexBuffer,c_white,Alpha)

				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBottom,Offset_Y+HeightBottom)
				vertex_colour(VertexBuffer,c_white,Alpha)

				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBottom,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)

				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightBottom)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
			
			#region FACE4 TOP
				var Offset_X = (TextureOffset[0]+YTexOffset)/TextureSize[0]
				var Offset_Y = TextureOffset[1]/TextureSize[1]
				var WidthTop = XTexOffset/TextureSize[0]
				var HeightTop= YTexOffset/TextureSize[1]
				
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthTop,Offset_Y+HeightTop)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthTop,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightTop)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice8[0],Vertice8[1],Vertice8[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthTop,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightTop)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
			
			#region FACE5 BACK
				var Offset_X = (TextureOffset[0]+YTexOffset*2+XTexOffset)/TextureSize[0]
				var Offset_Y = (TextureOffset[1]+YTexOffset)/TextureSize[1]
				var WidthBack = -YTexOffset/TextureSize[0]
				var HeightBack = ZTexOffset/TextureSize[1]
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBack,Offset_Y+HeightBack)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightBack)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBack,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice8[0],Vertice8[1],Vertice8[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightBack)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthBack,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
			
			#region FACE6 FRONT
				var Offset_X = (TextureOffset[0]+YTexOffset)/TextureSize[0]
				var Offset_Y = (TextureOffset[1]+YTexOffset)/TextureSize[1]
				var WidthFront = -YTexOffset/TextureSize[0]
				var HeightFront = ZTexOffset/TextureSize[1]
			
				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightFront)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthFront,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				vertex_texcoord(VertexBuffer,Offset_X,Offset_Y+HeightFront)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthFront,Offset_Y+HeightFront)
				vertex_colour(VertexBuffer,c_white,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				vertex_texcoord(VertexBuffer,Offset_X+WidthFront,Offset_Y)
				vertex_colour(VertexBuffer,c_white,Alpha)
			#endregion
		}
	
	#endregion
	
	Render = function(Pose,ModelMatrix){
	
		//Alpha Pass
		shader_set_uniform_f(global.Uniform_AlphaEntity,Alpha)
	
		#region Renderer
			var MatrixToOrigin = matrix_build(-xpivot,-ypivot,-zpivot, 0,0,0, 1,1,1)
		
			var MatrixRotate = matrix_build(
				xpivot+Pose.xtranslate, ypivot+Pose.ytranslate, zpivot+Pose.ztranslate,
				xrotate+Pose.xrotate, yrotate+Pose.yrotate, zrotate+Pose.zrotate,
				Pose.xscale, Pose.yscale, Pose.zscale)
		
			var FinalMatrix = matrix_multiply(matrix_multiply(MatrixToOrigin,MatrixRotate),ModelMatrix)
		
			matrix_set(matrix_world,FinalMatrix)
		
			vertex_submit(EntityVertex,pr_trianglelist,Texture)
		#endregion
	}
}





//@Loads an .jem file and returns a struct based in it (.jem holds an json)

function JEMReader(Load_From_Path){
	//.JEM 
	
	//Load .jem from file in datafiles
	var PathInfo = Load_From_Path
	var PathLoad = working_directory + PathInfo
	
	var IsValidFile = file_exists(PathLoad)
	
	var Buff = buffer_load(PathLoad)
	var BuffRaw = buffer_read(Buff,buffer_string)
	
	//BuffRaw holds exactly what .JEM file holds line by line
	
	//Convert Json to Struct
	var ModelStruct = json_parse(BuffRaw)
	
	//Fre Memory
	buffer_delete(Buff)
	
	return ModelStruct;
}