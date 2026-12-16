if(!is_instanceof(chara_data, data_test_tank_class)) {
	chara_data = new data_test_tank_class()
}

// Inherit the parent event
event_inherited();

teleport_sprite =			spr_player_teleport_effect