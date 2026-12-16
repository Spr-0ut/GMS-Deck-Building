/// @desc						Pauses the movements and animations of all entities in the current room
function pause_all_entities() {
	with (obj_enemy) {
		pause_enemy_movement()
	}
	with (obj_player) {
		pause_chara_movement()
	}
	with (obj_npc) {
		pause_npc_movement()	
	}
}

/// @desc						Resumes the movements and animations of all currently paused entities
function resume_all_entities() {
	with (obj_enemy) {
		resume_enemy_movement()
	}
	with (obj_player) {
		resume_chara_movement()
	}
	with (obj_npc) {
		resume_npc_movement()	
	}
}