Entity_Collision()

//x = 0
//y = 0
//z = (128 + 32)*16

//if global.DebugCamExe > 0{
	//global.cam_yaw = 45
	//global.cam_pitch = 20


//	global.DebugCamExe --
//}

//WolrdQuickRender()

if keyboard_check(vk_enter){WolrdQuickRender()}
if keyboard_check(ord("H")){
	x += 100000*16
	y = 0
	z = (128+32)*16
}
if keyboard_check(vk_shift){z += 1}