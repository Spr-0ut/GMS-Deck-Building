room_has_started = true

if(!variable_global_exists("player_chara") || global.player_chara == noone || 
	!object_is_ancestor(global.player_chara.object_index, obj_player)) {
		find_player_chara()
}

show_chara_select_button()
add_queue_to_follower_chain()