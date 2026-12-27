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

//@EntityModel Functions

//"Models/Entities/Pig/pig.jem"
//Sprite NOTE: Enable "Separate texture page"

function EntityModel(PathModel,SpriteTexture){
	//Load Model
	ModelStruct = JEMReader(PathModel)
	
	Models = []
	Texture = SpriteTexture
	TextureSize = [sprite_get_width(Texture),sprite_get_height(Texture)]
}




//@BoxModel
//holds box struct for rendering entities

function BoxModel() constructor{
	
	//Holder
	EntityVertex = noone
	
	//Box Boundings
	Coorinates = [0,0,0,0,0,0]
	
	//Uv
	Texture = noone
	TextureOffset = [0,0]
	Xsize = 0
	Ysize = 0
	Zsize = 0
	
	//Texture Atributtes
	Alpha = 1
	
	//Matrice Atributtes
	xrotate = 0
	yrotate = 0
	zrotate = 0
	
	xtranslate = 0
	ytranslate = 0
	ztranslate = 0
	
	xscale = 1
	yscale = 1
	zscale = 1
	
	vertex_format_begin()
	vertex_format_add_position_3d()
	vertex_format_add_colour()
	FORMATTEST = vertex_format_end()
	
	//Renderer Functions
	
	#region Vertex Begin and End(will be moved to Part Structure later)
		VertexBufferBegin = function(){
			EntityVertex = vertex_create_buffer()
	
			vertex_begin(EntityVertex,FORMATTEST)//global.WorldFormat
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
			//Test Values
			Coorinates = [0,0,0,16,8,6]
			
			var Xmin = Coorinates[0]
			var Ymin = Coorinates[1]
			var Zmin = Coorinates[2]

			var Xmax = Xmin + Coorinates[3]
			var Ymax = Ymin + Coorinates[4]
			var Zmax = Zmin + Coorinates[5]

			Vertice1 = [Xmin, Ymin, Zmin]
			Vertice2 = [Xmax, Ymin, Zmin]
			Vertice3 = [Xmax, Ymin, Zmax]
			Vertice4 = [Xmin, Ymin, Zmax]

			Vertice5 = [Xmin, Ymax, Zmin]
			Vertice6 = [Xmax, Ymax, Zmin]
			Vertice7 = [Xmax, Ymax, Zmax]
			Vertice8 = [Xmin, Ymax, Zmax]
			
			
			//Box of it
			
			#region FACE1 LEFT
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice4[0],Vertice4[1],Vertice4[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			#endregion
			
			#region FACE2 RIGHT
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice8[0],Vertice8[1],Vertice8[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice7[0],Vertice7[1],Vertice7[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			#endregion
			
			#region FACE3 BOTTOM
				vertex_position_3d(VertexBuffer,Vertice5[0],Vertice5[1],Vertice5[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice2[0],Vertice2[1],Vertice2[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice6[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice1[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			#endregion
			
			#region FACE4 TOP
				vertex_position_3d(VertexBuffer,Vertice3[0],Vertice3[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice8[0],Vertice8[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_red,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice6[0],Vertice6[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_blue,Alpha)
			
				vertex_position_3d(VertexBuffer,Vertice1[0],Vertice1[1],Vertice3[2])
				//vertex_texcoord(VertexBuffer,UvFaceFoward[0]+Size,UvFaceFoward[1]+Size)
				vertex_colour(VertexBuffer,c_green,Alpha)
			#endregion
		}
	
	#endregion
	
	Render = function(){
		gpu_set_zwriteenable(true)
		vertex_submit(EntityVertex,pr_trianglelist,-1)
		gpu_set_zwriteenable(false)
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