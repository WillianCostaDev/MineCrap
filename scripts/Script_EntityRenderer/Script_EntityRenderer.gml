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