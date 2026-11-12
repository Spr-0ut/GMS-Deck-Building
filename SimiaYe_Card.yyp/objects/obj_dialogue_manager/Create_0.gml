if(instance_number(obj_dialogue_manager) > 1) {
	instance_destroy()	
}

dialogue_box_layer = layer_create(depth - 1, "dialogue_box_layer")
dialogue_box_instance = create_dialogue_box()

/// @desc						Creates a dialogue box instance at the bottom left of the GUI
function create_dialogue_box() {
	if(instance_exists(ui_dialogue_box)) {
		return instance_find(ui_dialogue_box, 1)	
	}
	
	var x_pos = 0
	var y_pos = display_get_gui_height() - sprite_get_height(object_get_sprite(ui_dialogue_box))
	return instance_create_layer(x_pos, y_pos, dialogue_box_layer, ui_dialogue_box)
}

/// @desc						Handles the dialogue ending and calls the on_dialogue_end call back
function dialogue_ended() {
	instance_destroy(dialogue_box_instance)
	instance_destroy()
	
	if(on_dialogue_end != undefined && is_method(on_dialogue_end)) {
		method_call(on_dialogue_end, on_dialogue_end_args)	
	}
}