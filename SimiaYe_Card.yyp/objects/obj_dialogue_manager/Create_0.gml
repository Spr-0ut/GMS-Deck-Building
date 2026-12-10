#macro PLAYER_CHARA_IMAGES_KEY		"player"
#macro DIALOGUE_DEFAULT_NODE		"Start"

if(instance_number(obj_dialogue_manager) > 1) {
	instance_destroy()	
}

dialogue_box_instance = noone
dialogue_node_repeated = {}
on_dialogue_end = undefined
on_dialogue_end_args = []
on_dialogue_complete = undefined
on_dialogue_complete_args = []
load_chatterbox_functions()

/// @desc							Loads the given file into chatterbox if it hasn't been loaded before
/// @param {String} file_name		The name of the yarn file to be used for the dialogue box
function load_dialogue_files(file_name) {
	if(is_string(file_name) && string_ends_with(string_lower(file_name), ".yarn") && 
		file_exists(file_name) && !ChatterboxIsLoaded(file_name)) {
			ChatterboxLoadFromFile(file_name)
	}
}

/// @desc							Loads functions into chatterbox to be used in yarn files.
///										NOTE: This function only needs to be run on game start otherwise
///										there will be warnings in the Output
function load_chatterbox_functions() {
	ChatterboxAddFunction("set_starting_node", method(self, set_dialogue_starting_node), false)
	ChatterboxAddFunction("clear_visited_nodes", ChatterboxVariablesClearVisitedAll)
	ChatterboxAddFunction("dialogue_tree_completed", method(self, dialogue_tree_completed), false)
}

/// @desc										Creates a dialogue box instance at the bottom left of the GUI
/// @param {String} file_name					The name of the yarn file to be used for the dialogue box
/// @param {String} default_converser_name		Optional name that will be used to find the portrait of
///													the converser before dialogue is displayed
/// @param {Method} dialogue_end_callback		Optional method called once the dialogue is finished
/// @param {Array} dialogue_end_callback_args	Optional array of args for dialogue end callback method
/// @param {Method} dialogue_complete_callback	Optional method called once the dialogue is finished and
///													the dialogue should no longer be displayed
/// @param {Array} dialogue_complete_callback_args	Optional array of args for dialogue complete callback method
function create_dialogue_box(file_name, default_converser_name = "",
								dialogue_end_callback = undefined, dialogue_end_callback_args = [],
								dialogue_complete_callback = undefined, dialogue_complete_callback_args = []) {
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
	on_dialogue_complete = dialogue_complete_callback
	on_dialogue_complete_args = dialogue_complete_callback_args
	
	var x_pos = 0
	var y_pos = display_get_gui_height() - sprite_get_height(object_get_sprite(ui_dialogue_box))
	var layer_height = layer_get_depth(find_top_layer()) - 100
	var dialogue_box_layer = layer_create(layer_height, "dialogue_box_layer")
	var dialogue_chatterbox = create_chatterbox(file_name)
	
	dialogue_box_instance = instance_create_layer(x_pos, y_pos, dialogue_box_layer, ui_dialogue_box, {
		chatterbox : dialogue_chatterbox,
		default_left_entity : PLAYER_CHARA_IMAGES_KEY,
		default_right_entity : default_converser_name
	})
	
	pause_all_entities()
}

/// @desc										Creates and sets up the given chatterbox with added
///													functions and jumps to the starting node
/// @param {String} file_name					The file name for this chatterbox
/// @returns {struct.__ChatterboxClass}			A fully set up chatterbox for the given file
function create_chatterbox(file_name) {
	var chatterbox = ChatterboxCreate(file_name)
	if(struct_exists(dialogue_node_repeated, file_name) && ChatterboxGetVisited(DIALOGUE_DEFAULT_NODE, file_name) &&
		ChatterboxSourceNodeExists(file_name, dialogue_node_repeated[$ file_name])) {
			ChatterboxJump(chatterbox, dialogue_node_repeated[$ file_name])
	}
	else {
		ChatterboxJump(chatterbox, DIALOGUE_DEFAULT_NODE)
	}
	
	return chatterbox
}

/// @desc											Sets the node that the given chatterbox opens to
/// @param {String} node_name						The name of the node the chatterbox jumps to next time
///														it's activated
/// @param {struct.__ChatterboxClass} chatterbox	The optional chatterbox to set the jump to, defaults to
///														the currently active chatterbox
function set_dialogue_starting_node(node_name, chatterbox = CHATTERBOX_CURRENT) {
	var chatterbox_file_name = ChatterboxGetCurrentSource(chatterbox)
	if(is_string(node_name) && is_string(chatterbox_file_name) && 
		ChatterboxSourceNodeExists(chatterbox_file_name, node_name)) {
			dialogue_node_repeated[$ chatterbox_file_name] = node_name
	}
}

/// @desc						Handles the dialogue ending and calls the on_dialogue_end call back
function dialogue_ended() {
	find_and_delete_related_layers(dialogue_box_instance.layer)
	resume_all_entities()
	
	if(on_dialogue_end != undefined && is_method(on_dialogue_end)) {
		method_call(on_dialogue_end, on_dialogue_end_args)	
	}
}

/// @desc						Handles the dialogue tree being completed and calls the on_dialogue_complete
///									call back. NOTE: dialogue_ended will be run after this function
function dialogue_tree_completed() {
	if(on_dialogue_complete != undefined && is_method(on_dialogue_complete)) {
		method_call(on_dialogue_complete, on_dialogue_complete_args)	
	}
}