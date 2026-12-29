function SpawnEntity(object_,x_,y_,z_){
	
	var EntityCreate = instance_create_depth(x_,y_,0,object_)
	EntityCreate.z = z_
}

function Entity_Setup(){
	//Atributtes
	x = x
	y = y
	z = 0
	
	xprevious = x
	yprevious = y
	zprevious = z
	
	//Other Atributtes
	height = 30
	width = 12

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
	
	Created = true
	
	//Speeds
	xspd = 0
	yspd = 0
	zspd = 0
}

function Entity_Atributtes(){
	//Atributtes
	Gravity = 0.2
	Mass = 1
	
	//Flags
	grounded = true
	running = false
}

function ChunkIn(PointX,PointY,PointZ){
	var Xchunk = 0
	var Ychunk = 0
	var Zchunk = 0
	
	if PointX != 0 or PointY != 0 or PointZ != 0{
		Xchunk = floor(PointX / global.RealChunkSize)*global.RealChunkSize
		Ychunk = floor(PointY / global.RealChunkSize)*global.RealChunkSize
		Zchunk = floor(PointZ / global.RealChunkSize)*global.RealChunkSize
	}
	
	//Key
	var KeyGet = string(Xchunk)+","+string(Ychunk)+","+string(Zchunk)
	
	//ChunksInfo
	if !variable_struct_exists(global.ChunksLoaded,KeyGet) return true
	
	var ChunkGet = variable_struct_get(global.ChunksLoaded,KeyGet)
	
	if !ChunkGet.Loaded return true
	if ChunkGet.Empty return false
	
	//BlockInfo
	var Collided = false
	
	var block_x = floor((PointX - Xchunk)/global.BlockSize)
	var block_y = floor((PointY - Ychunk)/global.BlockSize)
	var block_z = floor((PointZ - Zchunk)/global.BlockSize)
	
	var BlockCurrent = ChunkGet.Blocks[ChunkGet.block_index(block_x, block_y, block_z)]
	
	if BlockCurrent != BlockType.Air{
		Collided = global.BlockTypes[BlockCurrent].Solid
	}
	
	return Collided;
}

function EntitySetHeight(){
	if Created = true{
		x += 8
		y += 8
		z = (global.SurfaceLevel*16)+round(GetHeight(0,round(x/16),round(y/16)))*16
		
		xspd = 0
		yspd = 0 
		zspd = 0
		
		Created = false
	}
}

function Entity_Collision(){	
	//X
	if voxel_meeting(x+xspd, y, z){
		while !voxel_meeting(x+sign(xspd), y, z) x += sign(xspd)
		xspd = 0
	}
	x += xspd
	
	//Y
	if voxel_meeting(x, y+yspd, z){
		while !voxel_meeting(x, y+sign(yspd), z) y += sign(yspd)
		yspd = 0
	}
	y += yspd
	
	//Z
	OnGround = false
	
	if voxel_meeting(x, y, z+zspd){
		while !voxel_meeting(x, y, z+sign(zspd)) z += sign(zspd)
		if zspd < 0 OnGround = true
		zspd = 0
	}
	z += zspd
	
	//Stuck
	if voxel_meeting(x, y, z) and Created = false{
		z += 16
	}
}
function voxel_meeting(x_, y_, z_){
	var half = width/2
	var e = 0.01
	
	var PointsX = [x_ - half, x_ + half - e]
	var PointsY = [y_ - half, y_ + half - e]
	var PointsZ = [z_, z_ + height/2, z_ + height - e]
	
	for (var i = 0; i < 2; i++){
		for (var j = 0; j < 2; j++){
			for (var k = 0; k < 3; k++){
				if ChunkIn(PointsX[i], PointsY[j], PointsZ[k]) return true
			}
		}
	}
	
	return false
}

function VoxelCollision3D(x_, y_, z_, bx_, by_, bz_) {
    var half = width / 2;

    var SelfX1 = x_ - half
    var SelfY1 = y_ - half
    var SelfZ1 = z_

    var SelfX2 = x_ + half
    var SelfY2 = y_ + half
    var SelfZ2 = z_ + height

    var BlockX2 = bx_ + global.BlockSize
    var BlockY2 = by_ + global.BlockSize
    var BlockZ2 = bz_ + global.BlockSize

    var OverlapX = SelfX1 < BlockX2 and SelfX2 > bx_
    var OverlapY = SelfY1 < BlockY2 and SelfY2 > by_
    var OverlapZ = SelfZ1 < BlockZ2 and SelfZ2 > bz_

    return OverlapX and OverlapY and OverlapZ;
}

function Entity_Gravity(){
	zspd -= Gravity*Mass
}