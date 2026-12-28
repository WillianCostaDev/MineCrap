//Gameinformation

global.Entity_type = []

array_push(global.Entity_type,obj_player)


#region World

WorldBegin()

#endregion


//Put player on game
var SpawnPlayerX = 8
var SpawnPlayerY = 8
var SpawnPlayerZ = 0

global.Player = []

var current_player = SpawnEntity(obj_player,SpawnPlayerX,SpawnPlayerY,SpawnPlayerZ)
array_push(global.Player,current_player)

repeat(256){
	SpawnEntity(obj_pig,8+random_range(-32,32)*16,8+random_range(-32,32)*16,0)
}