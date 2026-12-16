if(check_for_dist_to_player && npc_interaction_allowed) {
	if(variable_global_exists("player_chara") && global.player_chara != noone) {
		var npc_center_x = x - sprite_xoffset + sprite_width / 2
		var npc_center_y = y - sprite_yoffset + sprite_height / 2
		var player_center_x = global.player_chara.x - global.player_chara.sprite_xoffset + global.player_chara.sprite_width / 2
		var player_center_y = global.player_chara.y - global.player_chara.sprite_yoffset + global.player_chara.sprite_height / 2
		var player_dist_sqr = sqr(npc_center_x - player_center_x) + sqr(npc_center_y - player_center_y)
		
		if(player_dist_sqr > sqr(NPC_WAKE_UP_DIST)) {
			check_for_dist_to_player = false
			show_interact_icon = false
		}
		else {
			image_speed = 1
			check_for_interact_icon(player_dist_sqr)
		}
	}
	else if(instance_exists(obj_follower_order_manager)) {
		obj_follower_order_manager.find_player_chara()	
	}
}