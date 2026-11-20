/// @desc								Finds the images for the character with the given name
/// @param {string} entity_name			The name of the entity to find the images for
/// @returns {Struct.data_chara_images}	The struct containing referances to all of the character's images
function entity_image_finder(entity_name) {
	if(!is_string(entity_name) || entity_name == "") {
		return noone	
	}
	entity_name = string_lower(entity_name)
	switch (entity_name) {
		case PLAYER_CHARA_IMAGES_KEY :
			if(!variable_global_exists("player_chara") || global.player_chara == noone) {
				obj_follower_order_manager.find_player_chara()
			}
			return global.player_chara.chara_data.chara_sprites
		case "gilk" :
			return new data_gilk_images()
		case "ivan" :
			return new data_ivan_images()
		case "npc" :
			return new data_test_npc_images()
		default :
			return noone
	}
}