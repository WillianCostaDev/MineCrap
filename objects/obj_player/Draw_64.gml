draw_text(0,0,string(round(x))+"-"+string(round(y))+"-"+string(round(z)))
draw_text(0,16,global.Seed)


if keyboard_check(vk_f1){
	var tilesize = 1

	for(var yy = 0; yy < 512; yy += 1) {
		for(var xx = 0; xx < 512; xx += 1) {
			var value = global.HeightNoise[yy, xx];

				draw_set_colour(make_color_hsv(80, 0, value*20));

		
			draw_rectangle(xx*tilesize, yy*tilesize, xx*tilesize+tilesize, yy*tilesize+tilesize, false);
		}
	}
}