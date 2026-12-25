function SpawnEntity(object_,x_,y_,z_){
	
	var EntityCreate = instance_create_depth(x_,y_,0,object_)
	EntityCreate.z = z_
}

function Entity_Setup(){
	//Atributtes
	x = x
	y = y
	z = 0
	
	//Other Atributtes
	height = 32
	width = 16

	xrotate = 0
	yrotate = 0
	zrotate = 0

	xscale = 0
	yscale = 0
	zscale = 0

	//Gamemaker Collision

	sprite_index = spr_box
	sizeSprite = sprite_get_width(sprite_index)

	image_xscale = width/sizeSprite
	image_yscale = width/sizeSprite

	//real atribbutes
	xscale = width
	yscale = width
	zscale = height
	
	//Speeds
	xspd = 0
	yspd = 0
	zspd = 0
}

function Entity_Atributtes(){
	Gravity = 0.3
	Mass = 1
}

function Entity_Collision(){
	
	//
	
	x += xspd
	
	//
	
	y += yspd
	
	//
	
	z += zspd
}

function Entity_Gravity(){
	zspd -= Gravity*Mass
}