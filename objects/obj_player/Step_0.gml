#region Camera
	//Camera Pos
	global.camx = x
	global.camy = y
	global.camz = z + view_height

	//Rotation
	global.cam_yaw   -= ((window_mouse_get_x() - window_get_width()  / 2) / 10) * global.cam_sensitivy
	global.cam_pitch += ((window_mouse_get_y() - window_get_height() / 2) / 10) * global.cam_sensitivy

	global.cam_pitch = clamp(global.cam_pitch,-85,85)

	window_mouse_set(window_get_width()/2,window_get_height()/2);

	//Stop Button
	if keyboard_check_direct(vk_escape){
		game_end()
	}

	if keyboard_check_pressed(vk_f11){
		global.fullscreen = -global.fullscreen
	
		window_set_fullscreen(global.fullscreen)
	}
#endregion


//Jump
var jump_input = keyboard_check(vk_space)

if jump_input and grounded{
	zspd = jump
}

//Run
var run_input = keyboard_check(vk_control)

if run_input{
	current_speed = run_speed
}else{
	current_speed = walk_speed
}
if keyboard_check(vk_f2){
	current_speed = 100
}
if keyboard_check(vk_f3){
	current_speed = 10000
}


//Movement
var horizontal_input = keyboard_check(ord("D")) - keyboard_check(ord("A"))
var vertival_input = keyboard_check(ord("W")) - keyboard_check(ord("S"))

var foward_dir = global.cam_yaw
var side_dir = global.cam_yaw - 90

var spd_apply = current_speed

var movex = lengthdir_x(vertival_input * current_speed, foward_dir) + lengthdir_x(horizontal_input * current_speed, side_dir)
var movey = lengthdir_y(vertival_input * current_speed, foward_dir) + lengthdir_y(horizontal_input * current_speed, side_dir)

if grounded{
	xspd = lerp(xspd,movex,damp_speed)
	yspd = lerp(yspd,movey,damp_speed)
}else{
	xspd = lerp(xspd,movex,damp_air)
	yspd = lerp(yspd,movey,damp_air)
	
	Entity_Gravity()
}



//Current Ground Check
var zFix = (((global.WolrdHeight/2))*16)*16

zFix += 16 + global.OffsetDebug

if keyboard_check(vk_space){
	global.OffsetDebug += 8
}
if keyboard_check(vk_shift){
	global.OffsetDebug -= 8
}

if z <= zFix{
	grounded = true
	
	z = zFix
	
	if zspd < 0{
		zspd = 0
	}
}else{
	grounded = false
}