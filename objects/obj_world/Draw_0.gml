gpu_set_ztestenable(true)

shader_set(Sh_BlockPass)

shader_set_uniform_f(global.u_fog_color, 
colour_get_red(global.SkyColor)/255, 
colour_get_green(global.SkyColor)/255, 
colour_get_blue(global.SkyColor)/255)

shader_set_uniform_f(global.u_fog_distance,0,global.FogDist)

//BlocksRender
WorldRender()

shader_reset()