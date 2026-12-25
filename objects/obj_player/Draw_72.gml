//Clear
draw_clear(global.SkyColor)

// Update 3D camera
var _camW   = global.AspectWidth
var _camH   = global.AspectHeight

var _camX   = global.camx
var _camY   = global.camy
var _camZ   = global.camz

var _Pitch = lengthdir_y(1,global.cam_pitch)

var LookZ = _camZ + _Pitch
var _PitchMul = 1 - abs(_Pitch)

var LookX = _camX + lengthdir_x(1,global.cam_yaw) * _PitchMul
var LookY = _camY + lengthdir_y(1,global.cam_yaw) * _PitchMul

var _viewMat = matrix_build_lookat(_camX, _camY, _camZ, LookX, LookY, LookZ, 0, 0, -1)
var _projMat = matrix_build_projection_perspective_fov(global.cam_fov, global.Aspect, global.cam_near, global.cam_dist)

camera_set_view_mat(global.Camera, _viewMat)
camera_set_proj_mat(global.Camera, _projMat)

//camera_apply(global.Camera)

if global.FixCam < 10{
	global.cam_yaw = 0
	global.cam_pitch = 0
	
	global.FixCam ++;
}