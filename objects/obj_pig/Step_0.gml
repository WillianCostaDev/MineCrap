EntitySetHeight()

//Entity_Collision()

//Ground
if voxel_meeting(x,y,z-1){
	grounded = true
}else{
	grounded = false
}

if grounded{
	
}else{
	Entity_Gravity()
}

Model.PositionModel(x,y,z)

x += xspd
y += yspd

zspd = 0
z = 0//-16

var spd_anim = 0.01
var amp_anim = 90

Model.RotateModelPart("leg1",sin(current_time*spd_anim)*-amp_anim,0,0)
Model.RotateModelPart("leg2",sin(current_time*spd_anim)*amp_anim,0,0)
Model.RotateModelPart("leg3",sin(current_time*spd_anim)*amp_anim,0,0)
Model.RotateModelPart("leg4",sin(current_time*spd_anim)*-amp_anim,0,0)

Model.RotateModelPart("head",0,0,0)

Model.RotateModel(0,0,current_time*0.05)