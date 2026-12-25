//Gameinformation

global.Entity_type = []

array_push(global.Entity_type,obj_player)


//Put player on game
var SpawnPlayerX = room_width/2
var SpawnPlayerY = room_height/2
var SpawnPlayerZ = 0

global.Player = []

var current_player = SpawnEntity(obj_player,SpawnPlayerX,SpawnPlayerY,SpawnPlayerZ)
array_push(global.Player,current_player)


#region World

global.SkyColor = #9bd6ff
global.FogDist = 256*4

WorldBegin()

#endregion
