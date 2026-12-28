Entity_Collision()

////WolrdQuickRender()

//if keyboard_check(vk_enter){WolrdQuickRender()}
//if keyboard_check(ord("H")){
//	x += 100000*16
//	y = 0
//	z = (128+32)*16
//}
if keyboard_check(vk_shift){z += 1}
if keyboard_check(ord("R")){room_restart()}

//z = 0

//if global.DebugCamExe > 0{
//	global.cam_yaw = 45
//	global.cam_pitch = 10
	
//	x = -32
//	y = 32
	
//	global.DebugCamExe--
//}

//x += xspd
//y += yspd