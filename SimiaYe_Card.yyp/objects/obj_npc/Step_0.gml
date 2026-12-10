if(npc_interaction_allowed && npc_has_interaction && check_for_dist_to_player) {
	if(variable_global_exists("player_chara") && global.player_chara != noone) {
		if (!global.object_being_clicked && !npc_pressed && show_interact_icon && InputCheck(INPUT_VERB.INTERACT)) {
			npc_pressed = true
			trigger_npc_interaction()
		}
	
		var player_dist = distance_to_object(global.player_chara)
		if(player_dist < NPC_INTERACT_ICON_RADIUS * image_xscale) {
			show_interact_icon = true
		}
		else {
			show_interact_icon = false
		}
		
		if(player_dist > NPC_WAKE_UP_DIST) {
			check_for_dist_to_player = false
		}
	}
	else if(instance_exists(obj_follower_order_manager)) {
		obj_follower_order_manager.find_player_chara()	
	}
}