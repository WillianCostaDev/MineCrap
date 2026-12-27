show_debug_message("PigSpawned")
Entity_Setup()
EntityModel("Models/Entities/Pig/pig.jem",spr_pig)

BoxTest = new BoxModel()

BoxTest.VertexBufferBegin()
BoxTest.BuildBox(BoxTest.EntityVertex)
BoxTest.VertexBufferEnd()