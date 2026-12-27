/*
Using the Jem Optifine type model. this part is a set of functions for rendering entity models,
my ideia is to read the json from .JEM and create vertex positions based on it, them feed this into matrices to allow scale rotation and etc etc

JEM.
Json Reader
Vertex Buffer
--------
Matrices
*/

function EntityModel(){
	JEMReader()
}

function JEMReader(){
	//models[ ;Array can grow
		//{
			//part 
			//id
			//invertAxis (Idk the use)
			//translate (Pivot point) ;Array3
			
			//boxes[
				//{
				//coordinates (Box information) ;Array6
				//textureoffset (Uv information) ;Array2
				//}
			//]
			
			//animations[ idk the use
			//{this.rx}?
			//]
			
		//}
	//]
	
	
	//Load .jem from file in datafiles
	var PathInfo = "Models/Entities/Pig/pig.jem"
	var PathLoad = working_directory + PathInfo
	
	var IsValidFile = file_exists(PathLoad)
	
	var Buff = buffer_load(PathLoad)
	var BuffRaw = buffer_read(Buff,buffer_string)
	
	//BuffRaw holds exactly what .JEM file holds line by line
	
	
	
	//Fre Memory
	buffer_delete(Buff)
}
