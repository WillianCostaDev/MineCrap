if instance_number(obj_EntityRenderer) > 1{
	instance_destroy()
}

//ConfigGpuSet
gpu_set_zwriteenable(true)
shader_set(Sh_EntityPass)


//ConfigShader
shader_set_uniform_f(global.Uniform_FogColor, 
colour_get_red(global.SkyColor)/255, 
colour_get_green(global.SkyColor)/255, 
colour_get_blue(global.SkyColor)/255)
shader_set_uniform_f(global.Uniform_FogDist,0,global.FogDist)


//Render All Entities

for(var i = 0; i < array_length(global.EntityModelStruct); i++){
	var CurrentModel = global.EntityModelStruct[i]
	
	CurrentModel.Render()
}


//ResetGpuState
shader_reset()
gpu_set_zwriteenable(false)