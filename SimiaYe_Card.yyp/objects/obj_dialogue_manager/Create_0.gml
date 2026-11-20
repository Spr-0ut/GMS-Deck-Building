#macro PLAYER_CHARA_IMAGES_KEY		"player"

if(instance_number(obj_dialogue_manager) > 1) {
	instance_destroy()	
}

dialogue_box_instance = noone
on_dialogue_end = undefined
on_dialogue_end_args = []

/// @desc							Loads the given file into chatterbox if it hasn't been loaded before
/// @param {String} file_name		The name of the yarn file to be used for the dialogue box
function load_dialogue_files(file_name) {
	if(is_string(file_name) && string_ends_with(string_lower(file_name), ".yarn") && 
		file_exists(file_name) && !ChatterboxIsLoaded(file_name)) {
			ChatterboxLoadFromFile(file_name)
	}
}

/// @desc										Creates a dialogue box instance at the bottom left of the GUI
/// @param {String} file_name					The name of the yarn file to be used for the dialogue box
/// @param {String} default_converser_name		Optional name that will be used to find the portrait of
///													the converser before dialogue is displayed
/// @param {Method} dialogue_end_callback		Optional method called once the dialogue is finished
/// @param {Array} dialogue_end_callback_args	Optional array of args for callback method
function create_dialogue_box(file_name, default_converser_name = "", dialogue_end_callback = undefined, dialogue_end_callback_args = []) {
	if(instance_exists(ui_dialogue_box)) {
		dialogue_box_instance = instance_find(ui_dialogue_box, 1)
		return
	}
	else if(!ChatterboxIsLoaded(file_name)) {
		if(is_string(file_name) && string_ends_with(file_name, ".yarn") && file_exists(file_name)) {
			load_dialogue_files(file_name)
		}
		else {
			return	
		}
	}
	
	on_dialogue_end = dialogue_end_callback
	on_dialogue_end_args = dialogue_end_callback_args
	
	var x_pos = 0
	var y_pos = display_get_gui_height() - sprite_get_height(object_get_sprite(ui_dialogue_box))
	var layer_height = layer_get_depth(find_top_layer()) - 100
	var dialogue_box_layer = layer_create(layer_height, "dialogue_box_layer")
	var dialogue_chatterbox = ChatterboxCreate(file_name)
	ChatterboxJump(dialogue_chatterbox, "Start")
	dialogue_box_instance = instance_create_layer(x_pos, y_pos, dialogue_box_layer, ui_dialogue_box, {
		chatterbox : dialogue_chatterbox,
		default_left_entity : PLAYER_CHARA_IMAGES_KEY,
		default_right_entity : default_converser_name
	})
}

/// @desc						Handles the dialogue ending and calls the on_dialogue_end call back
function dialogue_ended() {
	find_and_delete_related_layers(dialogue_box_instance.layer)
	
	if(on_dialogue_end != undefined && is_method(on_dialogue_end)) {
		method_call(on_dialogue_end, on_dialogue_end_args)	
	}
}