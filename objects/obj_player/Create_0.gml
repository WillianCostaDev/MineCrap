//Camera
global.AspectWidth = 1280
global.AspectHeight = 720
global.Aspect  = -global.AspectWidth / global.AspectHeight

global.Camera = camera_create_view(0,0,global.AspectWidth,global.AspectHeight)
view_enabled = true
view_visible[0] = true
view_camera[0] = global.Camera

//Window and Display
camera_set_view_size(view_camera[0],global.AspectWidth,global.AspectHeight)
surface_resize(application_surface,global.AspectWidth,global.AspectHeight)
window_set_size(global.AspectWidth,global.AspectHeight)

//Cursor Config
window_set_cursor(cr_none)
window_center()
window_mouse_set(window_get_width()/2,window_get_height()/2)

//Position and Rotation
global.camx = 0
global.camy = 0
global.camz = 0

global.cam_yaw = 0
global.cam_pitch = 0
global.cam_roll = 0

global.cam_near = 1
global.cam_dist = 32000

//Preferences
global.cam_fov = 70
global.cam_sensitivy = 1
global.fullscreen = -1
global.FixCam = 0

//Setup
Entity_Setup()

Entity_Atributtes()

//Player Atributtes
view_height = 2+height*0.75

//Flags
grounded = true
running = false

//Speeds
walk_speed = 1.1
run_speed = 2
jump = 2.85

current_speed = walk_speed

//Damps
damp_speed = 0.175
damp_air = 0.025

global.DebugCamExe = 48
