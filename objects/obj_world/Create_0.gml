//Gameinformation

global.Entity_type = []

array_push(global.Entity_type,obj_player)


#region World

global.SkyColor = #9bd6ff
global.FogDist = 256*4

global.u_fog_color = shader_get_uniform(Sh_BlockPass,"u_fog_color")
global.u_fog_distance = shader_get_uniform(Sh_BlockPass,"u_fog_distance")

WorldBegin()

#endregion


//Put player on game
var SpawnPlayerX = 8
var SpawnPlayerY = 8
var SpawnPlayerZ = 0

global.Player = []

var current_player = SpawnEntity(obj_player,SpawnPlayerX,SpawnPlayerY,SpawnPlayerZ)
array_push(global.Player,current_player)