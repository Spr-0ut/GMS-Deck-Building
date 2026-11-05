if(check_for_dist_to_player) {
	image_speed = 1	
}
else if(image_index < 1) {
	image_speed = 0
}

draw_self()

if(show_interact_icon) {
	draw_npc_interact_icon()
}